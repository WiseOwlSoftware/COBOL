// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// WIRE FORMAT of a transaction log (<see cref="TransactionLogFormat"/>), from which a COMMIT is read after a death: one unit after another, each <c>kind (1) | length of the payload (4) | payload | check (4)</c>, little-endian. The check is the CRC-32C of kind, length and payload, begun with the check of the
/// unit before it (0 for the first one). A unit therefore counts only when every unit before it is whole: the first one that is short or whose check fails ends the file, whatever
/// follows it.
/// </summary>
internal static class ChainedUnits
{
    /// <summary>The bytes before and after a payload.</summary>
    internal const int HeadBytes = 5, CheckBytes = 4, Overhead = HeadBytes + CheckBytes;

    /// <summary>Compose the unit whose payload is the three parts into <paramref name="unit"/>, which has <see cref="Overhead"/> bytes more than they. <paramref name="check"/> is the check of
    /// the unit before it, and then of this one.</summary>
    internal static void Encode(Span<byte> unit, byte kind, ref uint check, ReadOnlySpan<byte> first, ReadOnlySpan<byte> second = default, ReadOnlySpan<byte> third = default)
    {
        unit[0] = kind;
        BinaryPrimitives.WriteInt32LittleEndian(unit[1..], first.Length + second.Length + third.Length);
        var payload = unit[HeadBytes..^CheckBytes];
        first.CopyTo(payload);
        second.CopyTo(payload[first.Length..]);
        third.CopyTo(payload[(first.Length + second.Length)..]);
        check = PageHeader.Crc32C(unit[..^CheckBytes], check);
        BinaryPrimitives.WriteUInt32LittleEndian(unit[^CheckBytes..], check);
    }

    /// <summary>Whether <paramref name="unit"/> is one of <paramref name="kind"/> with a payload of <paramref name="payload"/> bytes, behind a unit with the check <paramref name="before"/>.</summary>
    internal static bool IsUnit(ReadOnlySpan<byte> unit, byte kind, int payload, uint before) =>
        unit.Length == Overhead + payload && unit[0] == kind && BinaryPrimitives.ReadInt32LittleEndian(unit[1..]) == payload
        && BinaryPrimitives.ReadUInt32LittleEndian(unit[^CheckBytes..]) == PageHeader.Crc32C(unit[..^CheckBytes], before);

    /// <summary>One unit found in a file: its kind, where its payload is, how long it is, and its check.</summary>
    internal readonly record struct Found(byte Kind, long PayloadAt, int Length, uint Check)
    {
        /// <summary>Where the next unit begins.</summary>
        internal long End => PayloadAt + Length + CheckBytes;
    }

    /// <summary>Read the units of <paramref name="file"/> from <paramref name="at"/> on, whose predecessor had <paramref name="check"/>, and hand each whole one to <paramref name="found"/> with its
    /// payload, which is valid for that call. Returns where the whole units end and the last one's check. Throws what the host refuses.</summary>
    internal static (long End, uint Check) Read(FileStream file, long at, uint check, Action<Found, ReadOnlySpan<byte>> found)
    {
        long length = file.Length;
        byte[] buffer = new byte[64 * 1024];
        int held = 0, taken = 0;   // the bytes of the file from `at` on are buffer[taken..held]
        while (true)
        {
            if (!Hold(Overhead)) return (at, check);
            uint payload = BinaryPrimitives.ReadUInt32LittleEndian(buffer.AsSpan(taken + 1));
            if (payload > length - at - Overhead || payload > Array.MaxLength - Overhead || !Hold(Overhead + (int)payload)) return (at, check);
            var unit = buffer.AsSpan(taken, Overhead + (int)payload);
            uint own = PageHeader.Crc32C(unit[..^CheckBytes], check);
            if (BinaryPrimitives.ReadUInt32LittleEndian(unit[^CheckBytes..]) != own) return (at, check);
            check = own;
            found(new(unit[0], at + HeadBytes, (int)payload, own), unit[HeadBytes..^CheckBytes]);
            taken += unit.Length;
            at += unit.Length;
        }

        bool Hold(int bytes)
        {
            if (held - taken >= bytes) return true;
            if (length - at < bytes) return false;
            var rest = buffer.AsSpan(taken, held - taken);
            var into = bytes > buffer.Length ? new byte[bytes] : buffer;
            rest.CopyTo(into);
            (buffer, held, taken) = (into, rest.Length, 0);
            file.Position = at + held;
            held += file.ReadAtLeast(buffer.AsSpan(held), bytes - held, throwOnEndOfStream: false);
            return held >= bytes;
        }
    }
}
