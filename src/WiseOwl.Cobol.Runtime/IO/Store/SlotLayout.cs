// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Numerics;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>Where the records of a relative file lie: each in a slot of <paramref name="SlotBytes"/> bytes, and the slots in extents, runs of pages with <paramref name="SlotsPerExtent"/>
/// of them. The place of record n follows by calculation: extent (n - 1) / slots per extent, slot (n - 1) mod slots per extent. Where an extent lies in the file its entry says
/// (<see cref="ExtentEntry"/>). Both numbers are fixed when the file is made, and its meta records them.</summary>
/// <param name="SlotBytes">The bytes of a slot, its head included: a multiple of 8.</param>
/// <param name="SlotsPerExtent">The slots of an extent.</param>
internal readonly record struct SlotLayout(int SlotBytes, int SlotsPerExtent)
{
    /// <summary>The bytes of a slot before what is stored in it: the record number (8), the number of the log record that made its extent (8), the length of what is stored (4), what it holds (1), how that is
    /// stored (1), two zeros, and a CRC-32C (4) of the 24 bytes before it and of what is stored, begun from the store's own number.</summary>
    public const int HeadBytes = 28;

    /// <summary>The most bytes an extent takes. A slot is never longer: what does not fit one is kept in the store's tree of long frames.</summary>
    public const int LargestExtent = 1 << 16;

    /// <summary>The most slots an extent has: its entry, one bit a slot, stays within a leaf of the tree.</summary>
    public const int MostSlots = 8000;

    /// <summary>The bytes of a frame's length word (<see cref="RecordFraming"/>): what a frame has beside the record when it carries no table of variable components.</summary>
    private const int LengthWord = 4;

    /// <summary>The layout for records of at most <paramref name="longestRecord"/> bytes. A frame with a table of its record's variable components can be longer than that: how many components
    /// another program's description has nobody knows when the file is made, so no room is kept for them.</summary>
    public static SlotLayout For(int longestRecord)
    {
        int slot = (int)Math.Min(LargestExtent, (HeadBytes + LengthWord + (long)longestRecord + 7) & ~7L);
        return new SlotLayout(slot, Math.Min(MostSlots, LargestExtent / slot));
    }

    /// <summary>Whether a store can have this layout: a meta that says something else is not one this build wrote.</summary>
    public bool IsValid => SlotBytes is > HeadBytes and <= LargestExtent && SlotBytes % 8 == 0 && SlotsPerExtent > 0 && SlotsPerExtent <= Math.Min(MostSlots, LargestExtent / SlotBytes);

    /// <summary>The most bytes stored in a slot.</summary>
    public int Room => SlotBytes - HeadBytes;

    /// <summary>The pages of an extent.</summary>
    public uint PagesPerExtent => (uint)(((long)SlotBytes * SlotsPerExtent + PageHeader.PageSize - 1) / PageHeader.PageSize);

    /// <summary>The extent record <paramref name="number"/> (1 is the first) is in.</summary>
    public long ExtentOf(long number) => (number - 1) / SlotsPerExtent;

    /// <summary>The slot of record <paramref name="number"/> in its extent.</summary>
    public int SlotOf(long number) => (int)((number - 1) % SlotsPerExtent);

    /// <summary>The record in slot <paramref name="slot"/> of extent <paramref name="extent"/>.</summary>
    public long NumberOf(long extent, int slot) => extent * SlotsPerExtent + slot + 1;

    /// <summary>Where slot <paramref name="slot"/> of the extent that begins at page <paramref name="first"/> starts in the file.</summary>
    public long OffsetOf(uint first, int slot) => (long)first * PageHeader.PageSize + (long)slot * SlotBytes;
}

/// <summary>What a slot holds.</summary>
internal enum SlotHolds : byte
{
    /// <summary>Nothing was ever written there: binary zeros.</summary>
    Nothing = 0,

    /// <summary>A record.</summary>
    Record = 1,

    /// <summary>The record was deleted.</summary>
    Deleted = 2,
}

/// <summary>How a record is stored.</summary>
internal enum StoredHow : byte
{
    /// <summary>Its frame as it is.</summary>
    Whole = 0,

    /// <summary>Its frame is longer than the slot has room for, and is in the tree of long frames under the record's number.</summary>
    Elsewhere = 1,
}

/// <summary>The one writer and the one reader of a slot.</summary>
internal static class Slot
{
    private const int BirthOffset = 8, LengthOffset = 16, HoldsOffset = 20, HowOffset = 21, ReservedOffset = 22, ChecksumOffset = 24;

    /// <summary>Make <paramref name="slot"/>, a whole slot, hold <paramref name="stored"/> of record <paramref name="number"/>, in the extent that the log record <paramref name="birth"/> made. The bytes behind it are zeros.</summary>
    public static void Write(Span<byte> slot, uint seed, long number, ulong birth, SlotHolds holds, StoredHow how, ReadOnlySpan<byte> stored)
    {
        BinaryPrimitives.WriteInt64LittleEndian(slot, number);
        BinaryPrimitives.WriteUInt64LittleEndian(slot[BirthOffset..], birth);
        BinaryPrimitives.WriteInt32LittleEndian(slot[LengthOffset..], stored.Length);
        slot[HoldsOffset] = (byte)holds;
        slot[HowOffset] = (byte)how;
        slot[ReservedOffset..ChecksumOffset].Clear();
        stored.CopyTo(slot[SlotLayout.HeadBytes..]);
        slot[(SlotLayout.HeadBytes + stored.Length)..].Clear();
        BinaryPrimitives.WriteUInt32LittleEndian(slot[ChecksumOffset..], Checksum(slot, stored.Length, seed));
    }

    /// <summary>What <paramref name="slot"/> holds of record <paramref name="number"/>; false when it holds no whole record of that number that was written into the extent of
    /// <paramref name="birth"/>: the slot is damaged, another write went there, or it is what an extent that was given up left in these pages.</summary>
    public static bool TryRead(ReadOnlySpan<byte> slot, uint seed, long number, ulong birth, out StoredHow how, out ReadOnlySpan<byte> stored)
    {
        how = (StoredHow)slot[HowOffset];
        stored = default;
        int length = BinaryPrimitives.ReadInt32LittleEndian(slot[LengthOffset..]);
        if (slot[HoldsOffset] != (byte)SlotHolds.Record || BinaryPrimitives.ReadInt64LittleEndian(slot) != number
            || BinaryPrimitives.ReadUInt64LittleEndian(slot[BirthOffset..]) != birth || length < 0 || length > slot.Length - SlotLayout.HeadBytes
            || how > StoredHow.Elsewhere || BinaryPrimitives.ReadUInt32LittleEndian(slot[ChecksumOffset..]) != Checksum(slot, length, seed)) return false;
        stored = slot.Slice(SlotLayout.HeadBytes, length);
        return true;
    }

    private static uint Checksum(ReadOnlySpan<byte> slot, int length, uint seed) =>
        PageHeader.Crc32C(slot.Slice(SlotLayout.HeadBytes, length), PageHeader.Crc32C(slot[..ChecksumOffset], seed));
}

/// <summary>The value of an extent in the tree of the extents: the extent's first page (4), the number of the log record that made it (8), which each of its slots repeats, then one bit a slot, the first slot's the lowest bit of the
/// first byte. A slot holds a record when its bit
/// is set, and is not looked at when it is not. An entry has at least one bit: an extent that lost its last record has none.</summary>
/// <param name="value">The value.</param>
internal readonly ref struct ExtentEntry(ReadOnlySpan<byte> value)
{
    /// <summary>Where the bits begin.</summary>
    public const int BitsOffset = BirthOffset + sizeof(ulong);

    private const int BirthOffset = sizeof(uint);

    private readonly ReadOnlySpan<byte> _bits = value[BitsOffset..];

    /// <summary>The extent's first page.</summary>
    public uint First { get; } = BinaryPrimitives.ReadUInt32LittleEndian(value);

    /// <summary>The number of the log record that made the extent; 0 for one the conversion of an older file made.</summary>
    public ulong Birth { get; } = BinaryPrimitives.ReadUInt64LittleEndian(value[BirthOffset..]);

    /// <summary>Say in <paramref name="value"/> that the log record <paramref name="birth"/> made the extent.</summary>
    public static void SetBirth(Span<byte> value, ulong birth) => BinaryPrimitives.WriteUInt64LittleEndian(value[BirthOffset..], birth);

    /// <summary>The bytes of an entry of <paramref name="layout"/>.</summary>
    public static int BytesFor(SlotLayout layout) => BitsOffset + (layout.SlotsPerExtent + 7) / 8;

    /// <summary>The entry of the extent at page <paramref name="first"/> with one record, in <paramref name="slot"/>.</summary>
    public static byte[] New(SlotLayout layout, uint first, int slot)
    {
        var value = new byte[BytesFor(layout)];
        BinaryPrimitives.WriteUInt32LittleEndian(value, first);
        Set(value, slot, true);
        return value;
    }

    /// <summary>Set or clear the bit of <paramref name="slot"/> in <paramref name="value"/>.</summary>
    public static void Set(Span<byte> value, int slot, bool holds)
    {
        ref byte at = ref value[BitsOffset + (slot >> 3)];
        int bit = 1 << (slot & 7);
        at = (byte)(holds ? at | bit : at & ~bit);
    }

    /// <summary>Whether <paramref name="slot"/> holds a record.</summary>
    public bool Holds(int slot) => (_bits[slot >> 3] >> (slot & 7) & 1) != 0;

    /// <summary>The first slot from <paramref name="slot"/> on that holds a record, or -1.</summary>
    public int Next(int slot)
    {
        int at = slot >> 3;
        if (at >= _bits.Length) return -1;
        int first = _bits[at] & (0xFF << (slot & 7));
        if (first != 0) return (at << 3) + BitOperations.TrailingZeroCount(first);
        int further = _bits[(at + 1)..].IndexOfAnyExcept((byte)0);
        return further < 0 ? -1 : ((at + 1 + further) << 3) + BitOperations.TrailingZeroCount(_bits[at + 1 + further]);
    }

    /// <summary>The last slot up to <paramref name="slot"/> that holds a record, or -1.</summary>
    public int Previous(int slot)
    {
        if (slot < 0) return -1;
        int at = Math.Min(slot >> 3, _bits.Length - 1);
        int last = at == slot >> 3 ? _bits[at] & (0xFF >> (7 - (slot & 7))) : _bits[at];
        if (last == 0)
        {
            at = _bits[..at].LastIndexOfAnyExcept((byte)0);
            if (at < 0) return -1;
            last = _bits[at];
        }
        return (at << 3) + BitOperations.Log2((uint)last);
    }

    /// <summary>Whether <paramref name="slot"/> holds the one record of the extent.</summary>
    public bool HoldsOnly(int slot) => Next(0) == slot && Next(slot + 1) < 0;
}
