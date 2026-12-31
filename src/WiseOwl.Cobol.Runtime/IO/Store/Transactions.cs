// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The keys and values of the three transaction trees,
/// written in one place so the writer of a holding and every reader of it agree:
/// <list type="bullet">
/// <item>the TRANSACTIONS tree (its root in the meta page): the 8-byte big-endian transaction id → the 12-byte POINTER to
/// the transaction's UNDO tree;</item>
/// <item>an UNDO tree, keyed (kind, identity): under <see cref="RecordKind"/> a record identity (the prime key's channel
/// bytes, or the 8-byte relative record number) → the record's before-image as of the run unit's last COMMIT (the whole
/// frame, ordinal vector included) or the absent marker for a record the transaction created; under
/// <see cref="ValueKind"/> a unique alternate key value the transaction's change freed (the key's index and the value's
/// channel bytes) → nothing;</item>
/// <item>the HOLDINGS tree (its root in the meta page): the same (kind, identity) keys → the 8-byte id of the transaction
/// that holds them. It is the file's index, by identity, of every open transaction's UNDO entries, and a transaction's
/// UNDO tree is its own list of its holdings: after every statement the HOLDINGS tree's key set equals the union of the
/// UNDO trees' key sets.</item>
/// </list>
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

    /// <summary>The longest record identity a holding can carry: the tree's key bound less the kind byte. An INDEXED
    /// declaration whose prime key is longer cannot be put under commit control (<c>KeyedConnector.FormatHolds</c>).</summary>
    public const int MaxIdentityBytes = BTree.MaxKeyBytes - 1;

    /// <summary>The key of the holding of record <paramref name="identity"/>.</summary>
    public static byte[] Record(ReadOnlySpan<byte> identity)
    {
        var key = new byte[1 + identity.Length];
        key[0] = RecordKind;
        identity.CopyTo(key.AsSpan(1));
        return key;
    }

    /// <summary>The key of the holding of <paramref name="value"/> under alternate key <paramref name="keyIndex"/>.</summary>
    public static byte[] Value(int keyIndex, ReadOnlySpan<byte> value)
    {
        var key = new byte[3 + value.Length];
        key[0] = ValueKind;
        BinaryPrimitives.WriteUInt16BigEndian(key.AsSpan(1), checked((ushort)keyIndex));
        value.CopyTo(key.AsSpan(3));
        return key;
    }

    /// <summary>Whether <paramref name="key"/> is a record holding.</summary>
    public static bool IsRecord(ReadOnlySpan<byte> key) => key.Length > 0 && key[0] == RecordKind;

    /// <summary>The record identity of a record holding's key.</summary>
    public static byte[] IdentityOf(byte[] key) => key[1..];

    /// <summary>The TRANSACTIONS tree's key for transaction <paramref name="id"/>, and a HOLDINGS value naming it.</summary>
    public static byte[] Transaction(ulong id)
    {
        var bytes = new byte[sizeof(ulong)];
        BinaryPrimitives.WriteUInt64BigEndian(bytes, id);
        return bytes;
    }

    /// <summary>The transaction a HOLDINGS value or a TRANSACTIONS key names.</summary>
    public static ulong TransactionOf(ReadOnlySpan<byte> bytes) => BinaryPrimitives.ReadUInt64BigEndian(bytes);

    /// <summary>A TRANSACTIONS value: the POINTER to an UNDO tree.</summary>
    public static byte[] Pointer(PagePointer pointer)
    {
        var bytes = new byte[PagePointer.Bytes];
        pointer.Write(bytes);
        return bytes;
    }

    /// <summary>The UNDO tree a TRANSACTIONS value names.</summary>
    public static PagePointer PointerOf(ReadOnlySpan<byte> value) => PagePointer.Read(value);

    /// <summary>State 1 is an open transaction's, which is never written.</summary>
    private const byte PreparedState = 2, DecidedState = 3;
    private const int StateOffset = PagePointer.Bytes;
    private const int CommitOffset = StateOffset + 1;
    private const int DirectoryOffset = CommitOffset + TransactionId.Bytes;
    private const int PathLengthOffset = DirectoryOffset + TransactionLogFormat.IdentityBytes;
    private const int PathOffset = PathLengthOffset + sizeof(ushort);

    /// <summary>The TRANSACTIONS value of a transaction that is prepared to commit: the POINTER to its UNDO tree, the state (2, or 3 when the COMMIT is known to be decided), the 16 bytes
    /// of the transaction's id, the identity of the directory of the file whose log decides, and that file's path with its length (2) in front. An open transaction's value is the pointer alone
    /// (<see cref="Pointer"/>).</summary>
    public static byte[] Prepared(PagePointer undo, PreparedCommit commit)
    {
        byte[] path = Encoding.UTF8.GetBytes(commit.First.Path);
        var bytes = new byte[PathOffset + path.Length];
        undo.Write(bytes);
        bytes[StateOffset] = commit.IsDecided ? DecidedState : PreparedState;
        commit.Id.WriteTo(bytes.AsSpan(CommitOffset, TransactionId.Bytes));
        TransactionLogFormat.WriteIdentity(bytes.AsSpan(DirectoryOffset), commit.First.Directory);
        BinaryPrimitives.WriteUInt16LittleEndian(bytes.AsSpan(PathLengthOffset), checked((ushort)path.Length));
        path.CopyTo(bytes, PathOffset);
        return bytes;
    }

    /// <summary>What a TRANSACTIONS value says of a COMMIT: <paramref name="commit"/> is null for an open transaction. False for a value of a
    /// form this build does not know, about which nothing may be done.</summary>
    public static bool TryReadPrepared(ReadOnlySpan<byte> value, out PreparedCommit? commit)
    {
        commit = null;
        if (value.Length == PagePointer.Bytes) return true;
        if (value.Length < PathOffset || value[StateOffset] is not (PreparedState or DecidedState)) return false;
        if (value.Length != PathOffset + BinaryPrimitives.ReadUInt16LittleEndian(value[PathLengthOffset..])) return false;
        commit = new(TransactionId.ReadFrom(value[CommitOffset..]), new(Encoding.UTF8.GetString(value[PathOffset..]), TransactionLogFormat.ReadIdentity(value[DirectoryOffset..])),
            value[StateOffset] == DecidedState);
        return true;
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

/// <summary>The rewrite of a transaction's TRANSACTIONS entry that prepares it (<see cref="StorePromotion.Prepare"/>).</summary>
internal sealed class TransactionPreparation(BTree transactions) : IStatementAddition
{
    public BTree[] Trees => [transactions];

    public StoreStatus Flush(PageStatement statement)
    {
        var status = transactions.Flush(statement, out var root);
        if (status == StoreStatus.Ok) statement.SetTransactionsRoot(root);
        else Discard();
        return status;
    }

    public void Discard() => transactions.Discard();
}

/// <summary>The order of the UNDO and HOLDINGS trees' keys: a
/// holding key is a kind byte and then an identity, and two keys are the same holding exactly when the file says they are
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
/// <para>The orders are the connector's, handed to the page layer when it opens the file
/// (<see cref="PagedFile.HoldingsOrder"/>), because the page layer retires a transaction (a COMMIT's retirement, the restart
/// rule, the fence) with no connector in reach. A relative file's identity is its 8-byte big-endian record number, which
/// the bytes order (<see cref="RecordNumbers"/>). An alternate key number <paramref name="values"/> has no order for, a
/// connector that declares fewer keys than the file records, under the <c>WISEOWL_COBOL_KEYCHECK</c> opt-out
/// (<c>FixedFileAttributes.Conflicts</c>), compares as bytes: the opt-out's own limit.</para></summary>
internal sealed class HoldingsKeyOrder(IKeyOrder records, IReadOnlyList<IKeyOrder> values) : IKeyOrder
{
    /// <summary>The order of a RELATIVE file's holdings: record numbers, big-endian, so the bytes are the numeric order.</summary>
    public static HoldingsKeyOrder RecordNumbers { get; } = new(KeyOrders.Ordinal, []);

    /// <inheritdoc/>
    public int Compare(ReadOnlySpan<byte> left, ReadOnlySpan<byte> right)
    {
        int kinds = left[0].CompareTo(right[0]);
        if (kinds != 0) return kinds;
        if (left[0] == TransactionKeys.RecordKind) return records.Compare(left[1..], right[1..]);
        int index = BinaryPrimitives.ReadUInt16BigEndian(left[1..]);
        int keys = index.CompareTo(BinaryPrimitives.ReadUInt16BigEndian(right[1..]));
        if (keys != 0) return keys;
        return (index < values.Count ? values[index] : KeyOrders.Ordinal).Compare(left[3..], right[3..]);
    }

    /// <summary>The identity's order's prepared probe (the record's or the alternate key's), behind the kind byte and the
    /// key number that <see cref="Compare"/> compares first; null when that order has no prepared form.</summary>
    public PreparedProbe? Prepare(ReadOnlySpan<byte> probe, bool prefix)
    {
        if (prefix) throw new NotSupportedException("a holding key is never a partial key");
        if (probe[0] == TransactionKeys.RecordKind)
            return records.Prepare(probe[1..], prefix: false) is { } record ? new HoldingProbe(probe[..1].ToArray(), record) : null;
        int index = BinaryPrimitives.ReadUInt16BigEndian(probe[1..]);
        return (index < values.Count ? values[index] : KeyOrders.Ordinal).Prepare(probe[3..], prefix: false) is { } value
            ? new HoldingProbe(probe[..3].ToArray(), value)
            : null;
    }

    /// <summary>A holding key prepared: its head (the kind byte, and a value's key number), compared as <see cref="Compare"/>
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
            int kinds = stored[0].CompareTo(_head[0]);
            if (kinds != 0) return kinds;
            if (_head.Length > 1)
            {
                int keys = BinaryPrimitives.ReadUInt16BigEndian(stored[1..]).CompareTo(BinaryPrimitives.ReadUInt16BigEndian(_head.AsSpan(1)));
                if (keys != 0) return keys;
            }
            return _identity.Against(stored[_head.Length..]);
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

/// <summary>One walk of a transaction's UNDO tree, and everything that retires it:
/// every key the walk meets (R and V alike) removed from the HOLDINGS tree, the transaction's entry
/// removed from the TRANSACTIONS tree, and the UNDO tree emptied (every page of it superseded, so the statement releases
/// it). A COMMIT's retirement (<c>StorePromotion</c>'s retirement statement, which the slot write decided) walks with no
/// restore; a ROLLBACK, a dead owner's rollback and a COMMIT's reversal re-apply every R before-image through
/// <c>restore</c> on the way. It is the one enumeration of a transaction's holdings, so whoever retires or rolls back a
/// transaction finds every lock it holds. The edits are in memory; the caller's statement flushes them
/// (<see cref="Trees"/>, the UNDO tree first: nothing else references it).</summary>
internal sealed class TransactionRetirement
{
    private TransactionRetirement(BTree undo, BTree transactions, BTree holdings)
    {
        Undo = undo;
        Transactions = transactions;
        Holdings = holdings;
    }

    /// <summary>The emptied UNDO tree.</summary>
    public BTree Undo { get; }

    /// <summary>The TRANSACTIONS tree without the transaction's entry.</summary>
    public BTree Transactions { get; }

    /// <summary>The HOLDINGS tree without the transaction's keys.</summary>
    public BTree Holdings { get; }

    /// <summary>The three trees, in the order the statement flushes them.</summary>
    public BTree[] Trees => [Undo, Transactions, Holdings];

    /// <summary>The retirement of transaction <paramref name="id"/> over the trees <paramref name="meta"/> names: null
    /// when the TRANSACTIONS tree holds no such entry (it was retired already: a rollback is idempotent). A torn page
    /// answers '30'.</summary>
    public static StoreStatus Of(PagedFile file, MetaPage meta, ulong id, Func<byte[], byte[]?, StoreStatus>? restore,
        out TransactionRetirement? retirement)
    {
        retirement = null;
        if (meta.TransactionsRoot.IsNone) return StoreStatus.Ok;
        var transactions = new PagedTree(file, KeyOrders.Ordinal, meta.TransactionsRoot);
        var status = transactions.TryGet(TransactionKeys.Transaction(id), out var entry);
        if (status != StoreStatus.Ok || entry is null) return status;
        var undo = new PagedTree(file, file.HoldingsOrder, TransactionKeys.PointerOf(entry));
        var holdings = new PagedTree(file, file.HoldingsOrder, meta.HoldingsRoot);
        var keys = new List<byte[]>();
        if ((status = undo.First(out var cursor)) != StoreStatus.Ok) return status;
        while (cursor.HasCurrent)
        {
            byte[] key = cursor.Key;
            if (restore is not null && TransactionKeys.IsRecord(key))
            {
                if ((status = cursor.ReadValue(out var value)) != StoreStatus.Ok) return status;
                if ((status = restore(TransactionKeys.IdentityOf(key), TransactionKeys.ImageOf(value))) != StoreStatus.Ok)
                    return status;
            }
            keys.Add(key);
            if ((status = cursor.Next()) != StoreStatus.Ok) return status;
        }
        foreach (var key in keys)
            if ((status = holdings.Delete(key, out _)) != StoreStatus.Ok) return status;
        if ((status = transactions.Delete(TransactionKeys.Transaction(id), out _)) != StoreStatus.Ok) return status;
        if ((status = undo.Clear()) != StoreStatus.Ok) return status;
        retirement = new TransactionRetirement(undo, transactions, holdings);
        return StoreStatus.Ok;
    }

    /// <summary>Flush the three trees through <paramref name="statement"/> and set the two meta roots: '30' at a refused
    /// write (the statement is refused; nothing it wrote is reachable, since it wrote only pages no tree references).</summary>
    public StoreStatus Flush(PageStatement statement)
    {
        if (Undo.Flush(statement, out _) is var undone && undone != StoreStatus.Ok) return undone;
        if (Transactions.Flush(statement, out var transactionsRoot) is var t && t != StoreStatus.Ok) return t;
        if (Holdings.Flush(statement, out var holdingsRoot) is var h && h != StoreStatus.Ok) return h;
        statement.SetTransactionsRoot(transactionsRoot);
        statement.SetHoldingsRoot(holdingsRoot);
        return StoreStatus.Ok;
    }

    /// <summary>Drop the pending edits.</summary>
    public void Discard()
    {
        foreach (var tree in Trees) tree.Discard();
    }
}

/// <summary>The data trees one ROLLBACK statement edits: the
/// organization's, over the roots of the meta the statement starts from. <see cref="Restore"/> writes a before-image
/// back under its identity (a frame with its old ordinals, the alternate trees' composite entries rebuilt from the
/// frame's ordinal vector, the absent marker a delete) in memory; <see cref="Edited"/> lists every tree it changed with
/// the meta root it sets (<see cref="TreeChange"/>). No uniqueness check and no lock test
/// runs: every identity and unique value a rollback re-inserts is a holding of the transaction, which no writer passed
/// while its owner lived and none after its death without this rollback having run first.</summary>
internal interface IRestoringTrees
{
    /// <summary>Re-apply <paramref name="image"/> (null: the record is absent) under <paramref name="identity"/>.</summary>
    StoreStatus Restore(byte[] identity, byte[]? image);

    /// <summary>Every data tree a restore changed, with the meta root it sets.</summary>
    IReadOnlyList<TreeChange> Edited { get; }
}

/// <summary>Makes the organization's <see cref="IRestoringTrees"/> over <paramref name="meta"/>'s roots: handed to the
/// page layer by the connector so a COMMIT whose second sync is refused can reverse itself without
/// the page layer knowing an organization.</summary>
internal delegate IRestoringTrees RestoringTreesFactory(PagedFile file, MetaPage meta);

/// <summary>What a COMMIT's promotion did: it committed, was refused with the transaction intact, or had its second sync
/// refused (reversed, or unacknowledged when the reversal was refused too).</summary>
internal enum CommitOutcome
{
    /// <summary>Sync 2 landed: committed, whatever became of the retirement (the next entry completes it).</summary>
    Committed,

    /// <summary>Refused before the slot write was done (at the claim, sync 1 or the slot write): the transaction is intact, and the
    /// claim is unwound by the next entry's restart rule, the owner's own ROLLBACK's included.</summary>
    Refused,

    /// <summary>Sync 2 refused, the UNACKNOWLEDGED COMMIT, and the reversal landed: the transaction is rolled back and the
    /// rollback promoted and synced, so every future reads it; the COMMIT answers unsuccessful.</summary>
    Reversed,

    /// <summary>Sync 2 refused and the reversal refused too: the transaction's fate on the medium is unknown; the store
    /// marks the file UNACKNOWLEDGED and every ROLLBACK answers by a promotion's sync.</summary>
    Unacknowledged,
}
