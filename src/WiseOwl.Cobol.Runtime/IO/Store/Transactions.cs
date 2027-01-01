// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The keys and values of the three transaction trees,
/// written in one place so the writer of a holding and every reader of it agree:
/// <list type="bullet">
/// <item>the TRANSACTIONS tree: the 8-byte big-endian transaction id → the transaction's state (<see cref="Entry"/>);</item>
/// <item>the UNDO tree: the transaction id, then (kind, content, identity): under <see cref="RecordKind"/> a record identity (the prime key's channel
/// bytes, or the 8-byte relative record number) → the record's before-image as of the run unit's last COMMIT (the whole
/// frame, ordinal vector included) or the absent marker for a record the transaction created; under
/// <see cref="ValueKind"/> a unique alternate key value the transaction's change freed (the key's index and the value's
/// channel bytes) → nothing;</item>
/// <item>the HOLDINGS tree: (kind, content, identity) → the 8-byte id of the transaction
/// that holds them. It is the file's index, by identity, of every open transaction's UNDO entries: after every statement its keys are those of the UNDO tree
/// without the ids.</item>
/// </list>
/// The content is the number of the one the record is or was in (<see cref="StoreContent"/>): after a COMMIT that gave the file another content, what a transaction holds of the old one is of no record of the new one.
/// The UNDO and HOLDINGS trees are ordered by <see cref="HoldingsKeyOrder"/>, the file's own key orders (§2023:12.4.5.12.4
/// GR1: <i>"The equality or inequality is based on the collating sequence used for the file according to the rules for a
/// relation condition"</i>): two key images the file's collating sequence makes equal are one identity, whatever their
/// bytes, so a holding taken under one spelling is found, and kept, under the other. The TRANSACTIONS
/// tree is keyed by transaction id and is ordered by the bytes, which are numbers.</summary>
internal static class TransactionKeys
{
    /// <summary>The kind of a record holding: its identity.</summary>
    public const byte RecordKind = (byte)'R';

    /// <summary>The kind of a value holding: a unique alternate key value a change freed.</summary>
    public const byte ValueKind = (byte)'V';

    private const byte Absent = 0;
    private const byte Present = 1;

    private const int ContentAt = 1, IdentityAt = ContentAt + sizeof(uint), ValueAt = IdentityAt + sizeof(ushort);

    /// <summary>The longest record identity a holding can carry. An INDEXED
    /// declaration whose prime key is longer cannot be put under commit control (<c>KeyedConnector.FormatHolds</c>).</summary>
    public const int MaxIdentityBytes = BTree.MaxKeyBytes - 1;

    /// <summary>The key of the holding of record <paramref name="identity"/>, of no content yet (<see cref="In"/>).</summary>
    public static byte[] Record(ReadOnlySpan<byte> identity)
    {
        var key = new byte[IdentityAt + identity.Length];
        key[0] = RecordKind;
        identity.CopyTo(key.AsSpan(IdentityAt));
        return key;
    }

    /// <summary>The holding <paramref name="key"/> in the content <paramref name="content"/>.</summary>
    public static byte[] In(uint content, byte[] key)
    {
        var of = (byte[])key.Clone();
        BinaryPrimitives.WriteUInt32BigEndian(of.AsSpan(ContentAt), content);
        return of;
    }

    /// <summary>The content the holding <paramref name="key"/> is in.</summary>
    public static uint ContentOf(ReadOnlySpan<byte> key) => BinaryPrimitives.ReadUInt32BigEndian(key[ContentAt..]);

    /// <summary>The key of the holding of <paramref name="value"/> under alternate key <paramref name="keyIndex"/>, of no content yet (<see cref="In"/>).</summary>
    public static byte[] Value(int keyIndex, ReadOnlySpan<byte> value)
    {
        var key = new byte[ValueAt + value.Length];
        key[0] = ValueKind;
        BinaryPrimitives.WriteUInt16BigEndian(key.AsSpan(IdentityAt), checked((ushort)keyIndex));
        value.CopyTo(key.AsSpan(ValueAt));
        return key;
    }

    /// <summary>Whether <paramref name="key"/> is a record holding.</summary>
    public static bool IsRecord(ReadOnlySpan<byte> key) => key.Length > 0 && key[0] == RecordKind;

    /// <summary>The record identity of a record holding's key.</summary>
    public static byte[] IdentityOf(byte[] key) => key[IdentityAt..];

    /// <summary>The TRANSACTIONS tree's key for transaction <paramref name="id"/>, and a HOLDINGS value naming it.</summary>
    public static byte[] Transaction(ulong id)
    {
        var bytes = new byte[sizeof(ulong)];
        BinaryPrimitives.WriteUInt64BigEndian(bytes, id);
        return bytes;
    }

    /// <summary>The transaction a HOLDINGS value or a TRANSACTIONS or UNDO key names.</summary>
    public static ulong TransactionOf(ReadOnlySpan<byte> bytes) => BinaryPrimitives.ReadUInt64BigEndian(bytes);

    /// <summary>The UNDO tree's key of <paramref name="holding"/> of the transaction <paramref name="owner"/> (<see cref="Transaction"/>).</summary>
    public static byte[] Undo(byte[] owner, byte[] holding) => [.. owner, .. holding];

    /// <summary>The holding an UNDO key names.</summary>
    public static byte[] HoldingOf(ReadOnlySpan<byte> undoKey) => undoKey[sizeof(ulong)..].ToArray();

    private const byte OpenState = 1, PreparedState = 2, DecidedState = 3, CommittedState = 4;
    private const int NewContentOffset = 1;
    private const int CommitOffset = NewContentOffset + sizeof(uint);
    private const int DirectoryOffset = CommitOffset + TransactionId.Bytes;
    private const int PathLengthOffset = DirectoryOffset + TransactionLogFormat.IdentityBytes;
    private const int PathOffset = PathLengthOffset + sizeof(ushort);

    /// <summary>A TRANSACTIONS value: the state (1), the number of the content the transaction is going to give the file (4; 0: none), and of a prepared transaction the id of the COMMIT's transaction (16), the identity of the directory of the file whose log decides, and that file's
    /// path with its length (2) in front.</summary>
    public static byte[] Entry(TransactionEntry entry)
    {
        byte[] path = entry.Prepared is null ? [] : Encoding.UTF8.GetBytes(entry.Prepared.First.Path);
        var bytes = new byte[entry.Prepared is null ? CommitOffset : PathOffset + path.Length];
        BinaryPrimitives.WriteUInt32LittleEndian(bytes.AsSpan(NewContentOffset), entry.NewContent);
        bytes[0] = entry.State is TransactionState.Committed ? CommittedState : OpenState;
        if (entry.Prepared is not { } commit) return bytes;
        bytes[0] = commit.IsDecided ? DecidedState : PreparedState;
        commit.Id.WriteTo(bytes.AsSpan(CommitOffset, TransactionId.Bytes));
        TransactionLogFormat.WriteIdentity(bytes.AsSpan(DirectoryOffset), commit.First.Directory);
        BinaryPrimitives.WriteUInt16LittleEndian(bytes.AsSpan(PathLengthOffset), checked((ushort)path.Length));
        path.CopyTo(bytes, PathOffset);
        return bytes;
    }

    /// <summary>What a TRANSACTIONS value says; null for a value of a form this build does not know, about which nothing may be done.</summary>
    public static TransactionEntry? EntryOf(ReadOnlySpan<byte> value)
    {
        if (value.Length < CommitOffset) return null;
        uint content = BinaryPrimitives.ReadUInt32LittleEndian(value[NewContentOffset..]);
        if (value.Length == CommitOffset) return value[0] switch { OpenState => TransactionEntry.Open with { NewContent = content }, CommittedState => TransactionEntry.Committed, _ => null };
        if (value.Length < PathOffset || value[0] is not (PreparedState or DecidedState)) return null;
        if (value.Length != PathOffset + BinaryPrimitives.ReadUInt16LittleEndian(value[PathLengthOffset..])) return null;
        return new(TransactionState.Prepared, new(TransactionId.ReadFrom(value[CommitOffset..]),
            new(Encoding.UTF8.GetString(value[PathOffset..]), TransactionLogFormat.ReadIdentity(value[DirectoryOffset..])), value[0] == DecidedState), content);
    }

    /// <summary>An UNDO value of a record holding: the before-image <paramref name="frame"/>, or the absent marker
    /// (null: the transaction created the record).</summary>
    public static byte[] BeforeImage(byte[]? frame)
    {
        if (frame is null) return [Absent];
        var value = new byte[1 + frame.Length];
        value[0] = Present;
        frame.CopyTo(value, 1);
        return value;
    }

    /// <summary>The before-image an UNDO value holds: the frame, or null for the absent marker.</summary>
    public static byte[]? ImageOf(byte[] value) => value.Length > 0 && value[0] == Present ? value[1..] : null;
}

/// <summary>What has become of a transaction that is in the file.</summary>
internal enum TransactionState
{
    /// <summary>Its owner changes records; a dead owner's is rolled back.</summary>
    Open,

    /// <summary>It is prepared for a COMMIT over several files, whose first file says what becomes of it.</summary>
    Prepared,

    /// <summary>It is committed, and what it held is being given back in more than one statement of the store.</summary>
    Committed,
}

/// <summary>What the file says of a transaction. <paramref name="Prepared"/>: the COMMIT it is prepared for. <paramref name="NewContent"/>: the number of the content that its COMMIT gives the file
/// (<see cref="PagedFile.New"/>); 0: the file keeps the one it has.</summary>
internal sealed record TransactionEntry(TransactionState State, PreparedCommit? Prepared = null, uint NewContent = 0)
{
    public static readonly TransactionEntry Open = new(TransactionState.Open), Committed = new(TransactionState.Committed);

    /// <summary>What <paramref name="file"/> says of transaction <paramref name="id"/>; null when it is not there. '30' for an entry this build cannot read.</summary>
    public static StoreStatus Of(PagedFile file, ulong id, out TransactionEntry? entry)
    {
        entry = null;
        var status = file.Tree(TreeId.Transactions).TryGet(TransactionKeys.Transaction(id), out var value);
        if (status != StoreStatus.Ok || value is null) return status;
        entry = TransactionKeys.EntryOf(value);
        return entry is null ? StoreStatus.PermanentError : StoreStatus.Ok;
    }

    /// <summary>Put into <paramref name="edits"/> that this is what the file says of transaction <paramref name="id"/>.</summary>
    public void PutInto(StatementEdits edits, ulong id) => edits.Put(TreeId.Transactions, TransactionKeys.Transaction(id), TransactionKeys.Entry(this));
}

/// <summary>The COMMIT over several files that a keyed store's transaction is prepared for (§2023:14.9.7.4 GR3): the transaction's id, the same in every
/// file of the COMMIT, and the file whose log says how the COMMIT went. <paramref name="IsDecided"/>: that it was decided is known, and nobody has to ask any more.</summary>
internal sealed record PreparedCommit(TransactionId Id, FirstParticipant First, bool IsDecided = false);

/// <summary>What is known of a <see cref="PreparedCommit"/> whose run unit has died.</summary>
internal enum CommitDecision
{
    /// <summary>The log of the first file says so: every file of the COMMIT is committed.</summary>
    Committed,

    /// <summary>The place of that log can be reached, and no log there says so: the COMMIT was never decided, and no file of it is committed.</summary>
    NotCommitted,

    /// <summary>The place cannot be reached, or a log there cannot be read. A volume that is not mounted looks like an empty directory, which is another one, and nobody here can know.</summary>
    Unknown,
}

/// <summary>The order of the UNDO and HOLDINGS trees' keys: a
/// holding key is a kind byte, the number of a content and then an identity, and two keys are the same holding exactly when the file says they are
/// the same key. A <see cref="TransactionKeys.RecordKind"/> key compares its record identity through
/// <paramref name="records"/>, the order of the prime tree (the record's identity is its prime key, and §2023:12.4.5.12.4
/// GR1 decides the equality of two prime keys by <i>"the collating sequence used for the file according to the rules for a
/// relation condition"</i>); a <see cref="TransactionKeys.ValueKind"/> key compares its alternate key number and then the
/// value through that key's own order in <paramref name="values"/> (§2023:14.9.51.4 GR35: <i>"The comparison used for ensuring
/// uniqueness, for ordering records, or for suppressing records in the physical file is based on the collating sequence
/// for the file"</i>). Compared as bytes, a holding taken under the spelling "abcd" would not be found by a writer of "ABCD"
/// where the file's sequence makes the two keys one, and a transaction's second change of the record under the other
/// spelling would keep a second before-image (an image the first change had already replaced) for a ROLLBACK to
/// restore.
/// <para>The orders are the connector's, handed to the store when it opens the file (<see cref="StoreOrders"/>). A relative file's identity is its 8-byte big-endian record number, which
/// the bytes order (<see cref="RecordNumbers"/>). An alternate key number <paramref name="values"/> has no order for, a
/// connector that declares fewer keys than the file records, under the <c>WISEOWL_COBOL_KEYCHECK</c> opt-out
/// (<c>FixedFileAttributes.Conflicts</c>), compares as bytes: the opt-out's own limit.</para></summary>
internal sealed class HoldingsKeyOrder(IKeyOrder records, IReadOnlyList<IKeyOrder> values) : IKeyOrder
{
    /// <summary>The order of a RELATIVE file's holdings: record numbers, big-endian, so the bytes are the numeric order.</summary>
    public static HoldingsKeyOrder RecordNumbers { get; } = new(KeyOrders.Ordinal, []);

    /// <summary>What is before a record's identity, and before an alternate key's value: the kind and the content, and the number of the key.</summary>
    private const int RecordHead = 1 + sizeof(uint), ValueHead = RecordHead + sizeof(ushort);

    /// <inheritdoc/>
    public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right)
    {
        int heads = left[..RecordHead].SequenceCompareTo(right[..RecordHead]);
        if (heads != 0) return heads;
        if (left[0] == TransactionKeys.RecordKind) return records.Compare(left[RecordHead..], right[RecordHead..]);
        int index = BinaryPrimitives.ReadUInt16BigEndian(left[RecordHead..]);
        int keys = index.CompareTo(BinaryPrimitives.ReadUInt16BigEndian(right[RecordHead..]));
        if (keys != 0) return keys;
        return (index < values.Count ? values[index] : KeyOrders.Ordinal).Compare(left[ValueHead..], right[ValueHead..]);
    }

    /// <summary>The identity's order's prepared probe (the record's or the alternate key's), behind the kind byte and the
    /// key number that <see cref="Compare"/> compares first; null when that order has no prepared form.</summary>
    public PreparedProbe? Prepare(ReadOnlySpan<byte> probe, bool prefix)
    {
        if (prefix) throw new NotSupportedException("a holding key is never a partial key");
        if (probe[0] == TransactionKeys.RecordKind)
            return records.Prepare(probe[RecordHead..], prefix: false) is { } record ? new HoldingProbe(probe[..RecordHead].ToArray(), record) : null;
        int index = BinaryPrimitives.ReadUInt16BigEndian(probe[RecordHead..]);
        return (index < values.Count ? values[index] : KeyOrders.Ordinal).Prepare(probe[ValueHead..], prefix: false) is { } value
            ? new HoldingProbe(probe[..ValueHead].ToArray(), value)
            : null;
    }

    /// <summary>A holding key prepared: its head (the kind byte, the content, and a value's key number), compared as <see cref="Compare"/>
    /// compares it, then its identity through the identity's prepared probe.</summary>
    private sealed class HoldingProbe : PreparedProbe
    {
        private readonly byte[] _head;
        private readonly PreparedProbe _identity;

        public HoldingProbe(byte[] head, PreparedProbe identity)
        {
            _head = head;
            _identity = identity;
        }

        public override int Against(ReadOnlySpan<byte> stored)
        {
            // Every number in the head is big-endian, and a key of another kind differs in the first byte.
            int heads = stored[..Math.Min(stored.Length, _head.Length)].SequenceCompareTo(_head);
            return heads != 0 ? heads : _identity.Against(stored[_head.Length..]);
        }
    }

    /// <summary>A holding is looked up whole: no START takes a partial key of the UNDO or HOLDINGS tree.</summary>
    public bool PrefixNarrows(int prefixLength) => throw new NotSupportedException("a holding key is never a partial key");

    /// <inheritdoc cref="PrefixNarrows"/>
    public int ComparePrefix(ReadOnlySpan<byte> stored, ReadOnlySpan<byte> prefix) =>
        throw new NotSupportedException("a holding key is never a partial key");

    /// <summary>Zeros: no seek of these trees asks for a bound (<see cref="IKeyOrder.MarksOf"/>).</summary>
    public TreeMarks MarksOf(ReadOnlySpan<byte> key) => default;

    /// <inheritdoc cref="PrefixNarrows"/>
    public int[] BoundOf(ReadOnlySpan<byte> prefix, TreeMarks marks) =>
        throw new NotSupportedException("a holding key is never a partial key");

    /// <inheritdoc cref="PrefixNarrows"/>
    public int CompareBound(ReadOnlySpan<byte> stored, int[] bound) =>
        throw new NotSupportedException("a holding key is never a partial key");
}

/// <summary>Adds to <paramref name="edits"/> what puts the record under <paramref name="identity"/> back to <paramref name="image"/> (null: there was no record) in the trees of
/// <paramref name="content"/> as they stand: the organization's part of a ROLLBACK. A frame goes back with its old ordinals, and the alternate trees' entries follow from it. No uniqueness check and no lock test
/// is made: every identity and unique value a rollback puts back is a holding of the transaction, which no writer passed
/// while its owner lived and none after its death without this rollback having run first.</summary>
internal delegate StoreStatus RestoreRecord(StoreContent content, StatementEdits edits, byte[] identity, byte[]? image);

/// <summary>What a COMMIT did on a file: it committed, was refused with the transaction intact, had its decision
/// refused and reversed, or its outcome is not known.</summary>
internal enum CommitOutcome
{
    /// <summary>The decision is durable.</summary>
    Committed,

    /// <summary>Refused before the decision was written: the transaction is intact.</summary>
    Refused,

    /// <summary>The sync of the decision was refused and the transaction was rolled back: every future reads it as not committed.</summary>
    Reversed,

    /// <summary>The sync of the decision was refused: whether the transaction is committed is what the next OPEN finds.</summary>
    Unacknowledged,
}
