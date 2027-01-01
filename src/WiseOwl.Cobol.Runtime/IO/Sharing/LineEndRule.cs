// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// What ends the last line of a line sequential or print file before records are added behind it. The characters after the last delimiter are a record of the file (§2023:9.1.7.2, <i>"or the
/// end of file if no line delimiter is present"</i>) and the first record added is its successor (§2023:14.9.51.4 GR18), so without a delimiter between them two records would become one.
/// <para>The question is asked when the records go into the file, not when they are written: another run unit's records may end the file by then, in a line of theirs or not. A reader of
/// the run unit's own view asks it of the file as it is then.</para>
/// </summary>
/// <param name="Delimiter">The bytes that end a line of the file.</param>
/// <param name="FormFeedEnds">Whether a form feed ends the last line too: the file has print controls.</param>
/// <param name="ContinuedLineEnd">Where the line ends that the first added record goes on with (ADVANCING 0 presents it on the line this run unit left open), or -1: a file of that very
/// length gets no delimiter.</param>
internal sealed record LineEndRule(byte[] Delimiter, bool FormFeedEnds, long ContinuedLineEnd = -1)
{
    private const int HeadBytes = 9;

    /// <summary>The bytes to put behind the last byte of <paramref name="file"/>, whose length is <paramref name="length"/>, before the first added record: <see cref="Delimiter"/>, or none.
    /// Of a delimiter of two bytes the first may be there: its writer died between them, and the second is what is owed.
    /// The position of <paramref name="file"/> is not kept.</summary>
    internal ReadOnlySpan<byte> OwedBehind(Stream file, long length)
    {
        if (length == 0 || length == ContinuedLineEnd) return default;
        file.Position = length - 1;
        int last = file.ReadByte();
        return last == '\n' || (FormFeedEnds && last == '\f') ? default : last == Delimiter[0] ? Delimiter.AsSpan(1) : Delimiter;
    }

    /// <summary>A WIRE VALUE: whether a form feed ends a line (1), <see cref="ContinuedLineEnd"/> (8), the delimiter.</summary>
    internal byte[] ToPayload()
    {
        byte[] payload = new byte[HeadBytes + Delimiter.Length];
        payload[0] = FormFeedEnds ? (byte)1 : (byte)0;
        BinaryPrimitives.WriteInt64LittleEndian(payload.AsSpan(1), ContinuedLineEnd);
        Delimiter.CopyTo(payload, HeadBytes);
        return payload;
    }

    /// <summary>Null for a payload that is none.</summary>
    internal static LineEndRule? FromPayload(ReadOnlySpan<byte> payload) =>
        payload.Length < HeadBytes ? null : new(payload[HeadBytes..].ToArray(), payload[0] != 0, BinaryPrimitives.ReadInt64LittleEndian(payload[1..]));
}
