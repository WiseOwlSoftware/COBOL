// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using Unit = WiseOwl.Cobol.Runtime.IO.Sharing.TransactionLogFormat.Unit;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>The bytes of a log, wherever they are: in the file, or still in its owner's buffer.</summary>
internal interface ITransactionLogBytes
{
    /// <summary>Fill <paramref name="into"/> from byte <paramref name="position"/> of the log on.</summary>
    void Read(long position, Span<byte> into);
}

/// <summary>What begins a transaction in a log (<see cref="TransactionLogFormat.Unit.Header"/>).</summary>
internal sealed record TransactionLogHeader(TransactionId Id, LoggedOrganization Organization, PhysicalFileIdentity? Identity, string Path);

/// <summary>The file a transaction created (<see cref="TransactionLogFormat.Unit.Created"/>), or removes (<see cref="TransactionLogFormat.Unit.Removed"/>). The identity is null where the
/// host does not tell it.</summary>
internal sealed record LoggedFile(PhysicalFileIdentity? Identity);

/// <summary>What the file held when a transaction replaced its content, and where the new content is (<see cref="TransactionLogFormat.Unit.Replaced"/>).</summary>
/// <param name="Organization">The organization of the new content.</param>
/// <param name="Before">What the file held.</param>
/// <param name="NewContentName">The name, in the log's directory, of the paged store that a relative or indexed file will consist of; null for a plain file.</param>
internal sealed record LoggedReplacement(LoggedOrganization Organization, ContentSignature Before, string? NewContentName);

/// <summary>The transaction asked to commit (<see cref="TransactionLogFormat.Unit.Asked"/>): <paramref name="DecisionPath"/> is null when its log decides alone.</summary>
internal sealed record LoggedRequest(string? DecisionPath);

/// <summary>A place in the file that a transaction rewrote: <paramref name="Length"/> bytes at <paramref name="Offset"/>. The bytes the file holds there are in the log at
/// <paramref name="At"/>, and the ones that replace them behind those. <paramref name="Ordinal"/> is the number of the record in the file, from 1, by which it is locked
/// (<see cref="HostRegionLocks.RecordLockByte"/>).</summary>
internal readonly record struct LoggedRewrite(long Offset, long Ordinal, long At, int Length)
{
    internal long End => Offset + Length;
    internal long BeforeAt => At;
    internal long AfterAt => At + Length;
}

/// <summary>Where the appended records go, or went (<see cref="TransactionLogFormat.Unit.Space"/>): the <paramref name="Length"/> bytes at <paramref name="Offset"/> are
/// <paramref name="Lead"/> and then the records.</summary>
/// <param name="Offset">The length the file had.</param>
/// <param name="Length">The bytes of the lead and of all records.</param>
/// <param name="Random">What marks the space as this transaction's (<see cref="LoggedSpace.RandomBytes"/>).</param>
/// <param name="Lead">What ends the line the file ended in; empty when it ended in none.</param>
/// <param name="IsDurable">A <see cref="TransactionLogFormat.Unit.SpaceDurable"/> follows it, and nothing
/// says since that it was given back.</param>
/// <param name="IsGivenBack">A <see cref="TransactionLogFormat.Unit.SpaceGivenBack"/> follows it, and nothing says since that it is durable (the cut can be refused, and then the space stays).</param>
internal sealed record LoggedSpace(long Offset, long Length, byte[] Random, byte[] Lead, bool IsDurable = false, bool IsGivenBack = false)
{
    /// <summary>A WIRE VALUE: how many random bytes a space has.</summary>
    internal const int RandomBytes = 16;

    internal long End => Offset + Length;
}

/// <summary>Records of others that stood at <paramref name="Offset"/> of the replaced content: <paramref name="Length"/> bytes, in the log at <paramref name="At"/>
/// (<see cref="TransactionLogFormat.Unit.Others"/>).</summary>
internal readonly record struct LoggedOthers(long Offset, long At, int Length);

/// <summary>
/// What a transaction has done to one file, as its section of the log says: the one meaning of the units (<see cref="TransactionLogFormat.Unit"/>), for the run unit that writes them and
/// for whoever finishes a COMMIT that stopped, since both get it from <see cref="Take"/>. It keeps the places of the bytes and not the bytes: 16 bytes for an appended record, 24 for a
/// rewritten one, so no transaction is too large.
/// </summary>
internal sealed class LoggedChanges(ITransactionLogBytes log)
{
    /// <summary>The largest piece in which the appended records are handed on (<see cref="CopyAppended"/>).</summary>
    internal const int LargestPiece = 16 * 1024 * 1024;

    private readonly record struct AppendedRecord(long At, long End);

    private readonly List<AppendedRecord> _appended = [];
    private readonly RewriteTable _rewrites = new();

    internal TransactionLogHeader? Header { get; private set; }

    /// <summary>The file was not there, and an OPEN of the transaction created it empty; null when it was there.</summary>
    internal LoggedFile? Created { get; private set; }

    /// <summary>The content is replaced: all of it is the transaction's own. Null while the file's own content stands.</summary>
    internal LoggedReplacement? Replaced { get; private set; }

    /// <summary>The file is removed; null while it is not.</summary>
    internal LoggedFile? Removed { get; private set; }

    /// <summary>What ends the file's last line before the first appended record; null for a file without lines.</summary>
    internal LineEndRule? LineEnd { get; private set; }

    /// <summary>The space for the appended records; null while no COMMIT has measured one.</summary>
    internal LoggedSpace? Space { get; private set; }

    private readonly List<LoggedOthers> _others = [];

    /// <summary>Records of others that follow the appended ones, in the order found.</summary>
    internal IReadOnlyList<LoggedOthers> Others => _others;

    /// <summary>The transaction is over here, committed or rolled back.</summary>
    internal bool IsFinished { get; private set; }

    /// <summary>How many units the section has.</summary>
    internal long Units { get; private set; }

    /// <summary>The transaction asked to commit; null while it has not.</summary>
    internal LoggedRequest? Asked { get; private set; }

    /// <summary>The log has a whole unit that this version of the runtime does not know: another version wrote it. Nobody may take it for a transaction that was never committed.</summary>
    internal bool IsUnknown { get; private set; }

    /// <summary>How many records go behind the last one of the file.</summary>
    internal int AppendedCount => _appended.Count;

    /// <summary>How many bytes they are, without what <see cref="LineEnd"/> may put before the first.</summary>
    internal long AppendedLength => _appended.Count == 0 ? 0 : _appended[^1].End;

    /// <summary>Whether a place in the file is rewritten.</summary>
    internal bool HasRewrites => _rewrites.Count > 0;

    /// <summary>The rewritten places, by offset. No two overlap.</summary>
    internal IEnumerable<LoggedRewrite> Rewrites => _rewrites.InOrder();

    /// <summary>Whether the COMMIT has nothing to write: no file created, replaced, removed, no record.</summary>
    internal bool IsEmpty => Created is null && Replaced is null && Removed is null && _appended.Count == 0 && _rewrites.Count == 0;

    /// <summary>Where appended record <paramref name="number"/> (from 0) begins among the appended bytes, and its length.</summary>
    internal (long Offset, int Length) AppendedExtent(int number)
    {
        long from = number == 0 ? 0 : _appended[number - 1].End;
        return (from, (int)(_appended[number].End - from));
    }

    /// <summary>The number of the appended record that holds byte <paramref name="offset"/> of the appended bytes.</summary>
    internal int AppendedRecordAt(long offset)
    {
        int low = 0, high = _appended.Count - 1;
        while (low < high)
        {
            int middle = low + ((high - low) >>> 1);
            if (_appended[middle].End > offset) high = middle;
            else low = middle + 1;
        }
        return low;
    }

    /// <summary>The bytes of appended record <paramref name="number"/>.</summary>
    internal byte[] AppendedBytes(int number)
    {
        byte[] bytes = new byte[AppendedExtent(number).Length];
        log.Read(_appended[number].At, bytes);
        return bytes;
    }

    /// <summary>Fill <paramref name="into"/> with the appended bytes from <paramref name="offset"/> on; returns how many there were, 0 at their end.</summary>
    internal int ReadAppended(long offset, Span<byte> into)
    {
        int read = 0;
        for (int number = offset < AppendedLength ? AppendedRecordAt(offset) : AppendedCount; number < AppendedCount && read < into.Length; number++)
        {
            var (start, length) = AppendedExtent(number);
            int skipped = (int)(offset + read - start), wanted = Math.Min(length - skipped, into.Length - read);
            log.Read(_appended[number].At + skipped, into.Slice(read, wanted));
            read += wanted;
        }
        return read;
    }

    /// <summary>Hand the appended bytes from record <paramref name="from"/> on to <paramref name="write"/>, whole records in pieces of at most <see cref="LargestPiece"/> bytes (a record
    /// larger than that is a piece of its own).</summary>
    internal void CopyAppended(int from, SpanAction write)
    {
        for (int first = from; first < AppendedCount;)
        {
            var (start, length) = AppendedExtent(first);
            int next = first + 1;
            while (next < AppendedCount && _appended[next].End - start <= LargestPiece) next++;
            byte[] piece = new byte[(int)(_appended[next - 1].End - start)];
            ReadAppended(start, piece);
            write(piece);
            first = next;
        }
    }

    internal delegate void SpanAction(ReadOnlySpan<byte> piece);

    /// <summary>Fill <paramref name="into"/> from byte <paramref name="from"/> of <paramref name="others"/> on.</summary>
    internal void ReadOthers(LoggedOthers others, int from, Span<byte> into) => log.Read(others.At + from, into);

    /// <summary>The bytes the file held at <paramref name="rewrite"/>.</summary>
    internal byte[] BytesBefore(LoggedRewrite rewrite) => Bytes(rewrite.BeforeAt, rewrite.Length);

    /// <summary>The bytes that replace them.</summary>
    internal byte[] BytesAfter(LoggedRewrite rewrite) => Bytes(rewrite.AfterAt, rewrite.Length);

    private byte[] Bytes(long at, int length)
    {
        byte[] bytes = new byte[length];
        log.Read(at, bytes);
        return bytes;
    }

    /// <summary>Put what the transaction rewrote over <paramref name="bytes"/>, which the file holds at <paramref name="offset"/>.</summary>
    internal void Overlay(long offset, Span<byte> bytes)
    {
        foreach (var rewrite in _rewrites.Overlapping(offset, offset + bytes.Length))
        {
            long from = Math.Max(rewrite.Offset, offset), to = Math.Min(rewrite.End, offset + bytes.Length);
            log.Read(rewrite.AfterAt + (from - rewrite.Offset), bytes[(int)(from - offset)..(int)(to - offset)]);
        }
    }

    /// <summary>The rewritten places that have a byte in [<paramref name="from"/>, <paramref name="to"/>), by offset.</summary>
    internal List<LoggedRewrite> RewritesIn(long from, long to) => _rewrites.Overlapping(from, to);

    // ── What each unit does ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Take the next unit of the section, whose <paramref name="payload"/> is in the log at <paramref name="at"/>. One that this version does not know, or whose payload says nothing
    /// it could mean, makes the section <see cref="IsUnknown"/>, and nothing behind it is taken.</summary>
    internal void Take(Unit kind, ReadOnlySpan<byte> payload, long at)
    {
        if (IsUnknown) return;
        IsUnknown = !IsTaken(kind, payload, at);
        Units++;
    }

    private bool IsTaken(Unit kind, ReadOnlySpan<byte> payload, long at)
    {
        if (Header is null != (kind is Unit.Header)) return false;
        switch (kind)
        {
            case Unit.Header:
                return (Header = DecodeHeader(payload)) is not null;
            case Unit.Created when payload.Length == TransactionLogFormat.IdentityBytes:
                Created = new(TransactionLogFormat.ReadIdentity(payload));
                return true;
            case Unit.Removed when payload.Length == TransactionLogFormat.IdentityBytes:
                VoidTheContent();
                (Replaced, Removed) = (null, new(TransactionLogFormat.ReadIdentity(payload)));
                return true;
            case Unit.Replaced when payload.Length >= 1 + ContentSignature.Bytes && payload[0] <= (byte)LoggedOrganization.Keyed:
                var name = payload[(1 + ContentSignature.Bytes)..];
                VoidTheContent();
                (Replaced, Removed) = (new((LoggedOrganization)payload[0], ContentSignature.ReadFrom(payload[1..]), name.IsEmpty ? null : Encoding.UTF8.GetString(name)), null);
                return true;
            case Unit.LineEnd when LineEndRule.FromPayload(payload) is { } rule:
                LineEnd = rule;
                return true;
            case Unit.Append:
                _appended.Add(new(at, AppendedLength + payload.Length));
                return true;
            case Unit.AppendAgain when payload.Length >= 8 && BinaryPrimitives.ReadInt64LittleEndian(payload) is >= 0 and var number && number < AppendedCount
                && AppendedExtent((int)number).Length == payload.Length - 8:
                _appended[(int)number] = _appended[(int)number] with { At = at + 8 };
                return true;
            case Unit.Rewrite when payload.Length >= RewriteHeadBytes && BinaryPrimitives.ReadInt32LittleEndian(payload[16..]) is > 0 and var length
                && payload.Length - RewriteHeadBytes == 2L * length && BinaryPrimitives.ReadInt64LittleEndian(payload) is >= 0 and var offset:
                _rewrites.Put(new(offset, BinaryPrimitives.ReadInt64LittleEndian(payload[8..]), at + RewriteHeadBytes, length));
                return true;
            case Unit.Asked when payload.Length >= 8 && BinaryPrimitives.ReadInt64LittleEndian(payload) == Units:
                Asked = new(payload.Length == 8 ? null : Encoding.UTF8.GetString(payload[8..]));
                return true;
            case Unit.Space when payload.Length >= SpaceHeadBytes:
                Space = new(BinaryPrimitives.ReadInt64LittleEndian(payload), BinaryPrimitives.ReadInt64LittleEndian(payload[8..]),
                    payload.Slice(16, LoggedSpace.RandomBytes).ToArray(), payload[SpaceHeadBytes..].ToArray());
                return true;
            case Unit.SpaceDurable when payload.IsEmpty && Space is not null:
                Space = Space with { IsDurable = true, IsGivenBack = false };
                return true;
            case Unit.SpaceGivenBack when payload.IsEmpty && Space is not null:
                Space = Space with { IsDurable = false, IsGivenBack = true };
                return true;
            case Unit.Others when payload.Length >= 8:
                _others.Add(new(BinaryPrimitives.ReadInt64LittleEndian(payload), at + 8, payload.Length - 8));
                return true;
            case Unit.Finished when payload.IsEmpty:
                IsFinished = true;
                return true;
            default:
                return false;
        }
    }

    /// <summary>WIRE VALUES: the bytes before the records of a <see cref="Unit.Rewrite"/>, and before the lead of a <see cref="Unit.Space"/>.</summary>
    internal const int RewriteHeadBytes = 8 + 8 + 4, SpaceHeadBytes = 8 + 8 + LoggedSpace.RandomBytes;

    /// <summary>The last unit was the request to commit, and it is taken back (<see cref="TransactionLog.Withdraw"/>).</summary>
    internal void WithdrawTheRequest()
    {
        Asked = null;
        Units--;
    }

    private void VoidTheContent()
    {
        _appended.Clear();
        _rewrites.Clear();
        LineEnd = null;
    }

    private static readonly int HeaderHeadBytes = TransactionLogFormat.Magic.Length + sizeof(ushort) + TransactionId.Bytes + 1 + TransactionLogFormat.IdentityBytes;

    /// <summary>The payload of <paramref name="header"/>.</summary>
    internal static byte[] Encode(TransactionLogHeader header)
    {
        byte[] payload = new byte[HeaderHeadBytes + Encoding.UTF8.GetByteCount(header.Path)];
        var rest = payload.AsSpan();
        TransactionLogFormat.Magic.CopyTo(rest);
        rest = rest[TransactionLogFormat.Magic.Length..];
        BinaryPrimitives.WriteUInt16LittleEndian(rest, TransactionLogFormat.Version);
        rest = rest[sizeof(ushort)..];
        header.Id.WriteTo(rest);
        rest[TransactionId.Bytes] = (byte)header.Organization;
        TransactionLogFormat.WriteIdentity(rest[(TransactionId.Bytes + 1)..], header.Identity);
        Encoding.UTF8.GetBytes(header.Path, payload.AsSpan(HeaderHeadBytes));
        return payload;
    }

    private static TransactionLogHeader? DecodeHeader(ReadOnlySpan<byte> payload)
    {
        var magic = TransactionLogFormat.Magic;
        if (payload.Length < HeaderHeadBytes || !payload.StartsWith(magic) || BinaryPrimitives.ReadUInt16LittleEndian(payload[magic.Length..]) != TransactionLogFormat.Version) return null;
        var rest = payload[(magic.Length + sizeof(ushort))..];
        return new(TransactionId.ReadFrom(rest), (LoggedOrganization)rest[TransactionId.Bytes], TransactionLogFormat.ReadIdentity(rest[(TransactionId.Bytes + 1)..]),
            Encoding.UTF8.GetString(payload[HeaderHeadBytes..]));
    }

    /// <summary>The rewritten places of a file, kept by the block of the file in which they begin, so that neither a new one nor a question about a place looks at more than a few blocks,
    /// in whatever order the places are rewritten.</summary>
    private sealed class RewriteTable
    {
        private const int BlockShift = 16;

        private readonly Dictionary<long, List<LoggedRewrite>> _blocks = [];

        /// <summary>The longest rewritten place: how far before a byte a place that holds it can begin.</summary>
        private int _longest;

        internal int Count { get; private set; }

        internal void Clear()
        {
            _blocks.Clear();
            (_longest, Count) = (0, 0);
        }

        /// <summary>Add <paramref name="rewrite"/>, in place of every one it overlaps.</summary>
        internal void Put(LoggedRewrite rewrite)
        {
            foreach (var old in Overlapping(rewrite.Offset, rewrite.End))
            {
                var holder = _blocks[old.Offset >> BlockShift];
                holder.RemoveAt(IndexOf(holder, old.Offset));
                Count--;
            }
            long key = rewrite.Offset >> BlockShift;
            if (!_blocks.TryGetValue(key, out var block)) _blocks[key] = block = [];
            block.Insert(IndexOf(block, rewrite.Offset), rewrite);
            Count++;
            _longest = Math.Max(_longest, rewrite.Length);
        }

        /// <summary>The place of the first entry of <paramref name="block"/> that begins at or after <paramref name="offset"/>.</summary>
        private static int IndexOf(List<LoggedRewrite> block, long offset)
        {
            int low = 0, high = block.Count;
            while (low < high)
            {
                int middle = low + ((high - low) >>> 1);
                if (block[middle].Offset < offset) low = middle + 1;
                else high = middle;
            }
            return low;
        }

        internal List<LoggedRewrite> Overlapping(long from, long to)
        {
            var found = new List<LoggedRewrite>();
            if (Count == 0 || from >= to) return found;
            for (long key = Math.Max(0, from - _longest) >> BlockShift; key <= (to - 1) >> BlockShift; key++)
                if (_blocks.TryGetValue(key, out var block))
                    for (int i = IndexOf(block, from - _longest + 1); i < block.Count && block[i].Offset < to; i++)
                        if (block[i].End > from) found.Add(block[i]);
            return found;
        }

        internal IEnumerable<LoggedRewrite> InOrder() => _blocks.OrderBy(b => b.Key).SelectMany(b => b.Value);
    }
}
