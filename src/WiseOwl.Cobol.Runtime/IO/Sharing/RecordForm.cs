// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>WIRE VALUES of how the records of a plain file lie in it.</summary>
internal enum RecordFormKind : byte
{
    /// <summary>Lines, each with its end, print controls among them.</summary>
    Lines = 0,

    /// <summary>Blocks of one length, with nothing between them.</summary>
    Fixed = 1,

    /// <summary>Each behind a head that has its length (<see cref="RecordFraming"/>).</summary>
    Framed = 2,
}

/// <summary>How the records of a plain file lie in it, which tells where one ends: whoever repairs the file after a power failure cuts nothing off in the middle of a record of another program, and
/// locks a record by its number.</summary>
/// <param name="Kind">The form.</param>
/// <param name="Length">The length of a <see cref="RecordFormKind.Fixed"/> record, and of the largest <see cref="RecordFormKind.Framed"/> one that the connector describes; 0 for lines.</param>
internal readonly record struct RecordForm(RecordFormKind Kind, int Length)
{
    /// <summary>The length of the smallest <see cref="RecordFormKind.Framed"/> record that the connector describes.</summary>
    internal int Smallest { get; init; }

    /// <summary>Fills the span from an offset on, and says how many bytes there were.</summary>
    internal delegate int ReadAt(long offset, Span<byte> into);

    /// <summary>How many bytes a file of <paramref name="length"/> bytes lacks to the end of its last record. A power failure can leave a part of a block; every record behind it would be read
    /// shifted.</summary>
    internal int LackingBehind(long length) => Kind is RecordFormKind.Fixed && length % Length is > 0 and var rest ? Length - (int)rest : 0;

    /// <summary>The first end of a record at or behind <paramref name="keep"/>, in a file in which one begins at <paramref name="from"/>.</summary>
    internal long EndAtOrBehind(ReadAt file, long from, long keep)
    {
        if (keep <= from) return from;
        switch (Kind)
        {
            case RecordFormKind.Fixed: return from + ((keep - from + Length - 1) / Length * Length);
            case RecordFormKind.Framed:
                while (from < keep && RecordFraming.EndOfFrame(file, from) is { } end) from = end;
                return Math.Max(from, keep);
            default: return keep;
        }
    }

    /// <summary>How many records there are from <paramref name="from"/>, where one begins, to <paramref name="to"/>, where another does (<see cref="OrdinalCounter"/>).</summary>
    internal long CountBetween(ReadAt file, long from, long to)
    {
        long count = 0;
        switch (Kind)
        {
            case RecordFormKind.Fixed: return (to - from) / Length;
            case RecordFormKind.Framed:
                for (long at = from; at < to && RecordFraming.EndOfFrame(file, at) is { } end; at = end) count++;
                return count;
            default:
                byte[] piece = new byte[(int)Math.Clamp(to - from, 0, 64 * 1024)];
                for (long at = from; at < to;)
                {
                    int read = file(at, piece.AsSpan(0, (int)Math.Min(piece.Length, to - at)));
                    if (read == 0) break;
                    count += piece.AsSpan(0, read).Count((byte)'\n');
                    at += read;
                }
                return count;
        }
    }

    /// <summary>The records in <paramref name="bytes"/>, the first of which begins one: where each begins and how long it is. The last may be a part of one.</summary>
    internal IEnumerable<(int At, int Length)> Split(byte[] bytes)
    {
        for (int at = 0; at < bytes.Length;)
        {
            int end = (int)Math.Min(EndOf(bytes, at), bytes.Length);
            yield return (at, end - at);
            at = end;
        }
    }

    private long EndOf(byte[] bytes, int at) => Kind switch
    {
        RecordFormKind.Fixed => at + (long)Length,
        RecordFormKind.Framed => RecordFraming.EndOfFrame((offset, into) => Copy(bytes, offset, into), at) ?? bytes.Length,
        _ => bytes.AsSpan(at).IndexOf((byte)'\n') is >= 0 and var length ? at + length + 1 : bytes.Length,
    };

    private static int Copy(byte[] bytes, long offset, Span<byte> into)
    {
        int count = (int)Math.Clamp(bytes.Length - offset, 0, into.Length);
        if (count > 0) bytes.AsSpan((int)offset, count).CopyTo(into);
        return count;
    }
}
