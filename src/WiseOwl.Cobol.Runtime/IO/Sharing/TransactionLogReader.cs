// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Store;
using Unit = WiseOwl.Cobol.Runtime.IO.Sharing.TransactionLogFormat.Unit;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The log of a transaction whose owner is dead, read back by whoever took it over (<see cref="Host.IHostMedium.TakeTransactionLog"/>).
/// <see cref="LoggedChanges.Header"/> is null for a log that has no whole header, and <see cref="LoggedChanges.Asked"/> is null unless the request to commit is whole and every byte
/// before it is as its owner wrote it: such a transaction was never committed. A log that this version of the runtime cannot read
/// (<see cref="LoggedChanges.IsUnknown"/>) says nothing about its transaction.
/// </summary>
internal sealed class TransactionLogReader : ITransactionLogBytes
{
    private readonly FileStream _file;

    private TransactionLogReader(FileStream file) => _file = file;

    /// <summary>What <paramref name="log"/> says. The stream stays the caller's and is read from as long as the answer is used. Throws <see cref="IOException"/> when the host does not give
    /// the bytes, which says nothing about the transaction.</summary>
    internal static LoggedChanges Read(FileStream log)
    {
        var reader = new TransactionLogReader(log);
        var changes = new LoggedChanges(reader);
        reader.Scan(changes);
        return changes;
    }

    /// <inheritdoc/>
    public void Read(long position, Span<byte> into)
    {
        _file.Position = position;
        _file.ReadExactly(into);
    }

    private void Scan(LoggedChanges changes)
    {
        using var hash = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);
        long length = _file.Length, at = 0;
        byte[] buffer = new byte[64 * 1024];
        int start = 0, end = 0;   // the bytes of the log that are in the buffer and not yet taken
        for (long units = 0; ; units++)
        {
            if (!Have(TransactionLogFormat.UnitHeadBytes)) return;
            int payload = BinaryPrimitives.ReadInt32LittleEndian(buffer.AsSpan(start + 1));
            if (payload < 0 || payload > length - at - TransactionLogFormat.UnitOverhead) return;
            int whole = TransactionLogFormat.UnitOverhead + payload;
            if (!Have(whole)) return;
            var unit = buffer.AsSpan(start, whole);
            int covered = whole - TransactionLogFormat.ChecksumBytes;
            if (BinaryPrimitives.ReadUInt32LittleEndian(unit[covered..]) != PageHeader.Crc32C(unit[..covered])) return;
            var kind = (Unit)unit[0];
            var bytes = unit.Slice(TransactionLogFormat.UnitHeadBytes, payload);
            if (kind is Unit.Asked)
            {
                NoteAsked(changes, bytes, units, hash);
                return;
            }
            if (!Note(changes, kind, bytes, at + TransactionLogFormat.UnitHeadBytes, isFirst: units == 0))
            {
                changes.NoteUnknown();
                return;
            }
            hash.AppendData(unit);
            start += whole;
            at += whole;
        }

        bool Have(int wanted)
        {
            if (end - start >= wanted) return true;
            if (wanted > length - at) return false;
            if (wanted > buffer.Length)
            {
                byte[] larger = new byte[Math.Max(wanted, 2L * buffer.Length > Array.MaxLength ? wanted : 2 * buffer.Length)];
                Buffer.BlockCopy(buffer, start, larger, 0, end - start);
                buffer = larger;
            }
            else Buffer.BlockCopy(buffer, start, buffer, 0, end - start);
            (start, end) = (0, end - start);
            _file.Position = at + end;
            end += _file.ReadAtLeast(buffer.AsSpan(end), wanted - end, throwOnEndOfStream: false);
            return end >= wanted;
        }
    }

    private static void NoteAsked(LoggedChanges changes, ReadOnlySpan<byte> payload, long units, IncrementalHash hash)
    {
        if (changes.Header is null || payload.Length < 8 + SHA256.HashSizeInBytes || BinaryPrimitives.ReadInt64LittleEndian(payload) != units
            || !hash.GetCurrentHash().AsSpan().SequenceEqual(payload.Slice(8, SHA256.HashSizeInBytes))) return;
        var path = payload[(8 + SHA256.HashSizeInBytes)..];
        changes.NoteAsked(new(path.IsEmpty ? null : Encoding.UTF8.GetString(path)));
    }

    /// <summary>Take one whole unit into <paramref name="changes"/>; false for one that this version does not know, or whose payload says nothing it could mean.</summary>
    private static bool Note(LoggedChanges changes, Unit kind, ReadOnlySpan<byte> payload, long at, bool isFirst)
    {
        if (isFirst != (kind is Unit.Header)) return false;
        switch (kind)
        {
            case Unit.Header:
                if (DecodeHeader(payload) is not { } header) return false;
                changes.NoteHeader(header);
                return true;
            case Unit.Created when payload.Length == TransactionLogFormat.IdentityBytes:
                changes.NoteCreated(TransactionLogFormat.ReadIdentity(payload));
                return true;
            case Unit.Removed when payload.Length == TransactionLogFormat.IdentityBytes:
                changes.NoteRemoved(TransactionLogFormat.ReadIdentity(payload));
                return true;
            case Unit.Replaced when payload.Length == 1 + ContentSignature.Bytes:
                changes.NoteReplaced(new((LoggedOrganization)payload[0], ContentSignature.ReadFrom(payload[1..])));
                return true;
            case Unit.LineEnd when LineEndRule.FromPayload(payload) is { } rule:
                changes.NoteLineEnd(rule);
                return true;
            case Unit.Append:
                changes.NoteAppend(at, payload.Length);
                return true;
            case Unit.AppendAgain when payload.Length >= 8 && BinaryPrimitives.ReadInt64LittleEndian(payload) is >= 0 and var number && number < changes.AppendedCount
                && changes.AppendedExtent((int)number).Length == payload.Length - 8:
                changes.NoteAppendAgain((int)number, at + 8);
                return true;
            case Unit.Rewrite when payload.Length >= 12 && BinaryPrimitives.ReadInt32LittleEndian(payload[8..]) is > 0 and var length && payload.Length - 12 == 2L * length:
                changes.NoteRewrite(new(BinaryPrimitives.ReadInt64LittleEndian(payload), at + 12, length));
                return true;
            default:
                return false;
        }
    }

    private static TransactionLogHeader? DecodeHeader(ReadOnlySpan<byte> payload)
    {
        var magic = TransactionLogFormat.Magic;
        int fixedPart = magic.Length + sizeof(ushort) + TransactionId.Bytes + 1 + TransactionLogFormat.IdentityBytes;
        if (payload.Length < fixedPart || !payload.StartsWith(magic) || BinaryPrimitives.ReadUInt16LittleEndian(payload[magic.Length..]) != TransactionLogFormat.Version) return null;
        var rest = payload[(magic.Length + sizeof(ushort))..];
        return new(TransactionId.ReadFrom(rest), (LoggedOrganization)rest[TransactionId.Bytes], TransactionLogFormat.ReadIdentity(rest[(TransactionId.Bytes + 1)..]),
            Encoding.UTF8.GetString(payload[fixedPart..]));
    }
}
