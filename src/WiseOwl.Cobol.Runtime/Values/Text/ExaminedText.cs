// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Values.Text;

/// <summary>
/// The characters of a sending operand where they stand: a string, or the positions of a view of a storage area. A reference-modified item is "a subset of the data item" (ISO
/// §2023:8.4.3.3.4 GR5) and the rules of a statement name the characters it refers to, so a statement that needs the first characters of the rest of an item, <c>A(P:)</c>, or only
/// its length, costs those and never a copy of the rest: a program that walks through a text by <c>A(P:)</c> is linear in the text. The operand is identified once, when the
/// value is taken: its start and its length are fixed from then on.
/// <para>A value over an area sees a store made into the area's characters until the area is given a new image, so a statement whose own stores can reach the operand takes the
/// value again after them, or keeps its characters (<see cref="ToString"/>).</para>
/// <para>The members that examine it have the names of those that take a string, with <c>Text</c> behind (<see cref="CobolString.CompareText(ExaminedText, ExaminedText, char)"/>);
/// the lowering chooses them wherever the operand can be examined where it stands.</para>
/// </summary>
[GeneratedCodeCallable]
public readonly struct ExaminedText
{
    /// <summary>The characters, the byte pairs of the national characters (<see cref="NationalImage"/>), or the bytes of the bits (<see cref="CobolBits"/>).</summary>
    private readonly ReadOnlyMemory<char> _storage;
    private readonly CellPosition _position;

    /// <summary>The bit of <see cref="_storage"/> the first position is, for boolean positions.</summary>
    private readonly int _firstBit;

    internal ExaminedText(ReadOnlyMemory<char> characters)
    {
        _storage = characters;
        Length = characters.Length;
    }

    private ExaminedText(ReadOnlyMemory<char> storage, CellPosition position, int firstBit, int length)
    {
        _storage = storage;
        _position = position;
        _firstBit = firstBit;
        Length = length;
    }

    /// <summary>The national characters of the byte pairs <paramref name="pairs"/>.</summary>
    internal static ExaminedText National(ReadOnlyMemory<char> pairs) => new(pairs, CellPosition.National, 0, pairs.Length / NationalImage.BytesPerNational);

    /// <summary>The <paramref name="length"/> boolean positions of <paramref name="bytes"/> from the zero-based bit <paramref name="firstBit"/> on.</summary>
    internal static ExaminedText Bits(ReadOnlyMemory<char> bytes, int firstBit, int length) => new(bytes, CellPosition.Bit, firstBit, length);

    /// <summary>The characters of <paramref name="text"/>.</summary>
    /// <param name="text">The characters; null counts as empty.</param>
    [GeneratedCodeCallable]
    public static implicit operator ExaminedText(string? text) => new(text.AsMemory());

    /// <summary>The number of positions.</summary>
    internal int Length { get; }

    /// <summary>Whether the positions are bits, each of which holds a boolean value.</summary>
    internal bool IsBits => _position is CellPosition.Bit;

    /// <summary>Whether the positions stand as characters, and need no decoding.</summary>
    internal bool IsCharacters => _position is CellPosition.Character;

    /// <summary>The number of characters this thread copied out of operands examined in place, into a string or decoded from their bytes. What a test counts.</summary>
    [ThreadStatic]
    internal static long CharactersCopied;

    /// <summary>The characters of a text whose positions are characters (<see cref="IsCharacters"/>).</summary>
    internal ReadOnlySpan<char> Characters => _storage.Span;

    /// <summary>The <paramref name="count"/> positions from the zero-based <paramref name="from"/> on.</summary>
    internal ExaminedText Part(int from, int count) => _position switch
    {
        CellPosition.National => National(_storage.Slice(from * NationalImage.BytesPerNational, count * NationalImage.BytesPerNational)),
        CellPosition.Bit => (uint)from <= (uint)Length && (uint)count <= (uint)(Length - from) ? Bits(_storage, _firstBit + from, count)
            : throw new ArgumentOutOfRangeException(nameof(count)),
        _ => new(_storage.Slice(from, count)),
    };

    /// <summary>The <paramref name="count"/> characters from the zero-based <paramref name="from"/> on, as a string.</summary>
    internal string Text(int from, int count)
    {
        if (count == 0) return "";
        // the whole of a string is that string
        if (IsCharacters && count == Length && MemoryMarshal.TryGetString(_storage, out string? text, out int start, out int length) && start == 0 && length == text.Length) return text;
        CharactersCopied += count;
        return _position switch
        {
            CellPosition.National => NationalImage.ReadWindow(_storage.Span, from * NationalImage.BytesPerNational, count),
            CellPosition.Bit => CobolBits.ReadWindow(_storage.Span, _firstBit + from, count),
            _ => new string(_storage.Span.Slice(from, count)),
        };
    }

    /// <summary>Decode the positions from the zero-based <paramref name="from"/> on into <paramref name="characters"/>, which has room for no more than there are. The content is
    /// <paramref name="referenced"/> when the statement takes these characters, and not when they are only sought through (<see cref="NationalImage.Take"/>).</summary>
    internal void Decode(int from, Span<char> characters, bool referenced)
    {
        CharactersCopied += characters.Length;
        if (_position is CellPosition.National)
            NationalImage.Take(_storage.Span.Slice(from * NationalImage.BytesPerNational, characters.Length * NationalImage.BytesPerNational), characters, referenced);
        else CobolBits.ReadWindow(_storage.Span, _firstBit + from, characters.Length).CopyTo(characters);
    }

    /// <summary>Copy the characters from the zero-based <paramref name="from"/> on into <paramref name="characters"/>, which has room for no more than there are.</summary>
    internal void CopyTo(int from, Span<char> characters)
    {
        if (!IsCharacters)
        {
            Decode(from, characters, referenced: true);
            return;
        }
        CharactersCopied += characters.Length;
        Characters.Slice(from, characters.Length).CopyTo(characters);
    }

    /// <summary>The characters, as a string.</summary>
    [GeneratedCodeCallable]
    public string AsString() => Text(0, Length);

    /// <inheritdoc cref="AsString"/>
    public override string ToString() => AsString();
}

/// <summary>
/// A walk over the characters of an <see cref="ExaminedText"/>: those that stand as characters are read there, and those that are bytes or bits are decoded a block at a time, so the
/// walk costs the positions it reaches. It holds one block. A position outside it takes another, which starts at that position, or ends there when the walk goes backward.
/// </summary>
internal ref struct TextCursor
{
    private const int FirstBlock = 64, LargestBlock = 4096;

    private readonly ExaminedText _text;
    private readonly bool _referenced;
    private ReadOnlySpan<char> _block;
    private int _from;
    private int _size;
    private char[]? _decoded;

    /// <summary>A walk over <paramref name="text"/>, whose content the statement refers to unless <paramref name="referenced"/> is false (<see cref="ExaminedText.Decode"/>).</summary>
    public TextCursor(scoped in ExaminedText text, bool referenced = true)
    {
        _text = text;
        _referenced = referenced;
        _size = FirstBlock;
        Length = text.Length;
        if (text.IsCharacters) _block = text.Characters;
    }

    /// <summary>A walk over the characters of <paramref name="text"/>.</summary>
    public TextCursor(ReadOnlySpan<char> text)
    {
        _block = text;
        Length = text.Length;
    }

    /// <summary>The number of positions of the text.</summary>
    public int Length { get; }

    /// <summary>The character at the zero-based <paramref name="position"/>.</summary>
    public char this[int position]
    {
        get
        {
            int at = position - _from;
            return (uint)at < (uint)_block.Length ? _block[at] : Span(position, 1)[0];
        }
    }

    /// <summary>The <paramref name="count"/> characters from <paramref name="from"/> on.</summary>
    public ReadOnlySpan<char> Span(int from, int count)
    {
        if (!_text.IsCharacters && (from < _from || from + (long)count > _from + (long)_block.Length)) Load(from, count);
        return _block.Slice(from - _from, count);
    }

    /// <summary>The characters from <paramref name="from"/> on that stand together: all of them, or the rest of a block. None from the end on.</summary>
    public ReadOnlySpan<char> Rest(int from)
    {
        if (from >= Length) return default;
        _ = this[from];
        return _block[(from - _from)..];
    }

    private void Load(int from, int count)
    {
        ArgumentOutOfRangeException.ThrowIfGreaterThan(count, Length - from);
        int size = Math.Min(Length, Math.Max(count, _size));
        _size = Math.Min(LargestBlock, 2 * _size);
        // a walk that goes backward takes the block that ends with what it asks for
        int start = from < _from ? Math.Max(0, from + count - size) : from;
        size = Math.Min(size, Length - start);
        if (_decoded is null || _decoded.Length < size) _decoded = new char[size];
        var block = _decoded.AsSpan(0, size);
        _text.Decode(start, block, _referenced);
        _block = block;
        _from = start;
    }

    /// <summary>The first occurrence of <paramref name="value"/> that lies in the positions from <paramref name="from"/> up to <paramref name="end"/>; −1 when none does.</summary>
    public int IndexOf(ReadOnlySpan<char> value, int from, int end)
    {
        for (int window = FirstBlock; end - from >= value.Length; window = Math.Min(LargestBlock, 2 * window))
        {
            int count = Searched(window, value.Length, end - from), found = Span(from, count).IndexOf(value);
            if (found >= 0) return from + found;
            from += count - value.Length + 1;
        }
        return -1;
    }

    /// <summary>The last occurrence of <paramref name="value"/> that lies in the positions from <paramref name="from"/> up to <paramref name="end"/>; −1 when none does.</summary>
    public int LastIndexOf(ReadOnlySpan<char> value, int from, int end)
    {
        for (int window = FirstBlock; end - from >= value.Length; window = Math.Min(LargestBlock, 2 * window))
        {
            int count = Searched(window, value.Length, end - from), found = Span(end - count, count).LastIndexOf(value);
            if (found >= 0) return end - count + found;
            end -= count - value.Length + 1;
        }
        return -1;
    }

    /// <summary>How many of the <paramref name="rest"/> positions one step of a search looks at: all of them where they stand as characters, else a block, which a value that starts
    /// at its last position still lies in.</summary>
    private readonly int Searched(int window, int sought, int rest) =>
        _text.IsCharacters ? rest : (int)Math.Min(rest, (long)Math.Max(window, sought) + sought - 1);
}
