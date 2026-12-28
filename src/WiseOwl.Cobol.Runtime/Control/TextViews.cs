// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Runtime.Verbs;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>A fixed-width window over character storage (<see cref="TextViews.Window"/>): <see cref="Base"/> is the
/// underlying carrier (never itself a window), <see cref="Trunc"/> the number of leading characters of it the
/// window can see (<see cref="int.MaxValue"/> for a window straight over the base), <see cref="Width"/> its width.</summary>
internal sealed record TextWindow(ManagedPointer<string> Base, int Trunc, int Width);

/// <summary>An ANY LENGTH view (<see cref="TextViews.AnyLength"/>): the full string, stores re-fitted to its length.</summary>
internal sealed record AnyLengthView(ManagedPointer<string> Base);

/// <summary>A dynamic-length view (<see cref="TextViews.Dynamic"/>) whose description allows <paramref name="Max"/> positions: the full string, stores truncated at <see cref="Limit"/>.</summary>
internal sealed record DynamicView(ManagedPointer<string> Base, int Limit, int Max);

/// <summary>What one position of a view of a cell is.</summary>
internal enum CellPosition
{
    /// <summary>A character.</summary>
    Character,
    /// <summary>A national character, a pair of bytes (<see cref="CharacterArea.NationalWindow"/>).</summary>
    National,
    /// <summary>A boolean position that is one bit (<see cref="CharacterArea.BitWindow"/>).</summary>
    Bit,
}

/// <summary>The characters of a cell a carrier reads and stores and nothing else: <see cref="Positions"/> positions of <see cref="Held"/>, characters from 1-based <see cref="From"/>,
/// or, by <paramref name="Position"/>, national positions from the zero-based byte or boolean ones from the zero-based bit <see cref="From"/>.</summary>
internal abstract record HeldCharacters(CellPosition Position)
{
    /// <summary>The cell the characters stand in.</summary>
    public abstract StorageCell Held { get; }

    /// <summary>Where they start.</summary>
    public abstract int From { get; }

    /// <summary>How many positions they have.</summary>
    public abstract int Positions { get; }

    /// <summary><see cref="Positions"/> of a sending operand, after the test that its description agrees with them.</summary>
    protected virtual int Sent => Positions;

    public string Slice(Occurrence leftmost, Occurrence length, bool allowZeroLength) => Position switch
    {
        CellPosition.National => Held.NationalSlice(From, Sent, leftmost, length, allowZeroLength),
        CellPosition.Bit => Held.BitSlice(From, Sent, leftmost, length, allowZeroLength),
        _ => Held.Slice(From, Sent, leftmost, length, allowZeroLength),
    };

    public void StoreSlice(Occurrence leftmost, Occurrence length, string? slice, char pad, bool allowZeroLength, bool repeat)
    {
        switch (Position)
        {
            case CellPosition.National: Held.StoreNationalSlice(From, Positions, leftmost, length, slice, pad, allowZeroLength, repeat); break;
            case CellPosition.Bit: Held.StoreBitSlice(From, Positions, leftmost, length, slice, pad, allowZeroLength, repeat); break;
            default: Held.StoreSlice(From, Positions, leftmost, length, slice, pad, allowZeroLength, repeat); break;
        }
    }

    /// <summary><see cref="Slice"/> examined where it stands.</summary>
    public ExaminedText SliceText(Occurrence leftmost, Occurrence length, bool allowZeroLength) => Position switch
    {
        CellPosition.National => Held.NationalSliceText(From, Sent, leftmost, length, allowZeroLength),
        CellPosition.Bit => Held.BitSliceText(From, Sent, leftmost, length, allowZeroLength),
        _ => Held.SliceText(From, Sent, leftmost, length, allowZeroLength),
    };

    /// <summary>The characters, examined where they stand.</summary>
    public ExaminedText Text() => Position switch
    {
        CellPosition.National => Held.NationalWindowText(From, Positions),
        CellPosition.Bit => Held.BitWindowText(From, Positions),
        _ => Held.WindowText(From, Positions),
    };

    /// <summary>Move one sending operand of a STRING into the <paramref name="size"/> positions from 1-based <paramref name="leftmost"/>. The receiver is no item of usage bit.</summary>
    public abstract void StringTransfer(int leftmost, int size, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow);

    /// <summary>The carrier of the <paramref name="size"/> positions from 1-based <paramref name="start"/>, an item of fixed length.</summary>
    public abstract ManagedPointer<string> Part(int start, int size);

    /// <summary>The carrier of <paramref name="size"/> positions of <paramref name="cell"/> from the 1-based position <paramref name="start"/> of the view at
    /// <paramref name="from"/>.</summary>
    protected ManagedPointer<string> CarrierOf(StorageCell cell, int from, int start, int size) => Position switch
    {
        CellPosition.National => cell.NationalCarrier(from + NationalImage.BytesPerNational * (start - 1), size),
        CellPosition.Bit => cell.BitCarrier(from + start - 1, size),
        _ => cell.Carrier(from + start - 1, size),
    };
}

/// <summary>The <paramref name="Width"/> positions of a view of <paramref name="Cell"/> from <paramref name="View"/> on.</summary>
internal sealed record CellCharacters(StorageCell Cell, int View, int Width, CellPosition Position) : HeldCharacters(Position)
{
    public override StorageCell Held => Cell;

    public override int From => View;

    public override int Positions => Width;

    public override void StringTransfer(int leftmost, int size, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow)
    {
        if (Position is CellPosition.National) Cell.NationalStringTransfer(View + NationalImage.BytesPerNational * (leftmost - 1), size, source, delimiter, ref pointer, ref overflow);
        else Cell.StringTransfer(View + leftmost - 1, size, source, delimiter, ref pointer, ref overflow);
    }

    public override ManagedPointer<string> Part(int start, int size) => CarrierOf(Cell, View, start, size);
}

/// <summary>The content of the <paramref name="Ordinal"/>-th dynamic-length item of <paramref name="Cell"/>, whose description allows <paramref name="Max"/> positions; a store
/// through it keeps to the smallest maximum of the descriptions it is seen through, <paramref name="Limit"/>.</summary>
internal sealed record DynamicCharacters(StorageCell Cell, int Ordinal, bool National, int Max, int Limit)
    : HeldCharacters(National ? CellPosition.National : CellPosition.Character)
{
    public override StorageCell Held => Cell.DynContent(Ordinal);

    public override int From => National ? 0 : 1;

    public override int Positions => Cell.DynLength(Ordinal) / (National ? NationalImage.BytesPerNational : 1);

    protected override int Sent => CobolDynString.AgreedLength(Positions, Max);

    /// <summary>The part keeps its storage when the item gets shorter (ISO §2023:8.5.1.10.3).</summary>
    public override ManagedPointer<string> Part(int start, int size) => CarrierOf(Cell.DynContentCell(Ordinal), From, start, size);

    /// <summary><see cref="Part"/> of every position the item has.</summary>
    public ManagedPointer<string> WholePart() => Part(1, Sent);

    /// <summary>A whole dynamic-length receiver grows to the last position written, and keeps the first <see cref="Limit"/> of them; a part of it is of fixed length
    /// (ISO §2023:8.5.1.10.4).</summary>
    public override void StringTransfer(int leftmost, int size, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow)
    {
        var moved = CobolStringOps.Moved(size, source, delimiter, ref pointer, ref overflow, out int at);
        long start = (long)leftmost + at;
        bool past = false;
        if (!moved.IsEmpty && start <= Limit) Cell.DynStringTransfer(Ordinal, Limit, National, moved.ToString(), null, ref start, ref past);
    }

    /// <summary>Give the item the length <paramref name="size"/>, at most <see cref="Limit"/> (<see cref="StorageCell.DynResize"/>).</summary>
    public void Resize(int size, ref bool notAvailable) => Cell.DynResize(Ordinal, Math.Min(size, Limit), National, ref notAvailable);
}

/// <summary>
/// The one builder of the character views a BY REFERENCE formal reads its argument through (ISO §2023:14.2.3 GR8: the
/// formal "operates as if" it occupies the argument's storage area).
/// A view over a view never collapses on its own: a formal passed on BY REFERENCE through N activations would be a
/// chain of N closures, each access costing N delegate calls and a deep recursion exhausting the .NET stack outside
/// the activation-stack check (§2023:14.9.4.4 GR3 c) and h)). Every view here is built over the underlying storage and
/// composes the windows of the views it would have wrapped, so the depth is one however many activations pass the
/// formal on.
/// <para>The composition: a window of width w over a window (Trunc a, Width w1) reads
/// <c>Store(Store(B, w1), w)</c> = <c>Store(Trunc(B, min(a, w1)), w)</c>, and a store splices
/// <c>min(w, a, w1, length of B)</c> characters into B; a window of a window is one window over B with
/// <c>Trunc = min(a, w1)</c>.</para>
/// <para>A slice of a formal costs the slice. A view whose characters are a cell's (<see cref="ManagedPointer{T}.Characters"/>: the ordinary BY REFERENCE argument, whose
/// storage is a cell) is read, stored, strung into and unstrung there. Any other carrier composes its value and stores it back.</para>
/// </summary>
[GeneratedCodeCallable]
public static class TextViews
{
    /// <summary>The first <paramref name="width"/> characters of <paramref name="argument"/>'s storage (space padded) and
    /// a store that splices into them, collapsed over any window <paramref name="argument"/> already is.</summary>
    /// <param name="argument">The carrier of the argument.</param>
    /// <param name="width">The number of positions the formal has.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> Window(ManagedPointer<string> argument, int width)
    {
        var (b, a) = argument.ViewTag is TextWindow t ? (t.Base, Math.Min(t.Trunc, t.Width)) : (argument, int.MaxValue);
        // the first positions a dynamic-length argument has are a part of its content, which keeps its storage (§2023:8.5.1.10.3)
        if (Parts(b) is DynamicCharacters content && width <= Math.Min(a, content.Positions) && content.Part(1, width) is var part)
            return ManagedPointer<string>.OverView(() => part.Value, v => part.Value = v, new TextWindow(b, a, width), part.Characters);
        return ManagedPointer<string>.OverView(
            () =>
            {
                string? s = b.Value;
                return CobolString.Store(s is not null && a < s.Length ? s[..a] : s, width);
            },
            v =>
            {
                string? s = b.Value;
                b.Value = CobolString.WindowInto(s, 1, Math.Min(Math.Min(width, a), s?.Length ?? width), v);
            },
            new TextWindow(b, a, width),
            // a formal wider than what it sees is spaces past it, which no cell holds
            b.Characters is CellCharacters c && width <= Math.Min(a, c.Width) ? c with { Width = width } : null);
    }

    /// <summary>The ANY LENGTH view (§2023:13.18.2.4 GR1): the full string, every store re-fitted to its length. A window and
    /// an ANY LENGTH view already show a fixed-length string and re-fit stores to it, so the view over either is
    /// that carrier itself.</summary>
    internal static ManagedPointer<string> AnyLength(ManagedPointer<string> argument) =>
        argument.ViewTag is TextWindow or AnyLengthView ? argument
            // the formal has the length a dynamic-length argument has at the activation, and stands in its content (§2023:8.5.1.10.3)
            : Parts(argument) is DynamicCharacters content && content.WholePart() is var part
                ? ManagedPointer<string>.OverView(() => part.Value, v => part.Value = v, new AnyLengthView(argument), part.Characters)
            : ManagedPointer<string>.OverView(
                () => argument.Value ?? "",
                v => argument.Value = CobolString.Store(v, argument.Value?.Length ?? 0),
                new AnyLengthView(argument), argument.Characters);

    /// <summary>The dynamic-length view (§2023:13.18.19; §2023:8.5.1.10.4): the full string, stores truncated at
    /// <paramref name="limit"/>; over another dynamic view the limits compose by their minimum. Every formal parameter of dynamic length is held as one, whatever its argument
    /// crossed as, so each statement acts on it as on an item of its own that has <paramref name="limit"/> as its maximum size.</summary>
    /// <param name="argument">The carrier of the argument.</param>
    /// <param name="limit">The maximum size of the formal, in characters.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> Dynamic(ManagedPointer<string> argument, int limit)
    {
        var (b, l) = argument.ViewTag is DynamicView d ? (d.Base, Math.Min(d.Limit, limit)) : (argument, limit);
        return ManagedPointer<string>.OverView(
            () => b.Value ?? "",
            v => b.Value = CobolDynString.Store(v, l),
            new DynamicView(b, l, limit),
            b.Characters is DynamicCharacters c ? c with { Max = limit, Limit = l } : null);
    }

    /// <summary>The characters <paramref name="formal"/> reads and stores where they stand: a cell's (<see cref="ManagedPointer{T}.Characters"/>), or those of the detached record
    /// that a BY CONTENT argument or a RETURNING item is (ISO §2023:14.2.3 GR9). Null when it composes its value.</summary>
    private static HeldCharacters? Parts(ManagedPointer<string> formal) => formal.Characters ?? formal.ViewTag switch
    {
        null => formal.Record?.Characters(null, 0),
        DynamicView view => view.Base.Record?.Characters(view.Max, view.Limit),
        AnyLengthView view => Parts(view.Base),
        TextWindow window when window.Base.Record?.Characters(null, 0) is CellCharacters held && window.Width <= Math.Min(window.Trunc, held.Width) => held with { Width = window.Width },
        _ => null,
    };

    /// <summary>The reference-modified part of the formal <paramref name="formal"/> carries (<see cref="CobolString.RefMod"/>; ISO §2023:8.4.3.3.4 GR5).</summary>
    /// <param name="formal">The carrier of the formal.</param>
    /// <param name="leftmost">The 1-based position in the formal where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public static string Slice(ManagedPointer<string> formal, Occurrence leftmost, Occurrence length, bool allowZeroLength) =>
        Parts(formal) is { } c ? c.Slice(leftmost, length, allowZeroLength)
            : CobolString.RefMod(Sent(formal), leftmost, length, allowZeroLength);

    /// <summary>The characters of a formal that is a sending operand: a dynamic-length one agrees with its description (<see cref="CobolDynString.Agree"/>).</summary>
    private static string? Sent(ManagedPointer<string> formal) => formal.ViewTag is DynamicView view ? CobolDynString.Agree(formal.Value, view.Max) : formal.Value;

    /// <summary>Store <paramref name="slice"/> into a reference-modified part of the formal (<see cref="CobolString.SpliceInto"/>).</summary>
    /// <param name="formal">The carrier of the formal.</param>
    /// <param name="leftmost">The 1-based position in the formal where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="slice">The characters to store; null is the empty string.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public static void StoreSlice(ManagedPointer<string> formal, Occurrence leftmost, Occurrence length, string? slice, char pad, bool allowZeroLength, bool repeat)
    {
        if (Parts(formal) is { } c) c.StoreSlice(leftmost, length, slice, pad, allowZeroLength, repeat);
        else formal.Value = CobolString.SpliceInto(formal.Value, leftmost, length, slice, pad, allowZeroLength, repeat);
    }

    /// <summary>Give the dynamic-length formal the length <paramref name="size"/> where its characters stand (ISO §2023:14.9.39.4 GR39; <see cref="StorageCell.DynResize"/>).</summary>
    /// <param name="formal">The carrier of the formal.</param>
    /// <param name="size">The new length, in characters, at most the formal's maximum size.</param>
    /// <param name="notAvailable">Set when the storage to grow by cannot be had, and the length stays as it is (GR38); never cleared.</param>
    [GeneratedCodeCallable]
    public static void Resize(ManagedPointer<string> formal, int size, ref bool notAvailable)
    {
        if (Parts(formal) is DynamicCharacters content) content.Resize(size, ref notAvailable);
        else formal.Value = CobolDynString.Resized(formal.Value, size, ref notAvailable);
    }

    /// <summary>Where a reference-modified part of the formal, the receiver of a STRING, stands in it: its 1-based first position, and its <paramref name="size"/>.</summary>
    /// <param name="formal">The carrier of the formal.</param>
    /// <param name="leftmost">The 1-based position in the formal where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="size">The length of the slice, in positions.</param>
    [GeneratedCodeCallable]
    public static int SliceAt(ManagedPointer<string> formal, Occurrence leftmost, Occurrence length, bool allowZeroLength, out int size)
    {
        (int start, size) = CobolString.SliceOf(leftmost, length, Positions(formal), allowZeroLength, "receiver");
        return start + 1;
    }

    /// <summary>The carrier of a BY REFERENCE argument that is a reference-modified part of <paramref name="item"/>, an item of its own (ISO §2023:8.4.3.3.4 GR5) that stands
    /// where the CALL statement identifies it. Of a carrier that knows its characters it is a view of the same cell, so the depth is one here too.</summary>
    /// <param name="item">The carrier of the item the reference modification names.</param>
    /// <param name="leftmost">The 1-based position in the item where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> SliceCarrier(ManagedPointer<string> item, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        int start = SliceAt(item, leftmost, length, allowZeroLength, out int size);
        if (item.Characters is { } characters) return characters.Part(start, size);
        return ManagedPointer<string>.OverView(() => Slice(item, start, size, true), v => StoreSlice(item, start, size, v, ' ', true, repeat: false), null);
    }

    /// <summary>The storage area a formal or RETURNING item of varying length occupies (ISO §2023:14.2.3 GR8), which a part of it that is passed on is a part of:
    /// <paramref name="area"/>, the argument's, or the area of the detached record <paramref name="item"/> carries (§2023:14.2.3 GR9, <see cref="TextRecord.Area"/>). Null when
    /// the item is a view of storage that is no cell, and for a boolean item over a dynamic-length one, whose content is no bits.</summary>
    /// <param name="area">The area of the argument, or null when it came without one.</param>
    /// <param name="bits">The number of bits one position of the item takes in its area.</param>
    /// <param name="component">Whether the item is a dynamic-length one, whose content is a component of the cell.</param>
    /// <param name="item">The carrier of the item.</param>
    [GeneratedCodeCallable]
    public static CellPointer? RecordArea(CellPointer? area, int bits, bool component, ManagedPointer<string> item) => area is null
        ? item.ViewTag switch
        {
            AnyLengthView view => RecordArea(null, bits, component, view.Base),
            DynamicView view => RecordArea(null, bits, component, view.Base),
            _ => item.Record?.Area(bits, component),
        }
        : component ? area : area.Component && bits == 1 ? null : area.Positioned;

    /// <summary>The storage area of the argument <see cref="SliceCarrier"/> makes, which a formal of the activated element held as an area is laid over (ISO §2023:14.2.3 GR8:
    /// "the same storage area as the argument"), or null when <paramref name="item"/> occupies no area.</summary>
    /// <param name="area">The area <paramref name="item"/> occupies.</param>
    /// <param name="bits">The number of bits one position of the item takes in its area.</param>
    /// <param name="item">The carrier of the item the reference modification names.</param>
    /// <param name="leftmost">The 1-based position in the item where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public static CellPointer? SliceArea(CellPointer? area, int bits, ManagedPointer<string> item, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        if (area is null) return null;
        int start = SliceAt(item, leftmost, length, allowZeroLength, out int size);
        // a bit item that is passed by reference starts at a byte boundary (§2023:14.9.4.3 SR6)
        return new CellPointer(area.Cell, area.Offset + (start - 1L) * bits / CobolBits.BitsPerByte, area.Generation)
            { Extent = (int)(((long)size * bits + CobolBits.BitsPerByte - 1) / CobolBits.BitsPerByte) };
    }

    /// <summary><see cref="SliceArea"/> of a dynamic-length item, whose content is a component of the cell and has no position in it.</summary>
    /// <param name="area">The area the item occupies, which names the component (<see cref="CellPointer.DynBase"/>).</param>
    /// <param name="bytes">The number of bytes one position of the item takes.</param>
    /// <param name="leftmost">The 1-based position in the item where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public static CellPointer? DynamicSliceArea(CellPointer? area, int bytes, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        if (area is null || area.DynBase < 0) return null;
        (int start, int size) = CobolString.SliceOf(leftmost, length, area.Cell.DynLength(area.DynBase) / bytes, allowZeroLength, "receiver");
        return new CellPointer(area.Cell.DynContentCell(area.DynBase), (long)start * bytes) { Extent = size * bytes };
    }

    /// <summary>The number of positions of the formal: its description's, or, described ANY LENGTH, its argument's (ISO §2023:13.18.2.4 GR1).</summary>
    /// <param name="formal">The carrier of the formal.</param>
    [GeneratedCodeCallable]
    public static int Positions(ManagedPointer<string> formal) => Parts(formal) is { } c ? c.Positions : formal.Value?.Length ?? 0;

    /// <summary><see cref="Positions"/> of a formal that is a sending operand: a dynamic-length one agrees with its description (<see cref="CobolDynString.Agree"/>).</summary>
    /// <param name="formal">The carrier of the formal.</param>
    [GeneratedCodeCallable]
    public static int SentPositions(ManagedPointer<string> formal) =>
        formal.ViewTag is DynamicView view ? CobolDynString.AgreedLength(Positions(formal), view.Max) : Positions(formal);

    /// <summary>The characters of the formal, examined where its argument's stand.</summary>
    /// <param name="formal">The carrier of the formal.</param>
    [GeneratedCodeCallable]
    public static ExaminedText ValueText(ManagedPointer<string> formal) => Parts(formal)?.Text() ?? formal.Value;

    /// <summary><see cref="Slice"/> examined where its argument's characters stand.</summary>
    /// <param name="formal">The carrier of the formal.</param>
    /// <param name="leftmost">The 1-based position in the formal where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public static ExaminedText SliceText(ManagedPointer<string> formal, Occurrence leftmost, Occurrence length, bool allowZeroLength) =>
        Parts(formal) is { } c ? c.SliceText(leftmost, length, allowZeroLength) : CobolString.RefModText(Sent(formal), leftmost, length, allowZeroLength);

    /// <summary><see cref="StoreSlice"/> of the leading positions of a text examined where it stands.</summary>
    /// <param name="formal">The carrier of the formal.</param>
    /// <param name="leftmost">The 1-based position in the formal where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="slice">The characters to store.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public static void StoreSliceText(ManagedPointer<string> formal, Occurrence leftmost, Occurrence length, ExaminedText slice, char pad, bool allowZeroLength, bool repeat) =>
        StoreSlice(formal, leftmost, length, CobolString.Leading(slice, leftmost, length, Positions(formal)), pad, allowZeroLength, repeat);

    /// <summary>Move one sending operand of a STRING into the <paramref name="size"/> positions of the formal from 1-based <paramref name="leftmost"/>
    /// (<see cref="CobolStringOps.StringTransfer"/>).</summary>
    /// <param name="formal">The carrier of the formal.</param>
    /// <param name="leftmost">The 1-based first position of the receiver in the formal.</param>
    /// <param name="size">The receiver's length, in positions.</param>
    /// <param name="source">The characters of the sending operand.</param>
    /// <param name="delimiter">The delimiter that ends the operand, or null for DELIMITED BY SIZE.</param>
    /// <param name="pointer">The POINTER item's value, the 1-based position the next character goes to; it advances by the
    /// characters moved.</param>
    /// <param name="overflow">Set when the receiver has no room for the next character, or the pointer is outside it; never
    /// cleared.</param>
    [GeneratedCodeCallable]
    public static void StringTransfer(ManagedPointer<string> formal, int leftmost, int size, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow)
    {
        if (Parts(formal) is { } c) { c.StringTransfer(leftmost, size, source, delimiter, ref pointer, ref overflow); return; }
        var moved = CobolStringOps.Moved(size, source, delimiter, ref pointer, ref overflow, out int at);
        if (!moved.IsEmpty) formal.Value = CobolString.Spliced(formal.Value ?? "", leftmost - 1 + at, moved);
    }
}
