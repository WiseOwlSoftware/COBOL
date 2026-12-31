// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What a record of a store's statement log says (<see cref="LogRecord"/>).</summary>
internal enum LogKind : byte
{
    /// <summary>One statement: the store's two mints as it leaves them, then its edits of the trees (<see cref="StatementEdits"/>).</summary>
    Statement = (byte)'S',

    /// <summary>The log goes on in the segment the payload names: first page (4), pages (4).</summary>
    Segment = (byte)'N',

    /// <summary>A checkpoint was made: its generation (8), its meta slot (1).</summary>
    Checkpoint = (byte)'E',

    /// <summary>The head facts changed: all of them as they are now (<see cref="Store.HeadFacts"/>).</summary>
    HeadFacts = (byte)'H',

    /// <summary>A sync of the log begins, and is waited for. While no <see cref="Synced"/> is behind it nobody knows what of the pages and records before it is on the medium: the host may have refused
    /// the sync, and says afterwards that it has written what it lost. The process that asked can be dead before it tells anybody, so it is said before.</summary>
    Syncing = (byte)'C',

    /// <summary>The sync the last <see cref="Syncing"/> began was answered well: the log up to that record is on the medium.</summary>
    Synced = (byte)'F',

    /// <summary>The sync of a checkpoint begins. The meta that starts behind this record says that it was answered well, and nothing else does: until then the sync can be on its way, be refused late,
    /// and take with it what was written meanwhile, also what another sync was answered well for.</summary>
    CheckpointSyncing = (byte)'B',
}

/// <summary>The layout of a record of the statement log, in one place: length (4), kind (1), flags (1), reserved (2), sequence (8), 8 random bytes when
/// <see cref="RandomFlag"/> is set, the payload, and a CRC-32C (4). The length counts all of that; the next record starts at the next multiple of 8.
/// <para><b>What makes bytes a record.</b> The bytes behind the last record are whatever an earlier use of the segment left there, or what a power failure let
/// through of records a later life of the store wrote over. A record therefore proves that it follows the one before it: its sequence is the next one, and its
/// checksum starts from the checksum of the record before (the first record of a store starts from <see cref="FirstChain"/>). The first record a run unit writes
/// after its OPEN carries random bytes, so the records of a lost life do not fit behind it even when the program writes the same statements again.</para></summary>
internal static class LogRecord
{
    /// <summary>The bytes before the random bytes or the payload.</summary>
    public const int HeaderBytes = 16;

    /// <summary>The random bytes of a run unit's first record.</summary>
    public const int RandomBytes = 8;

    /// <summary>The checksum at the end.</summary>
    public const int ChecksumBytes = 4;

    /// <summary>The flag of a record with random bytes.</summary>
    public const byte RandomFlag = 0x01;

    private const int KindOffset = 4;
    private const int FlagsOffset = 5;
    private const int ReservedOffset = 6;
    private const int SequenceOffset = 8;

    /// <summary>The checksum the first record of the store <paramref name="storeId"/> starts from.</summary>
    public static uint FirstChain(Guid storeId)
    {
        Span<byte> id = stackalloc byte[16];
        storeId.TryWriteBytes(id);
        return PageHeader.Crc32C(id);
    }

    /// <summary>The length field of a record with <paramref name="payload"/> bytes of payload.</summary>
    public static int Length(int payload, bool random) => HeaderBytes + (random ? RandomBytes : 0) + payload + ChecksumBytes;

    /// <summary>The bytes a record of <paramref name="length"/> takes in its segment.</summary>
    public static int Room(int length) => (length + 7) & ~7;

    /// <summary>Complete <paramref name="record"/>, whose payload is in place: the header, the random bytes when there are any, and the checksum, which is
    /// also the chain value the next record starts from.</summary>
    public static uint Seal(Span<byte> record, LogKind kind, ulong sequence, uint chain, ReadOnlySpan<byte> random)
    {
        BinaryPrimitives.WriteInt32LittleEndian(record, record.Length);
        record[KindOffset] = (byte)kind;
        record[FlagsOffset] = random.IsEmpty ? (byte)0 : RandomFlag;
        record.Slice(ReservedOffset, 2).Clear();
        BinaryPrimitives.WriteUInt64LittleEndian(record[SequenceOffset..], sequence);
        random.CopyTo(record[HeaderBytes..]);
        uint checksum = PageHeader.Crc32C(record[..^ChecksumBytes], chain);
        BinaryPrimitives.WriteUInt32LittleEndian(record[^ChecksumBytes..], checksum);
        return checksum;
    }

    /// <summary>The length the bytes at a record's place claim, or 0 when no record that ends within <paramref name="room"/> bytes can begin with them.</summary>
    public static int ClaimedLength(ReadOnlySpan<byte> at, int room)
    {
        if (at.Length < HeaderBytes) return 0;
        int length = BinaryPrimitives.ReadInt32LittleEndian(at);
        return length >= HeaderBytes + ChecksumBytes && length <= room ? length : 0;
    }

    /// <summary>Whether <paramref name="record"/> (of its <see cref="ClaimedLength"/>) is the record of <paramref name="sequence"/> that follows the one whose
    /// checksum is <paramref name="chain"/>.</summary>
    public static bool TryRead(ReadOnlySpan<byte> record, ulong sequence, uint chain, out LogKind kind, out ReadOnlySpan<byte> payload, out uint checksum)
    {
        kind = (LogKind)record[KindOffset];
        payload = default;
        checksum = BinaryPrimitives.ReadUInt32LittleEndian(record[^ChecksumBytes..]);
        if (BinaryPrimitives.ReadUInt64LittleEndian(record[SequenceOffset..]) != sequence || PageHeader.Crc32C(record[..^ChecksumBytes], chain) != checksum) return false;
        int start = HeaderBytes + (record[FlagsOffset] == RandomFlag ? RandomBytes : 0);
        if (start > record.Length - ChecksumBytes) return false;
        payload = record[start..^ChecksumBytes];
        return true;
    }
}
