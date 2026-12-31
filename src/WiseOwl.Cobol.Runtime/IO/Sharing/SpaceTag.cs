// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The tag at the end of a space for appended records (<see cref="LoggedSpace"/>), and what a COMMIT that was stopped, by a kill or a power failure, can leave of a space.
/// <para>Each write into a space is of whole records, or begins or ends where the tag does, and a medium has all of a block of a write or nothing. So a place holds its true bytes, or zeros and the
/// tag, and the one can only become the other at the end of a block or where the tag begins. Anything else is another program's, even where some of its bytes are equal to ours.</para>
/// </summary>
/// <param name="At">Where the tag begins in the file.</param>
/// <param name="Bytes">Random bytes, then the true last byte of the space: a program that appends asks it whether the last line is ended. One byte has no room for both: then the tag is a byte that is not
/// the true one, and a program that finds it there before it appends carries the COMMIT out first.</param>
internal sealed record SpaceTag(long At, byte[] Bytes)
{
    /// <summary>A WIRE VALUE: how many bytes it has at most.</summary>
    private const int Longest = LoggedSpace.RandomBytes + 1;

    /// <summary>Fewer bytes of the tag than this in a record can be another program's by chance.</summary>
    private const int Telling = 4;

    /// <summary>What an empty line has for a tag: a line sequential record cannot begin with this character ('71', §2023:9.1.13.10 GR1).</summary>
    private const byte NoLineBeginsWith = 0x1A;

    /// <summary>The smallest unit that a medium writes whole or not at all.</summary>
    internal const int MediumBlock = 512;

    internal long End => At + Bytes.Length;

    /// <summary>The tag of <paramref name="space"/>, for the records of <paramref name="changes"/> and perhaps those of others behind them. <paramref name="last"/> is the true last byte.</summary>
    internal static SpaceTag Of(LoggedSpace space, LoggedChanges changes, bool hasFollowers, byte last)
    {
        int length = (int)Math.Min(Longest, space.Length);
        if (length == 1) return new(space.Offset, [changes.Form is { Kind: RecordFormKind.Lines } && last != NoLineBeginsWith ? NoLineBeginsWith : (byte)(last ^ 0xFF)]);
        if (!hasFollowers && changes.AppendedLength > length)
        {
            // A record of which only the last few bytes are the tag's: it begins behind that one.
            int number = changes.AppendedRecordAt(changes.AppendedLength - length);
            var (offset, size) = changes.AppendedExtent(number);
            int within = (int)(offset + size - (changes.AppendedLength - length));
            if (within < Telling && within < size && length - within > Telling) length -= within;
        }
        byte[] bytes = new byte[length];
        space.Random.AsSpan(0, length - 1).CopyTo(bytes);
        bytes[^1] = last;
        return new(space.End - length, bytes);
    }

    /// <summary>Whether <paramref name="have"/>, which a file holds from <paramref name="at"/> on, can be what a stopped COMMIT leaves where <paramref name="wanted"/> belongs, which is as long and ends the
    /// space's place or goes on behind it (<paramref name="endsThePlace"/>). The last byte of a place can be there before the rest: the tag ends with it, and whoever repairs a file that is too short
    /// writes it first. <paramref name="tag"/> is null in a place without one.</summary>
    internal static bool CanBeLeft(SpaceTag? tag, long at, ReadOnlySpan<byte> have, ReadOnlySpan<byte> wanted, bool endsThePlace)
    {
        for (int from = 0, to; from < have.Length; from = to)
        {
            to = (int)Math.Min(have.Length, (((at + from) / MediumBlock + 1) * MediumBlock) - at);
            int tagFrom = tag is null || tag.End <= at + from ? to : (int)Math.Clamp(tag.At - at, from, to);
            bool canEndFirst = endsThePlace && to == wanted.Length && have[to - 1] == wanted[to - 1];
            if (!have[from..to].SequenceEqual(wanted[from..to])
                && !IsUnwritten(tag, at, have, from, tagFrom, to, canEndFirst)
                && !(have[from..tagFrom].SequenceEqual(wanted[from..tagFrom]) && IsUnwritten(tag, at, have, tagFrom, tagFrom, to, canEndFirst))) return false;
        }
        return true;
    }

    /// <summary>Whether <paramref name="have"/> has zeros from <paramref name="from"/> to <paramref name="tagFrom"/>, and the tag or zeros from there to <paramref name="to"/>.</summary>
    private static bool IsUnwritten(SpaceTag? tag, long at, ReadOnlySpan<byte> have, int from, int tagFrom, int to, bool canEndFirst)
    {
        if (have[from..tagFrom].ContainsAnyExcept((byte)0) && !(canEndFirst && tagFrom == to && !have[from..(to - 1)].ContainsAnyExcept((byte)0))) return false;
        if (tagFrom == to) return true;
        return IsUnwrittenTag(have, to) || (canEndFirst && IsUnwrittenTag(have, to - 1));

        bool IsUnwrittenTag(ReadOnlySpan<byte> have, int end) =>
            !have[tagFrom..end].ContainsAnyExcept((byte)0) || have[tagFrom..end].SequenceEqual(tag!.Bytes.AsSpan((int)(at + tagFrom - tag.At), end - tagFrom));
    }
}
