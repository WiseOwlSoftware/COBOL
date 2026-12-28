// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Runtime.Verbs;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// One shared, aliasable character-storage cell: a heap object whose storage is held as characters,
/// never as a byte array. EXTERNAL records, ADDRESS-OF-taken items, and ALLOCATEd areas all live in one of
/// these.
/// <para>Its characters are a <see cref="CharacterArea"/>, which a store writes in place.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class StorageCell
{
    /// <summary>A cell with no character.</summary>
    public StorageCell() { }

    /// <summary>A cell whose area holds <paramref name="image"/>.</summary>
    /// <param name="image">The characters of the new area, its size.</param>
    [GeneratedCodeCallable]
    public StorageCell(string image) => _area = new(image);

    /// <summary>The characters of the storage, in the one form every shared area has.</summary>
    private CharacterArea _area = new("");

    /// <summary>The storage's character image (its full width; every view windows it, <see cref="CharacterArea.Image"/>).</summary>
    [GeneratedCodeCallable]
    public string Ref
    {
        get
        {
            Take(0, _area.Length);
            return _area.Image;
        }
        set
        {
            _area.Image = value;
            Give(0, _area.Length);
        }
    }

    /// <summary>The number of character positions of the area.</summary>
    internal int Length => _area.Length;

    /// <summary>Extend the area to <paramref name="width"/> positions: the new ones hold what <paramref name="image"/> has there, the others keep their content.</summary>
    internal void Widen(int width, string image)
    {
        string held = Ref;
        Ref = string.Concat(held, image.AsSpan(Math.Min(held.Length, image.Length))).PadRight(width);
    }

    /// <summary>The characters of a view (<see cref="CharacterArea.Window"/>).</summary>
    /// <param name="leftmost">The 1-based first character of the view; below 1 for a view of no storage.</param>
    /// <param name="length">The length of the view, in characters.</param>
    [GeneratedCodeCallable]
    public string Window(int leftmost, int length)
    {
        Reach(leftmost, length);
        return _area.Window(leftmost, length);
    }

    /// <summary>Store <paramref name="slice"/> through a view (<see cref="CharacterArea.StoreWindow"/>).</summary>
    /// <param name="leftmost">The 1-based first character of the view; below 1 for a view of no storage.</param>
    /// <param name="length">The length of the view, in characters.</param>
    /// <param name="slice">The characters to store; a shorter value is padded with spaces, null is the empty string.</param>
    [GeneratedCodeCallable]
    public void StoreWindow(int leftmost, int length, string? slice)
    {
        Reach(leftmost, length);
        _area.StoreWindow(leftmost, length, slice);
        Give(leftmost - 1, length);
    }

    /// <summary>A reference ends where the storage ends. Every member that reads or stores character positions of this cell asks this of the positions it takes, the first
    /// at <paramref name="leftmost"/> (1-based): a based item may be described wider than the storage at its address, and a reference to a part of it that lies in the
    /// storage is a reference to valid storage, but one that takes a position past the end has no such address (ISO §2023:13.18.5.4 GR4). A position below 1 is an occurrence
    /// out of range, which names no storage and takes none (<see cref="CobolTable.WindowPosition"/>), and a length below zero is "to the end".</summary>
    private void Reach(int leftmost, int length)
    {
        if (leftmost >= 1 && length > _area.Length - (leftmost - 1)) throw CobolPtr.OutsideStorage(leftmost - 1L, length, _area.Length);
        Take(leftmost - 1, length);
    }

    /// <summary><see cref="Reach"/> of <paramref name="positions"/> national positions from the zero-based <paramref name="startByte"/> on.</summary>
    private void ReachNational(int startByte, int positions)
    {
        long bytes = (long)NationalImage.BytesPerNational * positions;
        if (startByte >= 0 && bytes > _area.Length - (long)startByte) throw CobolPtr.OutsideStorage(startByte, bytes, _area.Length);
        Take(startByte, (int)bytes);
    }

    /// <summary><see cref="Reach"/> of <paramref name="count"/> boolean positions from the zero-based bit <paramref name="startBit"/> on.</summary>
    private void ReachBits(int startBit, int count)
    {
        if (startBit < 0) return;
        long first = startBit / CobolBits.BitsPerByte, end = ((long)startBit + count + CobolBits.BitsPerByte - 1) / CobolBits.BitsPerByte;
        if (end > _area.Length) throw CobolPtr.OutsideStorage(first, end - first, _area.Length);
        TakeBits(startBit, count);
    }

    /// <summary>The positions a reference modification of a view takes, the first at the 1-based position returned and <paramref name="count"/> of them, each in storage.</summary>
    private int SliceReached(int view, int viewLength, Occurrence leftmost, Occurrence length, bool allowZeroLength, string operand, out int count)
    {
        (int start, count) = CobolString.SliceOf(leftmost, length, view < 1 ? 0 : viewLength, allowZeroLength, operand);
        if (count != 0) Reach(view + start, count);
        return view + start;
    }

    /// <summary><see cref="SliceReached"/> of a national view: the zero-based first byte.</summary>
    private int NationalSliceReached(int startByte, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength, string operand, out int count)
    {
        (int start, count) = CobolString.SliceOf(leftmost, length, startByte < 0 ? 0 : positions, allowZeroLength, operand);
        int first = startByte + NationalImage.BytesPerNational * start;
        if (count != 0) ReachNational(first, count);
        return first;
    }

    /// <summary><see cref="SliceReached"/> of a bit view: the zero-based first bit.</summary>
    private int BitSliceReached(int startBit, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength, string operand, out int count)
    {
        (int start, count) = CobolString.SliceOf(leftmost, length, startBit < 0 ? 0 : positions, allowZeroLength, operand);
        if (count != 0) ReachBits(startBit + start, count);
        return startBit + start;
    }

    /// <summary>The reference-modified part of a view (<see cref="CharacterArea.Slice"/>).</summary>
    /// <param name="view">The 1-based first character of the view in the cell.</param>
    /// <param name="viewLength">The length of the view, in characters.</param>
    /// <param name="leftmost">The 1-based position in the view where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public string Slice(int view, int viewLength, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        int first = SliceReached(view, viewLength, leftmost, length, allowZeroLength, "item", out int count);
        return count == 0 ? "" : _area.Window(first, count);
    }

    /// <summary>Store <paramref name="slice"/> into a reference-modified part of a view (<see cref="CharacterArea.StoreSlice"/>).</summary>
    /// <param name="view">The 1-based first character of the view in the cell.</param>
    /// <param name="viewLength">The length of the view, in characters.</param>
    /// <param name="leftmost">The 1-based position in the view where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="slice">The characters to store; null is the empty string.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public void StoreSlice(int view, int viewLength, Occurrence leftmost, Occurrence length, string? slice, char pad, bool allowZeroLength, bool repeat)
    {
        int first = SliceReached(view, viewLength, leftmost, length, allowZeroLength, "receiver", out int count);
        if (count == 0) return;
        CobolString.StoreSlice(_area.Writable().Slice(first - 1, count), slice, pad, repeat);
        GivePart(first - 1, count);
    }

    /// <summary>Where the reference-modified part of a view stands (<see cref="CharacterArea.SliceAt"/>).</summary>
    /// <param name="view">The 1-based first character of the view in the cell.</param>
    /// <param name="viewLength">The length of the view, in characters.</param>
    /// <param name="leftmost">The 1-based position in the view where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="size">The length of the slice, in positions.</param>
    [GeneratedCodeCallable]
    public int SliceAt(int view, int viewLength, Occurrence leftmost, Occurrence length, bool allowZeroLength, out int size) =>
        SliceReached(view, viewLength, leftmost, length, allowZeroLength, "receiver", out size);

    /// <summary>Move one sending operand of a STRING into a view (<see cref="CharacterArea.StringTransfer"/>).</summary>
    /// <param name="leftmost">The 1-based first character of the receiver; below 1 for no storage.</param>
    /// <param name="size">The receiver's length, in positions.</param>
    /// <param name="source">The characters of the sending operand.</param>
    /// <param name="delimiter">The delimiter that ends the operand, or null for DELIMITED BY SIZE.</param>
    /// <param name="pointer">The POINTER item's value, the 1-based position the next character goes to; it advances by the
    /// characters moved.</param>
    /// <param name="overflow">Set when the receiver has no room for the next character, or the pointer is outside it; never
    /// cleared.</param>
    [GeneratedCodeCallable]
    public void StringTransfer(int leftmost, int size, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow)
    {
        var moved = CobolStringOps.Moved(leftmost < 1 ? 0 : size, source, delimiter, ref pointer, ref overflow, out int at);
        if (moved.IsEmpty) return;
        Reach(leftmost + at, moved.Length);
        moved.CopyTo(_area.Writable()[(leftmost - 1 + at)..]);
        GivePart(leftmost - 1 + at, moved.Length);
    }

    /// <summary><see cref="Window"/> examined where it stands.</summary>
    /// <param name="view">The 1-based position in the area where the view starts; below 1 for a view of no storage.</param>
    /// <param name="length">The length of the whole view, in positions.</param>
    [GeneratedCodeCallable]
    public ExaminedText WindowText(int view, int length)
    {
        Reach(view, length);
        return _area.WindowText(view, length);
    }

    /// <summary><see cref="NationalWindow"/> examined where it stands.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    [GeneratedCodeCallable]
    public ExaminedText NationalWindowText(int startByte, int positions)
    {
        ReachNational(startByte, positions);
        return _area.NationalWindowText(startByte, positions);
    }

    /// <summary><see cref="BitWindow"/> examined where it stands.</summary>
    /// <param name="startBit">The 0-based bit in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="count">The length of the whole view, in its own positions (bits or national characters).</param>
    [GeneratedCodeCallable]
    public ExaminedText BitWindowText(int startBit, int count)
    {
        ReachBits(startBit, count);
        return _area.BitWindowText(startBit, count);
    }

    /// <summary><see cref="Slice"/> examined where it stands.</summary>
    /// <param name="view">The 1-based position in the area where the view starts; below 1 for a view of no storage.</param>
    /// <param name="viewLength">The length of the whole view, in positions.</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public ExaminedText SliceText(int view, int viewLength, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        int first = SliceReached(view, viewLength, leftmost, length, allowZeroLength, "item", out int count);
        return count == 0 ? default : _area.WindowText(first, count);
    }

    /// <summary><see cref="NationalSlice"/> examined where it stands.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public ExaminedText NationalSliceText(int startByte, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        int first = NationalSliceReached(startByte, positions, leftmost, length, allowZeroLength, "item", out int count);
        return count == 0 ? default : _area.NationalWindowText(first, count);
    }

    /// <summary><see cref="BitSlice"/> examined where it stands.</summary>
    /// <param name="startBit">The 0-based bit in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public ExaminedText BitSliceText(int startBit, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        int first = BitSliceReached(startBit, positions, leftmost, length, allowZeroLength, "item", out int count);
        return count == 0 ? default : _area.BitWindowText(first, count);
    }

    /// <summary><see cref="StoreSlice"/> of the leading positions of a text examined where it stands.</summary>
    /// <param name="view">The 1-based position in the area where the view starts; below 1 for a view of no storage.</param>
    /// <param name="viewLength">The length of the whole view, in positions.</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="slice">The characters to store.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public void StoreSliceText(int view, int viewLength, Occurrence leftmost, Occurrence length, ExaminedText slice, char pad, bool allowZeroLength, bool repeat) =>
        StoreSlice(view, viewLength, leftmost, length, CobolString.Leading(slice, leftmost, length, viewLength), pad, allowZeroLength, repeat);

    /// <summary><see cref="StoreNationalSlice"/> of the leading positions of a text examined where it stands.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="slice">The characters to store.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public void StoreNationalSliceText(int startByte, int positions, Occurrence leftmost, Occurrence length, ExaminedText slice, char pad, bool allowZeroLength, bool repeat) =>
        StoreNationalSlice(startByte, positions, leftmost, length, CobolString.Leading(slice, leftmost, length, positions), pad, allowZeroLength, repeat);

    /// <summary>The carrier of a BY REFERENCE argument that is <paramref name="width"/> characters of this cell from 1-based <paramref name="view"/> (ISO §2023:14.2.3 GR8). It
    /// knows the characters it is, so a slice of a formal over it is read and stored in the cell (<see cref="TextViews"/>).</summary>
    /// <param name="view">The 1-based first character.</param>
    /// <param name="width">The number of characters.</param>
    [GeneratedCodeCallable]
    public ManagedPointer<string> Carrier(int view, int width) =>
        ManagedPointer<string>.OverView(() => Window(view, width), v => StoreWindow(view, width, v), null, new CellCharacters(this, view, width, CellPosition.Character));

    /// <summary><see cref="Carrier"/> of a view of <paramref name="positions"/> national positions from <paramref name="startByte"/>.</summary>
    /// <param name="startByte">The 0-based byte of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the view, in positions.</param>
    [GeneratedCodeCallable]
    public ManagedPointer<string> NationalCarrier(int startByte, int positions) =>
        ManagedPointer<string>.OverView(() => NationalWindow(startByte, positions), v => StoreNationalWindow(startByte, positions, v), null,
            new CellCharacters(this, startByte, positions, CellPosition.National));

    /// <summary><see cref="Carrier"/> of a view of <paramref name="positions"/> boolean positions from the bit <paramref name="startBit"/>.</summary>
    /// <param name="startBit">The 0-based bit of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the view, in positions.</param>
    [GeneratedCodeCallable]
    public ManagedPointer<string> BitCarrier(int startBit, int positions) =>
        ManagedPointer<string>.OverView(() => BitWindow(startBit, positions), v => StoreBitWindow(startBit, CobolBool.Store(v, positions, false)), null,
            new CellCharacters(this, startBit, positions, CellPosition.Bit));

    /// <summary>The carrier of a BY REFERENCE argument that is the <paramref name="ordinal"/>-th dynamic-length item of this cell, as <see cref="Carrier"/> is of a view.</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="national">Whether the item is national, whose content is held as UTF-16BE bytes.</param>
    [GeneratedCodeCallable]
    public ManagedPointer<string> DynCarrier(int ordinal, int maxSize, bool national) =>
        ManagedPointer<string>.OverView(() => CobolDynString.Agree(national ? NationalImage.FromStorage(DynAt(ordinal)) : DynAt(ordinal), maxSize),
            v =>
            {
                string content = CobolDynString.Store(v, maxSize);
                SetDynAt(ordinal, national ? NationalImage.Bytes(content) : content);
            }, null, new DynamicCharacters(this, ordinal, national, maxSize, maxSize));

    /// <summary>The boolean positions of a bit view (<see cref="CharacterArea.BitWindow"/>).</summary>
    /// <param name="startBit">The 0-based bit of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="count">The number of boolean positions.</param>
    [GeneratedCodeCallable]
    public string BitWindow(int startBit, int count)
    {
        ReachBits(startBit, count);
        return _area.BitWindow(startBit, count);
    }

    /// <summary>The reference-modified part of a bit view (<see cref="CharacterArea.BitSlice"/>).</summary>
    /// <param name="startBit">The 0-based bit of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the view, in positions.</param>
    /// <param name="leftmost">The 1-based position in the view where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public string BitSlice(int startBit, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        int first = BitSliceReached(startBit, positions, leftmost, length, allowZeroLength, "item", out int count);
        return count == 0 ? "" : _area.BitWindow(first, count);
    }

    /// <summary>Store <paramref name="slice"/> into a reference-modified part of a bit view (<see cref="CharacterArea.StoreBitSlice"/>).</summary>
    /// <param name="startBit">The 0-based bit of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the view, in positions.</param>
    /// <param name="leftmost">The 1-based position in the view where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="slice">The characters to store; null is the empty string.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public void StoreBitSlice(int startBit, int positions, Occurrence leftmost, Occurrence length, string? slice, char pad, bool allowZeroLength, bool repeat)
    {
        int first = BitSliceReached(startBit, positions, leftmost, length, allowZeroLength, "receiver", out int count);
        if (count == 0) return;
        _area.StoreBitSlice(startBit, positions, leftmost, length, slice, pad, allowZeroLength, repeat);
        GiveBits(first, count);
        ReceivedBits(first, count);
    }

    /// <summary>Store <paramref name="bits"/> through a bit view (<see cref="CharacterArea.StoreBitWindow"/>).</summary>
    /// <param name="startBit">The 0-based bit of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="bits">The boolean positions as '0' and '1' characters, the length of the view.</param>
    [GeneratedCodeCallable]
    public void StoreBitWindow(int startBit, string bits)
    {
        ReachBits(startBit, bits.Length);
        _area.StoreBitWindow(startBit, bits);
        GiveBits(startBit, bits.Length);
    }

    /// <summary>The national characters of a national view (<see cref="CharacterArea.NationalWindow"/>).</summary>
    /// <param name="startByte">The 0-based byte of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the view, in positions.</param>
    [GeneratedCodeCallable]
    public string NationalWindow(int startByte, int positions)
    {
        ReachNational(startByte, positions);
        return _area.NationalWindow(startByte, positions);
    }

    /// <summary>Store <paramref name="value"/> through a national view (<see cref="CharacterArea.StoreNationalWindow"/>).</summary>
    /// <param name="startByte">The 0-based byte of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the view, in positions.</param>
    /// <param name="value">The national characters; a shorter value is padded with national spaces.</param>
    [GeneratedCodeCallable]
    public void StoreNationalWindow(int startByte, int positions, string value)
    {
        ReachNational(startByte, positions);
        _area.StoreNationalWindow(startByte, positions, value);
        Give(startByte, NationalImage.BytesPerNational * positions);
    }

    /// <summary>The reference-modified part of a national view (<see cref="CharacterArea.NationalSlice"/>).</summary>
    /// <param name="startByte">The 0-based byte of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the view, in positions.</param>
    /// <param name="leftmost">The 1-based position in the view where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public string NationalSlice(int startByte, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        int first = NationalSliceReached(startByte, positions, leftmost, length, allowZeroLength, "item", out int count);
        return count == 0 ? "" : _area.NationalWindow(first, count);
    }

    /// <summary>Store <paramref name="slice"/> into a reference-modified part of a national view (<see cref="CharacterArea.StoreNationalSlice"/>).</summary>
    /// <param name="startByte">The 0-based byte of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the view, in positions.</param>
    /// <param name="leftmost">The 1-based position in the view where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="slice">The characters to store; null is the empty string.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public void StoreNationalSlice(int startByte, int positions, Occurrence leftmost, Occurrence length, string? slice, char pad, bool allowZeroLength, bool repeat)
    {
        int first = NationalSliceReached(startByte, positions, leftmost, length, allowZeroLength, "receiver", out int count);
        _area.StoreNationalSlice(startByte, positions, leftmost, length, slice, pad, allowZeroLength, repeat);
        GivePart(first, NationalImage.BytesPerNational * count);
    }

    /// <summary>Where the reference-modified part of a national view stands (<see cref="CharacterArea.NationalSliceAt"/>).</summary>
    /// <param name="startByte">The 0-based byte of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the view, in positions.</param>
    /// <param name="leftmost">The 1-based position in the view where the slice starts.</param>
    /// <param name="length">The length of the slice, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="size">The length of the slice, in national positions.</param>
    [GeneratedCodeCallable]
    public int NationalSliceAt(int startByte, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength, out int size) =>
        NationalSliceReached(startByte, positions, leftmost, length, allowZeroLength, "receiver", out size);

    /// <summary>Move one sending operand of a STRING into a national view (<see cref="CharacterArea.NationalStringTransfer"/>).</summary>
    /// <param name="startByte">The 0-based byte of the cell where the view starts; below 0 for a view of no storage.</param>
    /// <param name="size">The receiver's length, in national positions.</param>
    /// <param name="source">The characters of the sending operand.</param>
    /// <param name="delimiter">The delimiter that ends the operand, or null for DELIMITED BY SIZE.</param>
    /// <param name="pointer">The POINTER item's value, the 1-based position the next character goes to; it advances by the
    /// characters moved.</param>
    /// <param name="overflow">Set when the receiver has no room for the next character, or the pointer is outside it; never
    /// cleared.</param>
    [GeneratedCodeCallable]
    public void NationalStringTransfer(int startByte, int size, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow)
    {
        var moved = CobolStringOps.Moved(startByte < 0 ? 0 : size, source, delimiter, ref pointer, ref overflow, out int at);
        if (moved.IsEmpty) return;
        int first = startByte + NationalImage.BytesPerNational * at;
        ReachNational(first, moved.Length);
        NationalImage.StoreCharacters(_area.Writable(), first, moved);
        GivePart(first, NationalImage.BytesPerNational * moved.Length);
    }

    // ── A formal parameter whose argument holds the same content in another arrangement ─────

    /// <summary>What this cell is a view of, when it is the storage of such a formal (<see cref="StorageView"/>); null for every cell that holds its own
    /// content.</summary>
    private StorageView? _view;

    /// <summary>Make this cell, the formal's as its description creates it, the storage <paramref name="view"/> names.</summary>
    internal StorageCell LieOver(StorageView view)
    {
        _view = view;
        return this;
    }

    /// <summary>The argument's area this cell is a view of, else null.</summary>
    internal CellPointer? ViewedArgument => _view?.Argument;

    /// <summary>How many components the description of a view has.</summary>
    internal int ViewedComponents => _view?.ComponentCount ?? 0;

    /// <summary>Before characters [<paramref name="at"/>, <paramref name="at"/> + <paramref name="length"/>) are read: a view takes them from its argument.</summary>
    private void Take(int at, int length)
    {
        if (_view is not null && at >= 0 && length > 0) TakeBits(at * (long)CobolBits.BitsPerByte, length * (long)CobolBits.BitsPerByte);
    }

    private void TakeBits(long at, long count)
    {
        if (_view is { } view && count > 0) view.Pull(_area.Writable(), at, at + count);
    }

    /// <summary>After characters [<paramref name="at"/>, <paramref name="at"/> + <paramref name="length"/>) are stored: a view gives them to its argument.</summary>
    private void Give(int at, int length)
    {
        if (_view is not null && at >= 0 && length > 0) GiveBits(at * (long)CobolBits.BitsPerByte, length * (long)CobolBits.BitsPerByte);
    }

    /// <summary><see cref="Give"/> after a store of a part of an item, which is a receiving reference to those characters whatever carrier it was made
    /// through (<see cref="Received(long, int)"/>).</summary>
    private void GivePart(int at, int length)
    {
        Give(at, length);
        if (length > 0) Received(at, length);
    }

    private void GiveBits(long at, long count)
    {
        if (_view is { } view && at >= 0 && count > 0) view.Push(_area.Characters, at, at + count);
    }

    /// <summary>Create the occurrences of an argument's dynamic-capacity tables that the table of <paramref name="length"/> bits from
    /// <paramref name="at"/> on lies in, when this cell is a view (<see cref="StorageView.Create"/>); any other cell has its positions.</summary>
    internal void CreateOccurrences(long at, long length) => _view?.Create(at, length);

    /// <summary>Copy <paramref name="count"/> bits of this cell from <paramref name="at"/> on into <paramref name="to"/>.</summary>
    internal void ReadBits(long at, Span<char> to, long toBit, long count)
    {
        TakeBits(at, count);
        StorageView.Copy(_area.Characters, at, to, toBit, count);
    }

    /// <summary>Store <paramref name="count"/> bits of <paramref name="from"/> into this cell from <paramref name="at"/> on.</summary>
    internal void WriteBits(ReadOnlySpan<char> from, long fromBit, long at, long count)
    {
        StorageView.Copy(from, fromBit, _area.Writable(), at, count);
        GiveBits(at, count);
    }

    /// <summary>True for a cell obtained by ALLOCATE (ISO §2023:14.9.3): the only cells FREE releases (§2023:14.9.15.4 GR1a).</summary>
    public bool Allocated;

    /// <summary>The one lifetime state of a cell: how many lives of this storage have ended. A data
    /// pointer (<see cref="CellPointer"/>) records the generation it was taken in, and ISO §2023:13.18.5.4 GR4 makes a
    /// reference through one whose generation differs from the cell's current one a reference to "an address [that is]
    /// not a valid address of storage": EC-BOUND-PTR. A counter rather than a flag because a static cell is
    /// re-seeded in place at CANCEL (<see cref="Reinitialize"/>): a flag would come back to 'live' and resurrect every
    /// pointer taken before the CANCEL, while the counter keeps those dead and lets a pointer taken afterwards
    /// live.</summary>
    public int Generation { get; private set; }

    /// <summary>Why the most recent life ended: <see cref="StorageEnd.None"/> until <see cref="End"/> has run.</summary>
    public StorageEnd LastEnd { get; private set; }

    /// <summary>End the cell's current life for <paramref name="reason"/>: the one way storage stops existing. FREE
    /// (§2023:14.9.15.4 GR1a: "the contents of any data items located within the released storage area become undefined")
    /// also releases the image and the managed slots, which are one storage area with it; the activation and CANCEL
    /// ends (§2023:8.6.4) leave the image to its owner, who re-seeds or drops it. Every pointer taken before this call
    /// now fails its dereference loud (<c>CobolPtr.Deref</c>).</summary>
    /// <param name="reason">What ended the storage, for the message of a later dereference.</param>
    [GeneratedCodeCallable]
    public void End(StorageEnd reason)
    {
        Generation++;
        LastEnd = reason;
        if (reason == StorageEnd.Freed)
        {
            Ref = "";
            ClearSlots();   // GR1a: the managed slots are the same storage area
        }
    }

    /// <summary>The managed slots of the same storage area, keyed by the slot's byte offset within it. A data item of class pointer or class object holds a managed
    /// REFERENCE, which is not a byte sequence and therefore has no VALUE in <see cref="Ref"/>; its bytes
    /// there are reserved positions (a pointer's hold its storage image, which <c>CobolPtr.SlotWrite</c> keeps equal
    /// to the slot's value; an object's are placeholders) so that §2023:14.9.3.4 GR3's "the amount of storage to be
    /// allocated is the number of bytes required to hold an item as described by data-name-1" (and every
    /// following member's offset) stay exactly what a byte-addressed area says they are.
    /// <para>The slots belong to the cell, not to the item, and that is the whole reason they are here:
    /// EXTERNAL sharing, ADDRESS OF aliasing and <c>SET ADDRESS OF</c> re-pointing all mean "two descriptions
    /// of ONE storage area", so a pointer member re-pointed through one description must be visible through
    /// every other. A per-instance field could not do that.</para>
    /// <para>The positions decide where the value has an image (a pointer, a message tag): a slot answers only while its positions
    /// hold the image it was stored with, and other positions are decoded (<c>CobolPtr.SlotRead</c>). An object reference has no
    /// image, so its slot alone holds it, and an unwritten one reads null (§2023:14.9.3.4 GR9). The table is allocated lazily, so
    /// a cell with no managed member costs one null field.</para></summary>
    private Dictionary<int, Slot>? _slots;

    /// <summary>A managed value and the storage image its positions were given with it; null for a value that has none (an object reference, a
    /// variable-length component).</summary>
    private readonly record struct Slot(object? Value, string? Image = null);

    /// <summary>The receiving-reference record of a formal's fresh area while a boundary watches it
    /// (<see cref="ReceivingReferences"/>): one mark per character position of <see cref="Ref"/>, and the record of each
    /// occurrence of its dynamic-capacity tables the activated element stored into. Null for every other cell, so a store
    /// through a view of a pointer-located class costs one null test.</summary>
    private ReceivingReferences.Scope? _received;

    /// <summary>A store through a view of this cell: the activated element referenced the
    /// <paramref name="width"/> positions from <paramref name="at"/> as a receiving item (ISO §2023:8.5.1.9.3). The emitted
    /// store through every view of a pointer-located class (a LINKAGE formal, a BASED item) calls it; it records only while
    /// a boundary watches the cell (<see cref="WatchReceiving"/>).</summary>
    /// <param name="at">The 0-based first position stored into.</param>
    /// <param name="width">How many positions the store covers.</param>
    [GeneratedCodeCallable]
    public void Received(long at, int width) => _received?.Mark([], at, width);

    /// <summary><see cref="Received(long, int)"/> of a bit item: the <paramref name="bits"/> bits from bit <paramref name="at"/> of the area, for the
    /// items of its byte that the store did not reach were not referenced (§2023:8.5.1.6.3).</summary>
    /// <param name="at">The 0-based first bit stored into.</param>
    /// <param name="bits">How many bits the store covers.</param>
    [GeneratedCodeCallable]
    public void ReceivedBits(long at, int bits) => _received?.MarkBits([], at, bits);

    /// <summary><see cref="ReceivedBits(long, int)"/> in the element cell <paramref name="path"/> reaches.</summary>
    /// <param name="path">The way to the element cell, as <see cref="Received(ReadOnlySpan{long}, long, int)"/> takes
    /// it.</param>
    /// <param name="at">The 0-based first bit of the element cell stored into.</param>
    /// <param name="bits">How many bits the store covers.</param>
    [GeneratedCodeCallable]
    public void ReceivedBits(ReadOnlySpan<long> path, long at, int bits) => _received?.MarkBits(path, at, bits);

    /// <summary>A store through a view of an occurrence of one of this cell's dynamic-capacity tables:
    /// <see cref="Received(long, int)"/> in the element cell <paramref name="path"/> reaches (pairs of component ordinal and
    /// one-based occurrence number, outermost first, each ordinal in its own scope: an element cell numbers its components
    /// from zero), recorded on this cell, the watched area, by subscript (<see cref="ReceivingReferences.Element"/>), so an
    /// occurrence the activated element's own reference created is recorded like any other.</summary>
    /// <param name="path">The way to the element cell.</param>
    /// <param name="at">The 0-based first position stored into.</param>
    /// <param name="width">How many positions the store covers.</param>
    [GeneratedCodeCallable]
    public void Received(ReadOnlySpan<long> path, long at, int width) => _received?.Mark(path, at, width);

    /// <summary>Start recording the receiving references made through this cell's views (<see cref="Received(long, int)"/>):
    /// the boundary calls it once the fresh area is filled from the argument, so the filling itself is no reference.</summary>
    internal void WatchReceiving() => _received = new ReceivingReferences.Scope(Length);

    /// <summary>The receiving references recorded since <see cref="WatchReceiving"/>, in the storage positions of the formal
    /// whose area starts at <paramref name="offset"/> and whose first component is this cell's component
    /// <paramref name="dynBase"/> (the cell's positions and ordinals: <see cref="ReceivingReferences"/>); null when nothing
    /// watches the cell.</summary>
    internal ReceivingReferences? ReceivedFrom(long offset, int dynBase) =>
        _received is { } scope ? ReceivingReferences.Of(scope, (int)offset, dynBase) : null;

    /// <summary>The managed value at <paramref name="byteOffset"/>, or <see langword="null"/> when nothing
    /// has been stored there (ISO §2023:14.9.3.4 GR9's null initial state, see <see cref="_slots"/>).</summary>
    /// <param name="byteOffset">The 0-based position of the item in the cell.</param>
    public object? SlotAt(int byteOffset) =>
        byteOffset < 0 && _view is { } view ? view.SlotAt(this, byteOffset) : OwnSlotAt(byteOffset);

    /// <summary>What this cell itself holds in the slot, for a view whose component is not its argument's.</summary>
    internal object? OwnSlotAt(int byteOffset) =>
        _slots is { } m && m.TryGetValue(byteOffset, out var slot) ? slot.Value : null;

    /// <summary>Store a managed value that has no storage image at <paramref name="byteOffset"/>: the receiving twin of
    /// <see cref="SlotAt"/>.</summary>
    /// <param name="byteOffset">The 0-based position of the item in the cell.</param>
    /// <param name="value">The pointer, object reference or message tag; null is its null state.</param>
    public void SetSlotAt(int byteOffset, object? value) => SetSlotAt(byteOffset, value, null);

    /// <summary>Store a managed value whose positions the caller gives <paramref name="image"/>, null when the value has none.</summary>
    internal void SetSlotAt(int byteOffset, object? value, string? image)
    {
        if (byteOffset < 0 && _view is { } view) view.SetSlotAt(this, byteOffset, value, image);
        else SetOwnSlotAt(byteOffset, value, image);
    }

    /// <summary><see cref="OwnSlotAt"/>'s store.</summary>
    internal void SetOwnSlotAt(int byteOffset, object? value, string? image) => (_slots ??= [])[byteOffset] = new Slot(value, image);

    /// <summary>The managed value whose storage image the positions at <paramref name="byteOffset"/> still hold. False when nothing was stored there, or
    /// when a store through another description of the area changed the positions since: the positions are the storage, the slot only remembers
    /// the reference they were written from.</summary>
    internal bool TryStandingSlot(int byteOffset, out object? value)
    {
        if (_slots is { } m && m.TryGetValue(byteOffset, out var slot)
            && (slot.Image is null || PositionsAt(byteOffset, slot.Image.Length).SequenceEqual(slot.Image)))
        {
            value = slot.Value;
            return true;
        }
        value = null;
        return false;
    }

    /// <summary>The <paramref name="width"/> positions at <paramref name="byteOffset"/>, or none when the area does not hold them all.</summary>
    internal ReadOnlySpan<char> PositionsAt(int byteOffset, int width)
    {
        if (byteOffset < 0) return default;
        Reach(byteOffset + 1, width);
        return _area.Characters.Slice(byteOffset, width);
    }

    /// <summary>A detached copy of the area <paramref name="width"/> positions from <paramref name="offset"/>: a new cell holding those characters of <see cref="Ref"/> and the managed slots keyed inside them, each
    /// shifted to the same position of the copy. It is ISO §2023:14.2.3 GR9's record "allocated by the activating runtime
    /// element" for a group whose values ride the slots (a strongly-typed group with an object-reference or pointer
    /// leaf): the copy keeps every reference, which a character image would drop, and "does not occupy the same storage
    /// area as the argument".
    /// <para>A variable-length area carries its components too: a strongly-typed variable-length group
    /// with a reference leaf crosses on its area as well, and its dynamic-length items and dynamic-capacity tables ride
    /// the cell's component slots (<see cref="DynAt"/>, <see cref="DynTableAt"/>), numbered across the whole cell. The
    /// <paramref name="components"/> components from ordinal <paramref name="dynBase"/> (the area's
    /// <see cref="CellPointer.DynBase"/>) are copied as the copy's components from ordinal zero: a dynamic-length item's
    /// content, and a dynamic-capacity table as a detached table whose every element cell is copied whole
    /// (<see cref="CopyWhole"/>), its references included. Zero for an area with no component.</para></summary>
    /// <param name="offset">The 0-based first position to copy.</param>
    /// <param name="width">How many positions are copied.</param>
    /// <param name="dynBase">The ordinal of the group's first component in the cell.</param>
    /// <param name="components">How many components are copied, 0 for an area of fixed length.</param>
    public StorageCell CopyArea(long offset, int width, int dynBase = 0, int components = 0)
    {
        int at = checked((int)offset);
        Reach(at + 1, width);
        var copy = new StorageCell(new string(_area.Characters.Slice(at, width)));
        if (_slots is { } m)
            foreach (var (key, slot) in m)
                if (key >= at && key < at + width) copy.SetSlotAt(key - at, slot.Value, slot.Image);
        for (int k = 0; k < components; k++) copy.SetComponent(k, CopiedComponent(dynBase + k));
        return copy;
    }

    /// <summary>A detached copy of this whole cell: every character, every managed slot and every component, a
    /// dynamic-capacity table's element cells copied whole in turn. An element cell of a dynamic-capacity
    /// table is a scope of its own (its components numbered from zero), so its copy is this one.</summary>
    internal StorageCell CopyWhole()
    {
        if (_view is { } view) return CopyArea(0, Length, 0, view.ComponentCount);
        var copy = new StorageCell(Ref);
        if (_slots is { } m)
            foreach (var (key, slot) in m)
                copy.SetSlotAt(key, slot.Value switch
                {
                    CobolDynTable<StorageCell> table => table.CopyOf(static e => e.CopyWhole()),
                    DynamicContent held => held.Content,
                    var value => value,
                }, slot.Image);
        return copy;
    }

    /// <summary>Component <paramref name="ordinal"/> as a detached value: a dynamic-length item's content (a string is
    /// immutable, so it is its own copy) or a copy of a dynamic-capacity table; null when the cell holds neither.</summary>
    private object? CopiedComponent(int ordinal) =>
        SlotAt(TableKey(ordinal)) is CobolDynTable<StorageCell> table ? table.CopyOf(static e => e.CopyWhole())
        : ContentAt(ordinal);

    /// <summary>Make component <paramref name="ordinal"/> hold <paramref name="value"/> (a <see cref="CopiedComponent"/>
    /// result); null leaves the component in its empty state. A dynamic-capacity table the cell has stays the table its own description
    /// made, with that minimum capacity and those initial values, and is recreated with the occurrences of <paramref name="value"/>
    /// (§2023:14.6.9.2).</summary>
    internal void SetComponent(int ordinal, object? value)
    {
        if (value is CobolDynTable<StorageCell> from && SlotAt(TableKey(ordinal)) is CobolDynTable<StorageCell> held)
            held.Reform<StorageCell?>(from.CurrentOccurrences.ToArray(), null, static (to, element) => to.StoreElement(element));
        else if (_view is { } view) view.SetComponent(this, ordinal, value);
        else SetOwnComponent(ordinal, value);
    }

    /// <summary>Make this cell, an element of a dynamic-capacity table, hold <paramref name="element"/>, one of the same storage; space filled for
    /// null (§2023:14.6.9.2). Gives this cell.</summary>
    private StorageCell StoreElement(StorageCell? element)
    {
        if (element is not null) StoreArea(0, element, 0, Math.Max(ComponentCount, element.ComponentCount));
        else SpaceFill(new string(' ', Length));
        return this;
    }

    /// <summary>Space fill the whole cell with <paramref name="blank"/>: a dynamic-length item is empty and a dynamic-capacity table has its minimum
    /// capacity, its elements space filled.</summary>
    internal void SpaceFill(string blank)
    {
        StoreWindow(1, Length, blank);
        for (int k = 0, n = ComponentCount; k < n; k++)
            if (SlotAt(TableKey(k)) is CobolDynTable<StorageCell> table) table.Reform<StorageCell?>([], null, static (to, _) => to.StoreElement(null));
            else SetDynAt(k, "");
    }

    /// <summary>How many components the cell has: those a view's description has, else up to the last one the cell holds.</summary>
    private int ComponentCount
    {
        get
        {
            if (_view is { } view) return view.ComponentCount;
            int count = 0;
            if (_slots is { } slots)
                foreach (int key in slots.Keys)
                    if (key < 0) count = Math.Max(count, OrdinalOf(key) + 1);
            return count;
        }
    }

    /// <summary><see cref="SetComponent"/> for a component this cell holds itself.</summary>
    internal void SetOwnComponent(int ordinal, object? value)
    {
        _slots?.Remove(TableKey(ordinal));
        if (value is string content) SetDynAt(ordinal, content);
        else _slots?.Remove(DynKey(ordinal));
        if (value is CobolDynTable<StorageCell>) SetOwnSlotAt(TableKey(ordinal), value, null);
    }

    /// <summary>The receiving twin of <see cref="CopyArea"/>: make the positions of this cell from
    /// <paramref name="offset"/> hold <paramref name="source"/> (its characters, and its managed slots in place of the
    /// ones keyed inside those positions here) and make this cell's <paramref name="components"/> components from
    /// ordinal <paramref name="dynBase"/> source's components from ordinal zero (the copy
    /// <see cref="CopyArea"/> made, which this cell takes over).</summary>
    /// <param name="offset">The 0-based first position to replace.</param>
    /// <param name="source">The copy to store.</param>
    /// <param name="dynBase">The ordinal of the group's first component in the cell.</param>
    /// <param name="components">How many components are taken over, 0 for an area of fixed length.</param>
    public void StoreArea(long offset, StorageCell source, int dynBase = 0, int components = 0)
    {
        int at = checked((int)offset), width = source.Length;
        Reach(at + 1, width);
        source.PositionsAt(0, width).CopyTo(_area.Writable().Slice(at, width));
        Give(at, width);
        if (_slots is { } m)
            foreach (int key in m.Keys.Where(k => k >= at && k < at + width).ToList()) m.Remove(key);
        if (source._slots is { } s)
            foreach (var (key, slot) in s)
                if (key >= 0) SetSlotAt(key + at, slot.Value, slot.Image);
        for (int k = 0; k < components; k++)
            SetComponent(dynBase + k, source.SlotAt(TableKey(k)) ?? source.ContentAt(k));
    }

    // ── The variable-length half of the same area ──────────────────────────────────────
    //
    // A cell-backed area (an EXTERNAL record, an EXTERNAL file's out-of-line record, an ADDRESS-OF-taken record) may
    // hold variable-length components, and neither kind has fixed character positions:
    //  * a dynamic-length elementary item, ISO §2023:8.5.1.10.3: "Dynamic-length elementary items may be physically
    //    located in memory within the record they are subordinate to, or they may be located elsewhere in the
    //    computer's memory";
    //  * a dynamic-capacity table, ISO §2023:8.5.1.9.1 SR3: "it may be defined in any place, other than the file section,
    //    in which a fixed-capacity table may be defined", and an EXTERNAL or ADDRESS-OF-taken record is such a place.
    // Each rides a managed slot of the same cell, so every description that shares the cell shares the component too
    // (§2023:13.18.22.4 GR1 / GR4 b)). Components are numbered once per occurrence in storage order (the compiler's
    // ordinal; a component under a fixed table has one per occurrence). A dynamic-length item's slot holds its
    // content; a dynamic-capacity table's slot holds a CobolDynTable whose every occurrence is an element cell: the
    // element's fixed run in its Ref and the element's own components in its own slots, so a table inside a table
    // element, or a dynamic-length item inside one, is the same mechanism one level down. The two key families are
    // disjoint from each other and from the pointer slots (byte offsets ≥ 0), so a description that asks a slot of
    // the other kind reads its empty state instead of mis-casting.
    // In the fixed run a dynamic-length item occupies zero positions (its ByteWidth) and a table reserves its
    // one-element extent (its ByteWidth) as placeholder positions, the D-SLOT reason a pointer reserves its bytes:
    // every following member's offset stays what the byte-addressed walk says. The group composers below cut the
    // reservations out, which is §2023:8.5.1.12.3's accounting ("all dynamic-length elementary items are considered to be
    // of zero length") applied to a table, whose CURRENT occurrences are the component.

    private static int DynKey(int ordinal) => -1 - ordinal;

    internal static int TableKey(int ordinal) => int.MinValue + ordinal;

    /// <summary>Whether <paramref name="key"/>, the slot of a component, is that of a dynamic-capacity table.</summary>
    internal static bool IsTableKey(int key) => key < int.MinValue / 2;

    /// <summary>The ordinal of the component whose slot is <paramref name="key"/>.</summary>
    internal static int OrdinalOf(int key) => IsTableKey(key) ? key - int.MinValue : -1 - key;

    /// <summary>The slot of component <paramref name="ordinal"/>, of the kind <paramref name="key"/> is of.</summary>
    internal static int KeyLike(int key, int ordinal) => IsTableKey(key) ? TableKey(ordinal) : DynKey(ordinal);

    /// <summary>The current content of the area's <paramref name="ordinal"/>-th component, a dynamic-length item
    /// (empty until one is stored) ISO §2023:8.6.4: "If no VALUE clause is specified, the length of that item in its initial state is zero".
    /// An ordinal below zero is an item of an occurrence out of range, no storage (<see cref="CobolString.Window(string?, int, int)"/>).</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    [GeneratedCodeCallable]
    public string DynAt(int ordinal) => ordinal < 0 ? "" : ContentAt(ordinal) ?? "";

    /// <summary>The number of characters of <see cref="DynAt"/>, which are not composed for it.</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    [GeneratedCodeCallable]
    public int DynLength(int ordinal) => ordinal < 0 ? 0 : SlotAt(DynKey(ordinal)) switch
    {
        string content => content.Length,
        DynamicContent held => held.Length,
        _ => 0,
    };

    /// <summary>The content of a dynamic-length component, or null when the cell holds none of that ordinal.</summary>
    private string? ContentAt(int ordinal) => SlotAt(DynKey(ordinal)) switch
    {
        string content => content,
        DynamicContent held => held.Content,
        _ => null,
    };

    /// <summary>The storage of the <paramref name="ordinal"/>-th dynamic-length item's content, a part of which is stored where it stands (ISO §2023:8.4.3.3.4 GR5): its first
    /// <see cref="DynLength"/> positions are the content. An ordinal below zero, an occurrence out of range, has no position.</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    [GeneratedCodeCallable]
    public StorageCell DynContent(int ordinal) => ordinal < 0 ? new StorageCell("") : HeldContent(ordinal).Cell;

    /// <summary><see cref="DynContent"/> for a part that is read, which leaves the cell as it is.</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    [GeneratedCodeCallable]
    public StorageCell DynSending(int ordinal) => ordinal >= 0 && SlotAt(DynKey(ordinal)) is DynamicContent held ? held.Cell : new StorageCell(DynAt(ordinal));

    private DynamicContent HeldContent(int ordinal)
    {
        if (SlotAt(DynKey(ordinal)) is not DynamicContent held)
            SetSlotAt(DynKey(ordinal), held = new DynamicContent(DynAt(ordinal)));
        return held;
    }

    /// <summary><see cref="DynContent"/> for a part of the item that is passed by reference (ISO §2023:14.2.3 GR8: the formal parameter "occupies the same storage area as the
    /// argument"): from then on the item's content stands in that cell (§2023:8.5.1.10.3).</summary>
    internal StorageCell DynContentCell(int ordinal)
    {
        if (ordinal < 0) return new StorageCell("");
        var held = HeldContent(ordinal);
        held.PartIsShared = true;
        return held.Cell;
    }

    /// <summary>Move one sending operand of a STRING into the <paramref name="ordinal"/>-th dynamic-length item (<see cref="CobolStringOps.StringTransfer"/>), whose size as a receiver
    /// is its maximum (determination D-DL2). The content grows to the last position a character is moved to, spaces before it, and the statement costs the characters it moves
    /// (ISO §2023:14.9.43.4 GR7, §2023:8.5.1.10.4).</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="national">Whether the item is national, whose content is held as UTF-16BE bytes.</param>
    /// <param name="source">The characters of the sending operand.</param>
    /// <param name="delimiter">The delimiter that ends the operand, or null for DELIMITED BY SIZE.</param>
    /// <param name="pointer">The POINTER item's value, the 1-based position the next character goes to; it advances by the
    /// characters moved.</param>
    /// <param name="overflow">Set when the receiver has no room for the next character, or the pointer is outside it; never
    /// cleared.</param>
    [GeneratedCodeCallable]
    public void DynStringTransfer(int ordinal, int maxSize, bool national, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow)
    {
        var moved = CobolStringOps.Moved(maxSize, source, delimiter, ref pointer, ref overflow, out int at);
        if (!moved.IsEmpty && ordinal >= 0) HeldContent(ordinal).Store(at, moved, national);   // a store into no storage is lost
    }

    /// <summary>Give the <paramref name="ordinal"/>-th dynamic-length item the length <paramref name="size"/> (ISO §2023:14.9.39.4 GR39): the positions it grows by are spaces, the
    /// others keep their content, which is not copied.</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    /// <param name="size">The new length, in characters, at most the item's maximum size.</param>
    /// <param name="national">Whether the item is national, whose content is held as UTF-16BE bytes.</param>
    /// <param name="notAvailable">Set when the storage to grow by cannot be had, and the length stays as it is (GR38); never cleared.</param>
    [GeneratedCodeCallable]
    public void DynResize(int ordinal, int size, bool national, ref bool notAvailable)
    {
        if (ordinal < 0) return;
        try
        {
            HeldContent(ordinal).Resize(size, national);
        }
        catch (OutOfMemoryException)
        {
            notAvailable = true;
        }
    }

    /// <summary>A dynamic-length item's content in a cell of its own, where its parts are read and stored in place and where it grows. Once a part of the item is passed by reference
    /// (<see cref="PartIsShared"/>) the cell never gets smaller, so a formal laid over the part keeps its storage when the item gets shorter.</summary>
    private sealed class DynamicContent(string content)
    {
        public int Length { get; private set; } = content.Length;

        public StorageCell Cell { get; } = new(content);

        public bool PartIsShared { get; set; }

        public string Content
        {
            get => Length == 0 ? "" : Cell.Window(1, Length);
            set
            {
                if (!PartIsShared || value.Length > Cell.Length) Cell.Ref = value;
                else if (value.Length > 0) Cell.StoreWindow(1, value.Length, value);
                Length = value.Length;
            }
        }

        /// <summary>Make the content <paramref name="size"/> characters long, spaces where it grows.</summary>
        public void Resize(int size, bool national)
        {
            int before = Length, end = checked(size * Unit(national));
            ref var area = ref Cell._area;
            if (end > before)
            {
                area.Extend(end, ' ');
                var added = area.Writable()[before..end];   // a longer content may have stood there
                if (national) NationalImage.StoreSpaces(added);
                else added.Fill(' ');
            }
            else if (!PartIsShared) area.Truncate(end);
            Length = end;
        }

        /// <summary>Store <paramref name="characters"/> from the zero-based position <paramref name="at"/> on. The positions between the content's end and it are spaces.</summary>
        public void Store(int at, ReadOnlySpan<char> characters, bool national)
        {
            int start = checked(at * Unit(national));
            if (start + characters.Length * (long)Unit(national) > Length) Resize(checked(at + characters.Length), national);
            var area = Cell._area.Writable();
            if (national) NationalImage.StoreCharacters(area, start, characters);
            else characters.CopyTo(area[start..]);
        }

        private static int Unit(bool national) => national ? NationalImage.BytesPerNational : 1;
    }

    /// <summary>Store the <paramref name="ordinal"/>-th dynamic-length item's new content. The caller has already
    /// applied §2023:8.5.1.10.4's receiving rule (<c>CobolDynString.Store</c>), exactly as it does for a declared
    /// field.</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    /// <param name="content">The item's new content.</param>
    [GeneratedCodeCallable]
    public void SetDynAt(int ordinal, string content)
    {
        if (ordinal < 0) return;   // a store into no storage is lost
        if (SlotAt(DynKey(ordinal)) is DynamicContent held) held.Content = content;
        else SetSlotAt(DynKey(ordinal), content);
    }

    /// <summary>Seed a dynamic-length item's INITIAL content (its VALUE clause, §2023:8.6.4) and return this cell: the
    /// fluent form the generated cell initializers chain onto <c>new StorageCell(…)</c> and
    /// <see cref="Reinitialize"/>.</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    /// <param name="content">The item's new content.</param>
    [GeneratedCodeCallable]
    public StorageCell SeedDyn(int ordinal, string content)
    {
        SetDynAt(ordinal, content);
        return this;
    }

    /// <summary>The area's <paramref name="ordinal"/>-th component, a dynamic-capacity table: one
    /// <see cref="StorageCell"/> per occurrence. Every reference to the table and to its elements goes through it,
    /// the element accessors (<c>RefSending</c> / <c>RefReceiving</c>, §2023:8.5.1.9.2 / §2023:8.5.1.9.3), the CAPACITY
    /// register, SET Format 14, so the table's capacity rules are <see cref="CobolDynTable{T}"/>'s, written once.
    /// <para>ISO §2023:14.6.13.2 GR6 is asked here: "When the internal format of a dynamic-capacity table, as defined by
    /// the implementor, is not correctly formed or does not agree with the corresponding OCCURS clause an
    /// EC-DATA-INCOMPATIBLE exception condition is set to exist." A shared area is the one place a table is read
    /// through a description other than the one that built it (two programs describing one EXTERNAL record), so the
    /// referencing description's FROM minimum <paramref name="min"/> and element storage width
    /// <paramref name="elementWidth"/> arrive with every reference, the twin of <c>CobolDynString.Agree</c>, rule 5.
    /// The table disagrees when its current capacity is below the minimum or its elements are another width, and is
    /// not correctly formed when the area holds no table at this component at all; with checking enabled the fatal
    /// condition is raised, with it off the result is undefined (§2023:14.6.13.1.1) and the reference proceeds, on a table
    /// built from this description when the area had none.</para>
    /// <para>An ordinal below zero is the table of an occurrence out of range, whose complement is the table's ordinal in occurrence 1
    /// (<see cref="CobolTable.WindowPosition"/>): it has that table's description and no occurrence, and a store into it is lost with
    /// it.</para></summary>
    /// <param name="ordinal">The 0-based ordinal of the component; for an occurrence out of range, the complement of the
    /// table's own, and the answer is then a table without occurrences.</param>
    /// <param name="min">The table's minimum capacity, for one that is made here.</param>
    /// <param name="elementWidth">The size of one element, in characters.</param>
    [GeneratedCodeCallable]
    public CobolDynTable<StorageCell> DynTableAt(int ordinal, int min, int elementWidth)
    {
        if (ordinal < 0) return DynTableAt(~ordinal, min, elementWidth).CopyOf(static e => e).WithoutOccurrences();
        if (SlotAt(TableKey(ordinal)) is CobolDynTable<StorageCell> table)
        {
            if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible) && Disagreement(table, min, elementWidth) is { } why)
                RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible, $"a dynamic-capacity table {why} (ISO §2023:14.6.13.2 GR6)");
            return table;
        }
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible,
                $"the storage area holds no dynamic-capacity table at component {ordinal}: the area was created by a "
                + "description that does not agree with this one (ISO §2023:14.6.13.2 GR6)");
        var formed = new CobolDynTable<StorageCell>(() => new StorageCell(new string(' ', elementWidth)), min, null, initialized: false);
        SetSlotAt(TableKey(ordinal), formed);
        return SlotAt(TableKey(ordinal)) as CobolDynTable<StorageCell> ?? formed;   // a view lays it over its argument's
    }

    /// <summary>Why <paramref name="table"/> does not agree with an OCCURS clause of minimum <paramref name="min"/> and
    /// element width <paramref name="elementWidth"/>, or null when it agrees.</summary>
    private static string? Disagreement(CobolDynTable<StorageCell> table, int min, int elementWidth) =>
        table.Capacity < min ? $"has a current capacity of {table.Capacity}, below the OCCURS clause's minimum {min}"
        : table.Capacity > 0 && table.RefSending(1).Length != elementWidth
            ? $"has elements of {table.RefSending(1).Length} positions, and the OCCURS clause's element is {elementWidth}"
        : null;

    /// <summary>Seed the area's <paramref name="ordinal"/>-th component with its dynamic-capacity table and return
    /// this cell, the table's initial state (§2023:8.5.1.9.1: the FROM capacity, each occurrence its element's initial
    /// image), chained onto the cell initializer exactly as <see cref="SeedDyn"/> is.</summary>
    /// <param name="ordinal">The 0-based ordinal of the component.</param>
    /// <param name="table">The table in its initial state.</param>
    [GeneratedCodeCallable]
    public StorageCell SeedDynTable(int ordinal, CobolDynTable<StorageCell> table)
    {
        SetSlotAt(TableKey(ordinal), table);
        return this;
    }

    /// <summary>An element cell's character image: the element's fixed run. An element that has a component of its
    /// own (a table of variable-length elements) is composed with its
    /// <see cref="CellGroupShape"/> instead (<see cref="ComponentAt"/>).</summary>
    private static readonly Func<StorageCell, string> ElementImage = static e => e.Ref;

    /// <summary>Distribute one occurrence's image into a freshly seeded element cell.</summary>
    private static readonly Func<StorageCell, string, StorageCell> ElementStore = static (e, x) =>
    {
        e.Ref = x;
        return e;
    };

    /// <summary>The current content of component <paramref name="ordinal"/>: a dynamic-length item's content, or a
    /// table's occurrences at its current capacity (<paramref name="tableWidth"/> is its element width, <see cref="CellGroupShape.DynamicLengthItem"/> for an item),
    /// §2023:14.9.11.4 GR7's "every occurrence at its current capacity", the declared group's <c>CurrentImage</c> arm.
    /// A table whose elements are variable-length groups (<paramref name="element"/>) contributes each
    /// occurrence at its current extent - the element cell composed with the element's own shape, exactly the
    /// declared table's <c>CurrentImage(static __e =&gt; __e.CurrentImage())</c>.</summary>
    private string ComponentAt(int ordinal, int tableWidth, CellGroupShape? element = null) =>
        CellGroupShape.IsTable(tableWidth)
            ? DynTableAt(ordinal, 0, tableWidth).CurrentImage(element is null ? ElementImage : e => e.ContiguousAt(element))
            : DynAt(ordinal);

    /// <summary>The contiguous image of the variable-length group an element cell holds, by its own
    /// <paramref name="shape"/> (no OCCURS DEPENDING table lies inside a dynamic-capacity table's element:
    /// <c>ImageCapability.CurrentExtentComposes</c>).</summary>
    private string ContiguousAt(CellGroupShape shape) =>
        ContiguousAt(0, shape.Width, 0, shape.DynFixedAt, shape.DynTable, default, 0, shape.Elems);

    /// <summary>Make the <paramref name="k"/>-th carried component the content of component <paramref name="ordinal"/>
    /// through the carrier's one receiving store per component kind, the operations a declared group's
    /// <c>FromVarImage</c> calls too: a dynamic-length item takes <see cref="CobolVarGroup.ReceivedDyn"/> (its slot holds
    /// the item's image, so <paramref name="max"/> counts image characters); a table takes
    /// <see cref="CobolVarGroup.StoreTableComponent{T}"/>, in the element unit its layout code names; a table whose
    /// elements are variable-length groups (<paramref name="element"/>) takes
    /// <see cref="CobolVarGroup.StoreGroupTableComponent{T}"/>, each occurrence carrier stored into its element cell by
    /// the element's own shape. <paramref name="storage"/> is the formal copy-in that keeps every dynamic-length item's
    /// whole content, one level down too.</summary>
    private void StoreComponentAt(int ordinal, int tableWidth, int max, int layout, CobolVarGroup v, int k,
                                  CellGroupShape? element = null, bool storage = false)
    {
        if (!CellGroupShape.IsTable(tableWidth))
        {
            SetDynAt(ordinal, v.ReceivedDyn(k, max, storage));
            return;
        }
        var table = DynTableAt(ordinal, 0, tableWidth);
        if (element is { } shape)
            v.StoreGroupTableComponent(k, table, (e, x) =>
            {
                e.StoreVarGroupAt(0, shape.Width, 0, shape.DynFixedAt, shape.DynMax, shape.DynLayout, shape.DynTable,
                    default, int.MaxValue, x, shape.Elems, storage);
                return e;
            });
        else v.StoreTableComponent(k, table, tableWidth, CobolDynStructure.UnitOf(layout), ElementStore);
    }

    /// <summary>Component <paramref name="ordinal"/> (a dynamic-capacity table whose elements are variable-length groups
    /// of <paramref name="shape"/>) as its occurrences' own §2023:8.5.1.12 carriers, up to its current
    /// capacity: the nested component of <see cref="VarComponent.Elements"/>, each element cell read by the element's
    /// shape (an element cell is a scope of its own, its slots numbered from zero). <paramref name="byReference"/> is
    /// <see cref="VarGroupAt"/>'s, one level down.</summary>
    private CobolVarGroup[] ElementCarriersAt(int ordinal, int tableWidth, CellGroupShape shape, bool byReference = false) =>
        DynTableAt(ordinal, 0, tableWidth).CurrentOccurrencesAs(ElementCarrier(shape, byReference));

    /// <summary>A variable-length group of this area as its §2023:8.5.1.12 component carrier: the group's fixed run (its
    /// <paramref name="width"/> positions of <see cref="Ref"/> from <paramref name="fixedAt"/>, each table's
    /// reservation cut out) and its components from ordinal <paramref name="dynBase"/>, sitting at
    /// <paramref name="dynFixedAt"/> (relative to the group; <paramref name="dynTable"/> is each one's table element
    /// width, <see cref="CellGroupShape.DynamicLengthItem"/> for a dynamic-length item), the same carrier a declared group's generated <c>AsVarImage()</c>
    /// builds. A group that holds an OCCURS DEPENDING table (<paramref name="tail"/>) has it cut to
    /// <paramref name="count"/> occurrences: the table is the run's trailing storage (§2023:13.18.38.3 SR22), and the
    /// activation boundary passes the table's maximum count (§2023:14.8.2.2); the other helpers below take the same pair.
    /// <paramref name="elems"/> is each table component's element shape when its elements are variable-length groups:
    /// that component is carried nested, as its occurrences' own carriers. <paramref name="byReference"/>
    /// marks the carrier of a BY REFERENCE crossing, which states each table's creation of an element
    /// (<see cref="VarComponent.Created"/>) at every level; every other reader takes a value.</summary>
    /// <param name="fixedAt">The 0-based position of the group in the cell; below 0 for an occurrence out of range, which is
    /// no storage.</param>
    /// <param name="width">The size of the group's window, in characters, one element's extent for each table
    /// included.</param>
    /// <param name="dynBase">The ordinal of the group's first component in the cell.</param>
    /// <param name="dynFixedAt">The position of each component in the group, 0-based.</param>
    /// <param name="dynTable">The table element width of each component, <see cref="CellGroupShape.DynamicLengthItem"/> for
    /// a dynamic-length item.</param>
    /// <param name="tail">The group's OCCURS DEPENDING table; its default for a group without one.</param>
    /// <param name="count">How many occurrences of the OCCURS DEPENDING table are used.</param>
    /// <param name="elems">The element shape of each table component whose elements are variable-length groups; null where
    /// there is none.</param>
    /// <param name="byReference">Whether the carrier crosses to a formal parameter BY REFERENCE.</param>
    [GeneratedCodeCallable]
    public CobolVarGroup VarGroupAt(int fixedAt, int width, int dynBase, ReadOnlySpan<int> dynFixedAt,
                                    ReadOnlySpan<int> dynTable, OdoTail tail, int count, CellGroupShape?[]? elems = null,
                                    bool byReference = false)
    {
        // an occurrence out of range is no storage: a group with no character, whose components are empty
        if (fixedAt < 0)
        {
            var none = new VarComponent[dynFixedAt.Length];
            for (int k = 0; k < none.Length; k++) none[k] = elems?[k] is null ? "" : new VarComponent("", Array.Empty<CobolVarGroup>());
            return new CobolVarGroup("", none);
        }
        // The occurrences beyond the OCCURS DEPENDING count carry no components: the table is the
        // group's trailing storage, so they are its last ones - the carrier a declared group builds
        // holds the first `count` occurrences' only.
        var components = new VarComponent[dynFixedAt.Length - tail.CutComponents(count)];
        for (int k = 0; k < components.Length; k++)
        {
            // A table of variable-length elements is a nested component: its occurrences' carriers.
            components[k] = elems?[k] is { } shape
                ? new VarComponent("", ElementCarriersAt(dynBase + k, dynTable[k], shape, byReference))
                : ComponentAt(dynBase + k, dynTable[k]);
            // Storage states the element each INITIALIZED table creates: what a BY REFERENCE view shows
            // past the capacity, and what a store there creates (VarGroupConversion.Reshape / Overlay; ISO §2023:8.5.1.9.5). A table
            // without the phrase states none (CobolDynTable.CreatedAs), and then nothing is allocated for it.
            if (byReference && CellGroupShape.IsTable(dynTable[k])
                && DynTableAt(dynBase + k, 0, dynTable[k])
                    .CreatedAs(elems?[k] is { } es ? ElementCarrier(es, byReference: true) : FixedElementCarrier) is { } creation)
                components[k] = components[k] with { Created = creation };
        }
        string run = RunOf(fixedAt, width, dynFixedAt, dynTable);
        return new CobolVarGroup(tail.Present ? run[..^tail.CutAt(count)] : run, components);
    }

    /// <summary>An element cell of a table whose elements are variable-length groups of <paramref name="shape"/> as its
    /// §2023:8.5.1.12 carrier (an element cell is a scope of its own, its slots numbered from zero).</summary>
    private static Func<StorageCell, CobolVarGroup> ElementCarrier(CellGroupShape shape, bool byReference) =>
        e => e.VarGroupAt(0, shape.Width, 0, shape.DynFixedAt, shape.DynTable, default, 0, shape.Elems, byReference);

    /// <summary>An element cell of fixed image as its element carrier: its fixed run.</summary>
    private static readonly Func<StorageCell, CobolVarGroup> FixedElementCarrier = static e => CobolVarGroup.OfImage(e.Ref);

    /// <summary>Distribute a component carrier into the group, the receiving twin of <see cref="VarGroupAt"/>,
    /// and the twin of a declared group's <c>FromVarImage</c>: the fixed run is stored at its width (padded or
    /// truncated, §2023:14.9.25.4 GR9's fixed part) around the tables' reservations, and each component takes its
    /// carried part (<see cref="StoreComponentAt"/>).
    /// <para>A group that holds an OCCURS DEPENDING table (<paramref name="tail"/>) uses only
    /// <paramref name="count"/> of its occurrences (ISO §2023:13.18.38.4 GR8 a: "only that part of the table area that is
    /// specified by the value of the data item referenced by data-name-1 at the start of the operation will be
    /// used"): the table's remaining occurrences keep their fixed run and their components. The maximum count - GR8 b)
    /// for a depending item inside the group, a record read back, the activation boundary - stores them all.</para>
    /// <para><paramref name="elems"/> is each table component's element shape when its elements are variable-length
    /// groups (the component is then nested, <see cref="VarComponent.Elements"/>), and
    /// <paramref name="storage"/> marks a formal's copy-in, whose dynamic-length items keep their whole content at every
    /// level.</para></summary>
    /// <param name="fixedAt">The 0-based position of the group in the cell; below 0 for an occurrence out of range, which is
    /// no storage.</param>
    /// <param name="width">The size of the group's window, in characters, one element's extent for each table
    /// included.</param>
    /// <param name="dynBase">The ordinal of the group's first component in the cell.</param>
    /// <param name="dynFixedAt">The position of each component in the group, 0-based.</param>
    /// <param name="dynMax">The maximum size of each component: characters of a dynamic-length item, occurrences of a
    /// table.</param>
    /// <param name="dynLayout">The layout code of each component, as <see cref="CellGroupShape"/> describes it.</param>
    /// <param name="dynTable">The table element width of each component, <see cref="CellGroupShape.DynamicLengthItem"/> for
    /// a dynamic-length item.</param>
    /// <param name="tail">The group's OCCURS DEPENDING table; its default for a group without one.</param>
    /// <param name="count">How many occurrences of the OCCURS DEPENDING table are stored.</param>
    /// <param name="v">The carrier to distribute.</param>
    /// <param name="elems">The element shape of each table component whose elements are variable-length groups; null where
    /// there is none.</param>
    /// <param name="storage">Whether the store is a formal parameter's copy-in.</param>
    [GeneratedCodeCallable]
    public void StoreVarGroupAt(int fixedAt, int width, int dynBase, ReadOnlySpan<int> dynFixedAt,
                                ReadOnlySpan<int> dynMax, ReadOnlySpan<int> dynLayout, ReadOnlySpan<int> dynTable,
                                OdoTail tail, int count,
                                CobolVarGroup v, CellGroupShape?[]? elems = null, bool storage = false)
    {
        if (fixedAt < 0) return;   // a store into an occurrence out of range is lost
        string run = v.Fixed;
        if (tail.Present && count < tail.Max)
        {
            string current = RunOf(fixedAt, width, dynFixedAt, dynTable);
            run = tail.KeepUnused(CobolString.Store(run, current.Length), current, count);
        }
        StoreRun(fixedAt, width, dynFixedAt, dynTable, run);
        for (int k = 0, used = dynFixedAt.Length - tail.CutComponents(count); k < used; k++)
            StoreComponentAt(dynBase + k, dynTable[k], dynMax[k], dynLayout[k], v, k, elems?[k], storage);
    }

    /// <summary>A variable-length group of this area as its contiguous image at its current extent, ISO
    /// §2023:8.5.1.11.2: "a variable-length data item behaves in all respects as though it were in fact contiguous with
    /// its neighbors whenever a procedural operation is applied to a group containing it". Each component sits at its
    /// fixed-run position: the declared group's <c>CurrentImage()</c>, composed from the cell.</summary>
    /// <param name="fixedAt">The 0-based position of the group in the cell; below 0 for an occurrence out of range, which is
    /// no storage.</param>
    /// <param name="width">The size of the group's window, in characters, one element's extent for each table
    /// included.</param>
    /// <param name="dynBase">The ordinal of the group's first component in the cell.</param>
    /// <param name="dynFixedAt">The position of each component in the group, 0-based.</param>
    /// <param name="dynTable">The table element width of each component, <see cref="CellGroupShape.DynamicLengthItem"/> for
    /// a dynamic-length item.</param>
    /// <param name="tail">The group's OCCURS DEPENDING table; its default for a group without one.</param>
    /// <param name="count">How many occurrences of the OCCURS DEPENDING table are used.</param>
    /// <param name="elems">The element shape of each table component whose elements are variable-length groups; null where
    /// there is none.</param>
    [GeneratedCodeCallable]
    public string ContiguousAt(int fixedAt, int width, int dynBase, ReadOnlySpan<int> dynFixedAt,
                               ReadOnlySpan<int> dynTable, OdoTail tail, int count,
                               CellGroupShape?[]? elems = null)
    {
        if (fixedAt < 0) return "";   // an occurrence out of range has no character
        string run = RunOf(fixedAt, width, dynFixedAt, dynTable);
        var pos = RunPositions(dynFixedAt, dynTable);
        var sb = new System.Text.StringBuilder(run.Length);
        int at = 0;
        // The occurrences beyond the OCCURS DEPENDING count drop their components with their fixed run:
        // the table is the group's trailing storage, so they are its last ones.
        for (int k = 0, keep = pos.Length - tail.CutComponents(count); k < keep; k++)
        {
            sb.Append(run, at, pos[k] - at);
            at = pos[k];
            sb.Append(ComponentAt(dynBase + k, dynTable[k], elems?[k]));
        }
        // The OCCURS DEPENDING table is the TRAILING storage (§2023:13.18.38.3 SR22) of the run, so the group's current
        // extent is its maximum image less the occurrences beyond the count (§2023:13.18.38.4 GR8).
        sb.Append(run, at, run.Length - at - tail.CutAt(count));
        return sb.ToString();
    }

    /// <summary>The extent table of that contiguous image (determination D-FRA (v)): each
    /// component's fixed-run position and its current length, what a WRITE / REWRITE / RELEASE of the group sends
    /// beside <see cref="ContiguousAt(int, int, int, ReadOnlySpan{int}, ReadOnlySpan{int}, OdoTail, int, CellGroupShape[])"/>, the declared group's <c>CurrentExtents()</c> composed from the cell.</summary>
    /// <param name="width">The size of the group's window, in characters, one element's extent for each table
    /// included.</param>
    /// <param name="dynBase">The ordinal of the group's first component in the cell.</param>
    /// <param name="dynFixedAt">The position of each component in the group, 0-based.</param>
    /// <param name="dynMax">The maximum size of each component: characters of a dynamic-length item, occurrences of a
    /// table.</param>
    /// <param name="dynStructure">The layout code of each component, as <see cref="CellGroupShape"/> describes it.</param>
    /// <param name="dynTable">The table element width of each component, <see cref="CellGroupShape.DynamicLengthItem"/> for
    /// a dynamic-length item.</param>
    /// <param name="tail">The group's OCCURS DEPENDING table; its default for a group without one.</param>
    /// <param name="count">How many occurrences of the OCCURS DEPENDING table are used.</param>
    /// <param name="elems">The element shape of each table component whose elements are variable-length groups; null where
    /// there is none.</param>
    [GeneratedCodeCallable]
    public RecordExtents ContiguousExtentsAt(int width, int dynBase, ReadOnlySpan<int> dynFixedAt,
                                             ReadOnlySpan<int> dynMax, ReadOnlySpan<int> dynStructure,
                                             ReadOnlySpan<int> dynTable, OdoTail tail, int count, CellGroupShape?[]? elems = null)
    {
        var layout = LayoutOf(width, dynFixedAt, dynMax, dynStructure, dynTable, tail);
        // An OCCURS DEPENDING table of fixed-image elements is the layout's LAST component: the record's own length
        // says how many occurrences it holds, so its extent is the count's share of the table. A table of
        // variable-length elements contributes the components of the occurrences the record holds, and the table
        // says the count by how many it describes (OdoTail.CountFrom).
        int comps = dynFixedAt.Length - tail.CutComponents(count);
        bool tableIsComponent = tail.Present && tail.Comps == 0;
        var lengths = new int[comps + (tableIsComponent ? 1 : 0)];
        // An occurrence out of range has no component: its base is below zero, which adding k could bring back.
        for (int k = 0; k < comps && dynBase >= 0; k++) lengths[k] = ComponentAt(dynBase + k, dynTable[k]).Length;
        if (tableIsComponent) lengths[comps] = tail.Width - tail.CutAt(count);
        if (elems is null || dynBase < 0) return layout.ExtentsFrom(lengths);
        var occurrences = new CobolVarGroup[]?[lengths.Length];
        for (int k = 0; k < comps; k++) if (elems[k] is { } shape) occurrences[k] = ElementCarriersAt(dynBase + k, dynTable[k], shape, byReference: false);
        return layout.ExtentsFrom(lengths, k => occurrences[k]);
    }

    /// <summary>The contiguous layout of a cell-backed variable-length group (<see cref="CobolContiguousLayout.Of"/>, the
    /// one builder a declared group's emitted layout calls too): its fixed run is the window less the
    /// tables' reservations, each component sits at its fixed-run position, and <paramref name="dynMax"/> /
    /// <paramref name="dynStructure"/> are the constant data the compiler read off the same items.</summary>
    /// <param name="width">The size of the group's window, in characters, one element's extent for each table
    /// included.</param>
    /// <param name="dynFixedAt">The position of each component in the group, 0-based.</param>
    /// <param name="dynMax">The maximum size of each component: characters of a dynamic-length item, occurrences of a
    /// table.</param>
    /// <param name="dynStructure">The layout code of each component, as <see cref="CellGroupShape"/> describes it.</param>
    /// <param name="dynTable">The table element width of each component, <see cref="CellGroupShape.DynamicLengthItem"/> for
    /// a dynamic-length item.</param>
    /// <param name="tail">The group's OCCURS DEPENDING table; its default for a group without one.</param>
    [GeneratedCodeCallable]
    public static CobolContiguousLayout LayoutOf(int width, ReadOnlySpan<int> dynFixedAt, ReadOnlySpan<int> dynMax,
                                                  ReadOnlySpan<int> dynStructure, ReadOnlySpan<int> dynTable, OdoTail tail) =>
        CobolContiguousLayout.Of(width - VarGroupRunCodec.Reserved(dynTable), RunPositions(dynFixedAt, dynTable), dynMax, dynStructure, dynTable, tail);

    /// <summary>Make a contiguous image the group's content, the inverse of <see cref="ContiguousAt(int, int, int, ReadOnlySpan{int}, ReadOnlySpan{int}, OdoTail, int, CellGroupShape[])"/>, through the
    /// one decomposition (<see cref="CobolContiguousLayout.Decompose"/>, determination D-FRA): by the image's own
    /// <paramref name="extents"/> when they describe it (a record read back with its extent table, D-FRA (v)), otherwise by the take step, each component taking as many characters as the image holds
    /// beyond the fixed material still to come, up to its maximum size. <paramref name="count"/> is the occurrence
    /// count of an OCCURS DEPENDING table of variable-length elements when the image does not state it: the declared group's generated <c>FromContiguousImage</c>, arm for arm.</summary>
    /// <param name="fixedAt">The 0-based position of the group in the cell; below 0 for an occurrence out of range, which is
    /// no storage.</param>
    /// <param name="width">The size of the group's window, in characters, one element's extent for each table
    /// included.</param>
    /// <param name="dynBase">The ordinal of the group's first component in the cell.</param>
    /// <param name="dynFixedAt">The position of each component in the group, 0-based.</param>
    /// <param name="dynMax">The maximum size of each component: characters of a dynamic-length item, occurrences of a
    /// table.</param>
    /// <param name="dynStructure">The layout code of each component, as <see cref="CellGroupShape"/> describes it.</param>
    /// <param name="dynTable">The table element width of each component, <see cref="CellGroupShape.DynamicLengthItem"/> for
    /// a dynamic-length item.</param>
    /// <param name="tail">The group's OCCURS DEPENDING table; its default for a group without one.</param>
    /// <param name="image">The contiguous image; null is the empty string.</param>
    /// <param name="extents">The extent table the image came with, or null.</param>
    /// <param name="fixedForm">Whether the image is the fixed form of a file of fixed-length records.</param>
    /// <param name="count">How many occurrences the OCCURS DEPENDING table holds when the image does not state it.</param>
    /// <returns>Whether the image stated its own occurrence count (<see cref="CobolContiguousLayout.StatesCount"/>);
    /// when it did not, the READ / RETURN stores it again at the count data-name-1 gives.</returns>
    [GeneratedCodeCallable]
    public bool StoreContiguousAt(int fixedAt, int width, int dynBase, ReadOnlySpan<int> dynFixedAt,
                                  ReadOnlySpan<int> dynMax, ReadOnlySpan<int> dynStructure, ReadOnlySpan<int> dynTable,
                                  OdoTail tail, string image, RecordExtents? extents = null, bool fixedForm = false,
                                  int count = int.MaxValue)
    {
        var layout = LayoutOf(width, dynFixedAt, dynMax, dynStructure, dynTable, tail);
        image ??= "";
        StoreVarGroupAt(fixedAt, width, dynBase, dynFixedAt, dynMax, dynStructure, dynTable, tail, int.MaxValue,
            layout.Decompose(image, extents, fixedForm, count));
        return layout.StatesCount(image, extents, fixedForm);
    }

    /// <summary>Each component's position in the group's fixed run:its position in the window less the
    /// reservations of the tables before it.</summary>
    private static int[] RunPositions(ReadOnlySpan<int> dynFixedAt, ReadOnlySpan<int> dynTable)
    {
        var pos = new int[dynFixedAt.Length];
        int cut = 0;
        for (int k = 0; k < pos.Length; k++)
        {
            pos[k] = dynFixedAt[k] - cut;
            cut += CellGroupShape.Reserved(dynTable[k]);
        }
        return pos;
    }

    /// <summary>The group's fixed run: its <paramref name="width"/>-position window with each table's reservation
    /// cut out (<see cref="VarGroupRunCodec.RunOf"/>, the one fixed-run rule).</summary>
    private string RunOf(int fixedAt, int width, ReadOnlySpan<int> dynFixedAt, ReadOnlySpan<int> dynTable) =>
        VarGroupRunCodec.RunOf(FixedRun(fixedAt, width), dynFixedAt, dynTable);

    /// <summary>Store <paramref name="run"/> as the group's fixed run, the receiving twin of <see cref="RunOf"/>
    /// (<see cref="VarGroupRunCodec.WindowOf"/>): padded or truncated to the run's width and laid around the tables'
    /// reservations, which keep their placeholder positions.</summary>
    private void StoreRun(int fixedAt, int width, ReadOnlySpan<int> dynFixedAt, ReadOnlySpan<int> dynTable, string run) =>
        StoreWindow(fixedAt + 1, width, VarGroupRunCodec.WindowOf(run, FixedRun(fixedAt, width), dynFixedAt, dynTable));

    private string FixedRun(int fixedAt, int fixedWidth) => Window(fixedAt + 1, fixedWidth);

    /// <summary>Drop every managed slot: FREE (§2023:14.9.15.4 GR1a, "the contents of any data items located
    /// within the released storage area become undefined"): the byte image and the managed slots are one
    /// storage area and are released together, so a released cell cannot keep a dangling pointer alive.</summary>
    internal void ClearSlots() => _slots = null;

    /// <summary>Return a static cell to its initial state in place (ISO §2023:14.6.2.3.2 action 2):
    /// the byte image becomes <paramref name="image"/> (the declaration's own VALUE-honoring seed) and every
    /// managed slot reads null again, which is §2023:13.18.63's initial state for a pointer or object member with no
    /// VALUE. In place, never a fresh cell, because the cell is the storage a <c>ManagedPointer.At</c> window
    /// aliases: a RECURSIVE unit's WORKING-STORAGE is one static copy (§2023:13.5.4 GR1) and the window keeps naming it,
    /// but the window's generation (<see cref="Generation"/>) does not match, so a pointer taken before the CANCEL
    /// is an invalid address (§2023:8.6.5, §2023:13.18.5.4 GR4) and one taken after is live.</summary>
    /// <param name="image">The characters of the initial state.</param>
    [GeneratedCodeCallable]
    public StorageCell Reinitialize(string image)
    {
        End(StorageEnd.Cancelled);   // §2023:8.6.4: the static item persisted "to … the execution of a CANCEL statement", every pointer taken into the old life is dead
        Ref = image;
        _slots = null;
        return this;   // a dynamic-length item's VALUE is re-seeded by a chained SeedDyn
    }
}
