// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers;

namespace WiseOwl.Cobol.Runtime.Values.Text;

/// <summary>
/// The part of a text a statement changes: the positions from the first changed one to the last, with the characters they have afterwards. The text itself stays as it is while the
/// statement examines it, and what is outside the part is neither copied nor stored, so an INSPECT statement, which replaces "each properly matched occurrence" (ISO
/// §2023:14.9.22.4 GR7), costs the positions of a long text it examines.
/// <para>A position may be changed again, and changes may come from the left or from the right. The buffer is pooled; <see cref="ToString"/> ends the edit and returns it.</para>
/// </summary>
internal sealed class ChangedPart(ExaminedText text)
{
    private const int FirstRoom = 64;

    private char[] _buffer = [];

    /// <summary>The position of the text that the first character of the buffer stands for.</summary>
    private int _base;
    private int _from;
    private int _to;

    /// <summary>The 1-based position of the text the part starts at; zero when nothing changed.</summary>
    public int Leftmost => _to == _from ? 0 : _from + 1;

    /// <summary>The <paramref name="count"/> positions from the zero-based <paramref name="position"/> on, for the caller to write every one of them. The positions between them and the
    /// part keep their characters and join it.</summary>
    public Span<char> Change(int position, int count)
    {
        if (_to == _from) _from = _to = position;
        int from = Math.Min(_from, position), to = Math.Max(_to, position + count);
        if (from < _base || to > _base + (long)_buffer.Length) MakeRoom(from, to);
        if (position > _to) text.CopyTo(_to, At(_to, position - _to));
        else if (position + count < _from) text.CopyTo(position + count, At(position + count, _from - position - count));
        (_from, _to) = (from, to);
        return At(position, count);
    }

    /// <summary>The characters of the part, and the end of the edit.</summary>
    public override string ToString()
    {
        string part = new(At(_from, _to - _from));
        ExaminedText.CharactersCopied += part.Length;
        Return();
        return part;
    }

    private Span<char> At(int position, int count) => _buffer.AsSpan(position - _base, count);

    /// <summary>Room for the positions from <paramref name="from"/> up to <paramref name="to"/>, and as much again on the side the part grows to.</summary>
    private void MakeRoom(int from, int to)
    {
        var part = _to == _from ? default : At(_from, _to - _from);
        var larger = ArrayPool<char>.Shared.Rent((int)Math.Min(text.Length, Math.Max(FirstRoom, 2L * (to - from))));
        int start = from < _from ? Math.Max(0, to - larger.Length) : from;
        part.CopyTo(larger.AsSpan(_from - start));
        Return();
        (_buffer, _base) = (larger, start);
    }

    private void Return()
    {
        if (_buffer.Length > 0) ArrayPool<char>.Shared.Return(_buffer);
        (_buffer, _base) = ([], 0);
    }
}
