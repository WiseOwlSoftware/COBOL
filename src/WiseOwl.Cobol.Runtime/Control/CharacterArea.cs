// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Runtime.Verbs;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The one form of a storage area several descriptions share: the characters every view of the area windows (ISO §2023:13.18.44.4 GR1). A class of
/// REDEFINES entries declares one as its field, in its record or its program, and a <see cref="StorageCell"/> holds one for storage that is reached from
/// elsewhere (EXTERNAL, BASED, ADDRESS OF, a BY REFERENCE argument).
/// <para>A reference through a view costs the view, never the area. A store writes its own positions in place (<see cref="StoreWindow"/>,
/// <see cref="StoreBitWindow"/>, <see cref="StoreNationalWindow"/>) and a view's read copies its own positions alone, so a loop over the elements of a table
/// is linear in the table. The whole area as a string (<see cref="Image"/>) is composed when something asks for it and kept until the next store, and a store
/// of the whole area keeps the string it is given.</para>
/// <para>A copy of this value shares the characters with the original, as a copy of a record struct shares the array of a table, so a record's content is
/// copied through its image or its leaves and never by copying the struct.</para>
/// </summary>
[GeneratedCodeCallable]
public struct CharacterArea
{
    /// <summary>The area's image, null while <see cref="_chars"/> holds a later content; when both are set they are equal. Both are null in the default value, an area of
    /// no position, which an occurrence out of range reads.</summary>
    private string? _image;

    /// <summary>The characters a store writes in place, null until the first store of a part of the area.</summary>
    private char[]? _chars;

    /// <summary>How many positions of <see cref="_chars"/> the area has. The rest is room an area that grows (<see cref="Extend"/>) has ahead.</summary>
    private int _held;

    /// <summary>An area that holds <paramref name="image"/>.</summary>
    /// <param name="image">The content, one character for each position.</param>
    [GeneratedCodeCallable]
    public CharacterArea(string image) => _image = image;

    /// <summary>How many times this thread copied a whole area, to compose an image or to make an area writable. What a test counts: references through views alone copy an
    /// area at most once.</summary>
    [ThreadStatic]
    internal static long AreaCopies;

    /// <summary>The whole area. The string is a value: a later store into the area leaves it as it is.</summary>
    [GeneratedCodeCallable]
    public string Image
    {
        get => _image ??= Composed();
        set
        {
            _image = value;
            _chars = null;
            _held = 0;
        }
    }

    /// <summary>The whole area, for a member that does not change its record: <see cref="Image"/>, which it reads when it is composed already and otherwise does not keep.</summary>
    [GeneratedCodeCallable]
    public readonly string ToImage() => _image ?? Composed();

    private readonly string Composed()
    {
        if (_chars is null) return "";
        AreaCopies++;
        return new string(_chars, 0, _held);
    }

    /// <summary>Whether the area is the default value, storage that does not exist: every view of it is the empty value and not a window of spaces
    /// (<see cref="CobolString.Window(string?, int, int)"/> of a null image).</summary>
    private readonly bool IsNoStorage => _image is null && _chars is null;

    /// <summary>The number of character positions of the area.</summary>
    internal readonly int Length => _image?.Length ?? _held;

    /// <summary>The area's characters, to read.</summary>
    internal readonly ReadOnlySpan<char> Characters => _image is { } image ? image : _chars.AsSpan(0, _held);

    /// <summary>The area's characters, to store into: from here on <see cref="_image"/> is composed again when it is asked for.</summary>
    internal Span<char> Writable()
    {
        if (_chars is null)
        {
            AreaCopies++;
            string image = _image ?? "";
            _chars = GC.AllocateUninitializedArray<char>(image.Length);
            image.CopyTo(_chars);
            _held = image.Length;
        }
        _image = null;
        return _chars.AsSpan(0, _held);
    }

    /// <summary>Drop the positions of the area past <paramref name="length"/>. The room they had stays.</summary>
    internal void Truncate(int length)
    {
        if (length >= Length) return;
        Writable();
        _held = length;
    }

    /// <summary>Make the area <paramref name="length"/> positions long when it is shorter, the new ones filled with <paramref name="fill"/>: the content of a dynamic-length item grows
    /// (ISO §2023:8.5.1.10.4). It is copied only when the room it has is used up, and then gets twice the room, so filling an item part by part costs the parts.</summary>
    internal void Extend(int length, char fill)
    {
        int before = Length;
        if (length <= before) return;
        if (_chars is null || _chars.Length < length)
        {
            AreaCopies++;
            var room = GC.AllocateUninitializedArray<char>((int)Math.Min(Array.MaxLength, Math.Max(length, 2L * before)));
            Characters.CopyTo(room);
            _chars = room;
        }
        _image = null;
        _held = length;
        _chars.AsSpan(before, length - before).Fill(fill);
    }

    /// <summary>The characters of a view: <paramref name="length"/> positions from 1-based <paramref name="leftmost"/>, by the window rule
    /// (<see cref="CobolString.Window(string?, int, int)"/>).</summary>
    /// <param name="leftmost">The 1-based position in the area where the view starts; below 1 for a view of no
    /// storage.</param>
    /// <param name="length">The length of the view, in positions.</param>
    [GeneratedCodeCallable]
    public string Window(int leftmost, int length) =>
        leftmost == 1 && length == Length ? Image : IsNoStorage ? "" : CobolString.Window(Characters, leftmost, length);   // the whole area is its image, composed once

    /// <summary>Store <paramref name="slice"/> through a view, by the store rule of a window (<see cref="CobolString.WindowInto"/>): every position outside the view keeps
    /// its content (ISO §2023:13.18.44.4 GR1).</summary>
    /// <param name="leftmost">The 1-based position in the area where the view starts; below 1 for a view of no
    /// storage.</param>
    /// <param name="length">The length of the view, in positions.</param>
    /// <param name="slice">The characters to store; a shorter value is padded with spaces, null is the empty string.</param>
    [GeneratedCodeCallable]
    public void StoreWindow(int leftmost, int length, string? slice)
    {
        if (leftmost == 1 && slice?.Length == length && length == Length) Image = slice;
        else CobolString.StoreWindow(Writable(), leftmost, length, slice, ' ');
    }

    /// <summary>The reference-modified part of a view, by the rule of <see cref="CobolString.RefMod"/>: the slice of <paramref name="leftmost"/> and
    /// <paramref name="length"/> of the <paramref name="viewLength"/> positions from 1-based <paramref name="view"/> (ISO §2023:8.4.3.3.4 GR5).</summary>
    /// <param name="view">The 1-based position in the area where the view starts; below 1 for a view of no storage.</param>
    /// <param name="viewLength">The length of the whole view, in positions.</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public readonly string Slice(int view, int viewLength, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        var (start, count) = CobolString.SliceOf(leftmost, length, view < 1 || IsNoStorage ? 0 : viewLength, allowZeroLength, "item");
        return count == 0 ? "" : CobolString.Window(Characters, view + start, count);
    }

    /// <summary>Store <paramref name="slice"/> into a reference-modified part of a view, by the rule of <see cref="CobolString.SpliceInto"/>: the slice of
    /// <paramref name="leftmost"/> and <paramref name="length"/> lies in the <paramref name="viewLength"/> positions from 1-based <paramref name="view"/>
    /// (ISO §2023:8.4.3.3.4 GR5), and every position outside it keeps its content.</summary>
    /// <param name="view">The 1-based position in the area where the view starts; below 1 for a view of no storage.</param>
    /// <param name="viewLength">The length of the whole view, in positions.</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="slice">The characters to store; null is the empty string.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public void StoreSlice(int view, int viewLength, Occurrence leftmost, Occurrence length, string? slice, char pad, bool allowZeroLength, bool repeat)
    {
        var (start, count) = CobolString.SliceOf(leftmost, length, view < 1 || IsNoStorage ? 0 : viewLength, allowZeroLength, "receiver");
        if (count == 0) return;
        var area = Writable();
        // a view may be longer than what its area holds (CobolString.Window): the positions past the end are not storage
        int from = Math.Min(area.Length, view - 1 + start);
        int held = Math.Min(count, area.Length - from);
        CobolString.StoreSlice(area.Slice(from, held), slice, pad, repeat);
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

    /// <summary>Where the reference-modified part of a view stands, for a STRING whose receiver it is: its 1-based first position in the area, and its
    /// <paramref name="size"/> in positions, by the range rule of <see cref="StoreSlice"/> (ISO §2023:8.4.3.3.4 GR5).</summary>
    /// <param name="view">The 1-based position in the area where the view starts; below 1 for a view of no storage.</param>
    /// <param name="viewLength">The length of the whole view, in positions.</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="size">The length of the slice, in positions.</param>
    [GeneratedCodeCallable]
    public readonly int SliceAt(int view, int viewLength, Occurrence leftmost, Occurrence length, bool allowZeroLength, out int size)
    {
        (int start, size) = CobolString.SliceOf(leftmost, length, view < 1 || IsNoStorage ? 0 : viewLength, allowZeroLength, "receiver");
        return view + start;
    }

    /// <summary>Move one sending operand of a STRING into the <paramref name="size"/> positions from 1-based <paramref name="leftmost"/>, by the rule of
    /// <see cref="CobolStringOps.StringTransfer"/>: only the positions it writes change (ISO §2023:14.9.43.4 GR7), and only they cost.</summary>
    /// <param name="leftmost">The 1-based position in the area where the receiver starts; below 1 for no storage.</param>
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
        var moved = CobolStringOps.Moved(leftmost < 1 || IsNoStorage ? 0 : size, source, delimiter, ref pointer, ref overflow, out int at);
        if (moved.IsEmpty) return;
        var area = Writable();
        int from = Math.Min(area.Length, leftmost - 1 + at);   // a view may be longer than what its area holds, as in StoreSlice
        moved[..Math.Min(moved.Length, area.Length - from)].CopyTo(area[from..]);
    }

    /// <summary><see cref="Window"/> examined where it stands. A view that its area does not hold in full has the characters of <see cref="Window"/>.</summary>
    /// <param name="view">The 1-based position in the area where the view starts; below 1 for a view of no storage.</param>
    /// <param name="length">The length of the view, in positions.</param>
    [GeneratedCodeCallable]
    public readonly ExaminedText WindowText(int view, int length) => view >= 1 && length >= 0 && length <= Length - (view - 1)
        ? new ExaminedText(Held.Slice(view - 1, length)) : IsNoStorage ? "" : CobolString.Window(Characters, view, length);

    /// <summary><see cref="Slice"/> examined where it stands.</summary>
    /// <param name="view">The 1-based position in the area where the view starts; below 1 for a view of no storage.</param>
    /// <param name="viewLength">The length of the whole view, in positions.</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public readonly ExaminedText SliceText(int view, int viewLength, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        var (start, count) = CobolString.SliceOf(leftmost, length, view < 1 || IsNoStorage ? 0 : viewLength, allowZeroLength, "item");
        return count == 0 ? default : WindowText(view + start, count);
    }

    /// <summary>The area's characters, to hold on to: a later store in place is seen through them.</summary>
    private readonly ReadOnlyMemory<char> Held => _image is { } image ? image.AsMemory() : _chars.AsMemory(0, _held);

    /// <summary>The boolean positions of a bit view (<see cref="CobolBits.ReadWindow(string?, int, int)"/>).</summary>
    /// <param name="startBit">The 0-based bit in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="count">How many boolean positions the view has.</param>
    [GeneratedCodeCallable]
    public readonly string BitWindow(int startBit, int count) => IsNoStorage ? "" : CobolBits.ReadWindow(Characters, startBit, count);

    /// <summary>Store <paramref name="bits"/> through a bit view; every other bit of the area keeps its value (<see cref="CobolBits.WriteWindow"/>, ISO §2023:8.5.1.6.3).</summary>
    /// <param name="startBit">The 0-based bit in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="bits">The boolean characters '0' and '1' to store, one for each bit.</param>
    [GeneratedCodeCallable]
    public void StoreBitWindow(int startBit, string bits) => CobolBits.StoreWindow(Writable(), startBit, bits);

    /// <summary><see cref="Slice"/> of a bit view: the slice is counted in its <paramref name="positions"/> boolean positions, and only its own bits are read.</summary>
    /// <param name="startBit">The 0-based bit in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public readonly string BitSlice(int startBit, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        var (start, count) = CobolString.SliceOf(leftmost, length, startBit < 0 || IsNoStorage ? 0 : positions, allowZeroLength, "item");
        return count == 0 ? "" : CobolBits.ReadWindow(Characters, startBit + start, count);
    }

    /// <summary><see cref="StoreSlice"/> of a bit view.</summary>
    /// <param name="startBit">The 0-based bit in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="slice">The characters to store; null is the empty string.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public void StoreBitSlice(int startBit, int positions, Occurrence leftmost, Occurrence length, string? slice, char pad, bool allowZeroLength, bool repeat)
    {
        var (start, count) = CobolString.SliceOf(leftmost, length, startBit < 0 || IsNoStorage ? 0 : positions, allowZeroLength, "receiver");
        if (count == 0) return;
        Span<char> bits = count <= 256 ? stackalloc char[count] : new char[count];
        CobolString.StoreSlice(bits, slice, pad, repeat);
        CobolBits.StoreWindow(Writable(), startBit + start, bits);
    }

    /// <summary>The national characters of a national view (<see cref="NationalImage.ReadWindow(string?, int, int)"/>).</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    [GeneratedCodeCallable]
    public readonly string NationalWindow(int startByte, int positions) => IsNoStorage ? "" : NationalImage.ReadWindow(Characters, startByte, positions);

    /// <summary>Store <paramref name="value"/> through a national view (<see cref="NationalImage.StoreWindow"/>).</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="value">The national characters to store.</param>
    [GeneratedCodeCallable]
    public void StoreNationalWindow(int startByte, int positions, string value) => NationalImage.StoreWindow(Writable(), startByte, positions, value);

    /// <summary><see cref="Slice"/> of a national view: the slice is counted in its <paramref name="positions"/> national positions, and only its own bytes are decoded.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public readonly string NationalSlice(int startByte, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        var (start, count) = CobolString.SliceOf(leftmost, length, startByte < 0 || IsNoStorage ? 0 : positions, allowZeroLength, "item");
        return count == 0 ? "" : NationalImage.ReadWindow(Characters, startByte + NationalImage.BytesPerNational * start, count);
    }

    /// <summary><see cref="StoreSlice"/> of a national view.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="slice">The characters to store; null is the empty string.</param>
    /// <param name="pad">The character that fills the slice behind a shorter value.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="repeat">Whether a shorter value is repeated to fill the slice, as an ALL literal is, and not
    /// padded.</param>
    [GeneratedCodeCallable]
    public void StoreNationalSlice(int startByte, int positions, Occurrence leftmost, Occurrence length, string? slice, char pad, bool allowZeroLength, bool repeat)
    {
        var (start, count) = CobolString.SliceOf(leftmost, length, startByte < 0 || IsNoStorage ? 0 : positions, allowZeroLength, "receiver");
        if (count == 0) return;
        Span<char> characters = count <= 256 ? stackalloc char[count] : new char[count];
        CobolString.StoreSlice(characters, slice, pad, repeat);
        NationalImage.StoreCharacters(Writable(), startByte + NationalImage.BytesPerNational * start, characters);
    }

    /// <summary><see cref="StoreNationalSlice"/> of the leading positions of a text examined where it stands.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions.</param>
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

    /// <summary><see cref="SliceAt"/> of a national view: the zero-based byte the slice starts at.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    /// <param name="size">The length of the slice, in national positions.</param>
    [GeneratedCodeCallable]
    public readonly int NationalSliceAt(int startByte, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength, out int size)
    {
        (int start, size) = CobolString.SliceOf(leftmost, length, startByte < 0 || IsNoStorage ? 0 : positions, allowZeroLength, "receiver");
        return startByte + NationalImage.BytesPerNational * start;
    }

    /// <summary><see cref="StringTransfer"/> into the <paramref name="size"/> national positions from <paramref name="startByte"/> on.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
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
        var moved = CobolStringOps.Moved(startByte < 0 || IsNoStorage ? 0 : size, source, delimiter, ref pointer, ref overflow, out int at);
        if (!moved.IsEmpty) NationalImage.StoreCharacters(Writable(), startByte + NationalImage.BytesPerNational * at, moved);
    }

    /// <summary><see cref="NationalWindow"/> examined where it stands.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    [GeneratedCodeCallable]
    public readonly ExaminedText NationalWindowText(int startByte, int positions) => startByte >= 0 && positions <= (Length - startByte) / NationalImage.BytesPerNational
        ? ExaminedText.National(Held.Slice(startByte, positions * NationalImage.BytesPerNational)) : NationalWindow(startByte, positions);

    /// <summary><see cref="NationalSlice"/> examined where it stands.</summary>
    /// <param name="startByte">The 0-based byte in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public readonly ExaminedText NationalSliceText(int startByte, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        var (start, count) = CobolString.SliceOf(leftmost, length, startByte < 0 || IsNoStorage ? 0 : positions, allowZeroLength, "item");
        return count == 0 ? default : NationalWindowText(startByte + NationalImage.BytesPerNational * start, count);
    }

    /// <summary><see cref="BitWindow"/> examined where it stands.</summary>
    /// <param name="startBit">The 0-based bit in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="count">How many boolean positions the view has.</param>
    [GeneratedCodeCallable]
    public readonly ExaminedText BitWindowText(int startBit, int count) => startBit >= 0 && count >= 0 && startBit + (long)count <= (long)Length * CobolBits.BitsPerByte
        ? ExaminedText.Bits(Held, startBit, count) : BitWindow(startBit, count);

    /// <summary><see cref="BitSlice"/> examined where it stands.</summary>
    /// <param name="startBit">The 0-based bit in the area where the view starts; below 0 for a view of no storage.</param>
    /// <param name="positions">The length of the whole view, in its own positions (bits or national characters).</param>
    /// <param name="leftmost">The 1-based leftmost position of the reference modifier, within the view.</param>
    /// <param name="length">The length of the reference modifier, in positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is allowed (<c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c>).</param>
    [GeneratedCodeCallable]
    public readonly ExaminedText BitSliceText(int startBit, int positions, Occurrence leftmost, Occurrence length, bool allowZeroLength)
    {
        var (start, count) = CobolString.SliceOf(leftmost, length, startBit < 0 || IsNoStorage ? 0 : positions, allowZeroLength, "item");
        return count == 0 ? default : BitWindowText(startBit + start, count);
    }
}
