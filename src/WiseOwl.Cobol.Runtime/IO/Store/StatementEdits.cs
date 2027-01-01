// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A statement that changes a store, as the edits it makes: what <see cref="PagedFile.Execute"/> takes, puts into the log as one record and then
/// applies. The edits are written once, in the form the record has, so what a statement applies and what a recovery applies are the same bytes read by the same
/// code (<see cref="Reader"/>).
/// <para>The payload: release mint (8), transaction mint (8), count (4), then per edit the tree (1), the operation (1), the key's length (2), the
/// value's length (4), the key and the value. The operation of a put also says how its value is stored: 1, the one there is, is as it stands, and a store refuses
/// a number it does not know (<see cref="Reader.IsUnknown"/>). A put inserts or replaces; a delete of a key that is not there does nothing. Two more operations set and clear one bit of a value that
/// begins with a page number (<see cref="ExtentEntry"/>); their value is the bit's number (4). Whoever builds a statement has
/// decided on the trees as they stand that each edit is right: the store checks nothing of it again.</para>
/// <para>One object serves statement after statement (<see cref="Clear"/>).</para></summary>
internal sealed class StatementEdits
{
    private const int CountOffset = 16;
    private const int ContentOffset = 20;
    private const int FirstEdit = 24;
    private const int EditHeaderBytes = 8;
    private const byte PutOperation = 1;
    private const byte DeleteOperation = 2;
    private const byte SetBitOperation = 3;
    private const byte ClearBitOperation = 4;
    private const byte InOperation = 5;
    private const byte BeginOperation = 6;
    private const byte TakeOperation = 7;
    private const byte DropOperation = 8;

    /// <summary>The room before the payload for a record's header and its random bytes.</summary>
    private const int Front = LogRecord.HeaderBytes + LogRecord.RandomBytes;

    private byte[] _bytes = new byte[1024];
    private int _end = Front + FirstEdit;

    /// <summary>How many edits the statement has.</summary>
    public int Count { get; private set; }

    /// <summary>How many release ordinals the statement mints (§2023:14.9.51.4 GR40), from <see cref="PagedFile.ReleaseMint"/>.</summary>
    public int Ordinals { get; set; }

    /// <summary>The transaction id the statement is the first to carry, or 0.</summary>
    public ulong DrawnTransaction { get; set; }

    private uint _first, _in;

    /// <summary>The payload as it stands.</summary>
    public ReadOnlySpan<byte> Payload => _bytes.AsSpan(Front, _end - Front);

    /// <summary>No edit.</summary>
    public StatementEdits Clear()
    {
        _end = Front + FirstEdit;
        (Count, Ordinals, DrawnTransaction, _first, _in) = (0, 0, 0, 0, 0);
        return this;
    }

    /// <summary>The edits that follow are of the records of content <paramref name="content"/>. Where nobody says it, they are of the current one. The log names the content of every edit, because a recovery
    /// reads records from before a COMMIT that changed it (<see cref="PagedFile"/>).</summary>
    public StatementEdits In(uint content)
    {
        if (_in == content) return this;
        if (Count == 0) _first = content;
        else AddOf(content, InOperation, 0);
        _in = content;
        return this;
    }

    /// <summary>Begin <paramref name="content"/>, which has no record, beside the current one.</summary>
    public void Begin(ContentState content) => ContentPage.Encode(content).CopyTo(AddOf(content.Number, BeginOperation, PageHeader.PageSize));

    /// <summary>Make the content that was begun as <paramref name="content"/> the current one; the one before it is dropped.</summary>
    public void Take(uint content) => AddOf(content, TakeOperation, 0);

    /// <summary>Drop the content that was begun as <paramref name="content"/>.</summary>
    public void Drop(uint content) => AddOf(content, DropOperation, 0);

    private Span<byte> AddOf(uint content, byte operation, int valueBytes)
    {
        scoped Span<byte> key = stackalloc byte[sizeof(uint)];
        BinaryPrimitives.WriteUInt32BigEndian(key, content);
        return Add(0, operation, key, valueBytes);
    }

    /// <summary>Make <paramref name="value"/> the value of <paramref name="key"/> in <paramref name="tree"/>.</summary>
    public void Put(byte tree, ReadOnlySpan<byte> key, ReadOnlySpan<byte> value) => value.CopyTo(PutRoom(tree, key, value.Length));

    /// <summary>The room for a value of <paramref name="valueBytes"/> bytes that becomes the value of <paramref name="key"/> in <paramref name="tree"/>: the caller writes all of it, before the next edit.</summary>
    public Span<byte> PutRoom(byte tree, ReadOnlySpan<byte> key, int valueBytes) => Add(tree, PutOperation, key, valueBytes);

    /// <summary>Set bit <paramref name="bit"/> of the extent <paramref name="key"/> in <paramref name="tree"/> (<see cref="ExtentEntry"/>), which has the entry.</summary>
    public void SetBit(byte tree, ReadOnlySpan<byte> key, int bit) => BinaryPrimitives.WriteInt32LittleEndian(Add(tree, SetBitOperation, key, sizeof(int)), bit);

    /// <summary>Clear bit <paramref name="bit"/> of the extent <paramref name="key"/> in <paramref name="tree"/>, which has the entry.</summary>
    public void ClearBit(byte tree, ReadOnlySpan<byte> key, int bit) => BinaryPrimitives.WriteInt32LittleEndian(Add(tree, ClearBitOperation, key, sizeof(int)), bit);

    /// <summary>Take <paramref name="key"/> out of <paramref name="tree"/>.</summary>
    public void Delete(byte tree, ReadOnlySpan<byte> key) => Add(tree, DeleteOperation, key, 0);

    private Span<byte> Add(byte tree, byte operation, scoped ReadOnlySpan<byte> key, int valueBytes)
    {
        if (key.Length > BTree.MaxStoredKeyBytes)
            throw new ArgumentException($"a key holds at most {BTree.MaxStoredKeyBytes} bytes, not {key.Length}; the OPEN refuses the declaration first", nameof(key));
        int end = checked(_end + EditHeaderBytes + key.Length + valueBytes);
        Grow(end);
        var at = _bytes.AsSpan(_end);
        at[0] = tree;
        at[1] = operation;
        BinaryPrimitives.WriteUInt16LittleEndian(at[2..], (ushort)key.Length);
        BinaryPrimitives.WriteInt32LittleEndian(at[4..], valueBytes);
        key.CopyTo(at[EditHeaderBytes..]);
        _end = end;
        Count++;
        return _bytes.AsSpan(end - valueBytes, valueBytes);
    }

    private void Grow(int end)
    {
        if (end + LogRecord.ChecksumBytes > _bytes.Length)
            Array.Resize(ref _bytes, checked((int)Math.Min(Array.MaxLength, Math.Max(2L * _bytes.Length, end + (long)LogRecord.ChecksumBytes))));
    }

    /// <summary>Where the statement stands, to come back to (<see cref="ReturnTo"/>).</summary>
    internal readonly record struct Place(int End, int Count, uint First, uint In);

    /// <summary>The edits so far.</summary>
    internal Place Here => new(_end, Count, _first, _in);

    /// <summary>Take back every edit since <paramref name="place"/>.</summary>
    internal void ReturnTo(Place place) => (_end, Count, _first, _in) = (place.End, place.Count, place.First, place.In);

    /// <summary>Whether the statement deletes <paramref name="key"/>, by its bytes, from <paramref name="tree"/>.</summary>
    internal bool Deletes(byte tree, ReadOnlySpan<byte> key)
    {
        for (var edits = Read(); edits.Next();)
            if (edits.IsDelete && edits.Tree == tree && edits.Key.SequenceEqual(key)) return true;
        return false;
    }

    /// <summary>A reader before the first of the edits so far.</summary>
    internal Reader Read()
    {
        BinaryPrimitives.WriteInt32LittleEndian(_bytes.AsSpan(Front + CountOffset), Count);
        return new Reader(Payload);
    }

    /// <summary>Set the payload's head: the two mints as the statement leaves them, the count of its edits, and the content the first of them is of, which is <paramref name="current"/> unless
    /// <see cref="In"/> said otherwise.</summary>
    internal void SetHead(ulong release, ulong transaction, uint current)
    {
        BinaryPrimitives.WriteUInt64LittleEndian(_bytes.AsSpan(Front), release);
        BinaryPrimitives.WriteUInt64LittleEndian(_bytes.AsSpan(Front + 8), transaction);
        BinaryPrimitives.WriteInt32LittleEndian(_bytes.AsSpan(Front + CountOffset), Count);
        BinaryPrimitives.WriteUInt32LittleEndian(_bytes.AsSpan(Front + ContentOffset), _first != 0 ? _first : current);
    }

    /// <summary>The whole record around the payload, with nothing but the payload in place (<see cref="LogRecord.Seal"/> does the rest).</summary>
    internal Span<byte> Record(bool random)
    {
        Grow(_end);
        int start = random ? 0 : LogRecord.RandomBytes;
        return _bytes.AsSpan(start, _end + LogRecord.ChecksumBytes - start);
    }

    /// <summary>Reads the edits of a payload in their order.</summary>
    internal ref struct Reader
    {
        private ReadOnlySpan<byte> _rest;
        private int _left;

        /// <summary>A reader before the first edit of <paramref name="payload"/>.</summary>
        public Reader(ReadOnlySpan<byte> payload)
        {
            ReleaseMint = BinaryPrimitives.ReadUInt64LittleEndian(payload);
            TransactionMint = BinaryPrimitives.ReadUInt64LittleEndian(payload[8..]);
            _left = BinaryPrimitives.ReadInt32LittleEndian(payload[CountOffset..]);
            Content = BinaryPrimitives.ReadUInt32LittleEndian(payload[ContentOffset..]);
            _rest = payload[FirstEdit..];
        }

        /// <summary>The release mint after the statement.</summary>
        public ulong ReleaseMint { get; }

        /// <summary>The transaction mint after the statement.</summary>
        public ulong TransactionMint { get; }

        /// <summary>The content the current edit is of.</summary>
        public uint Content { get; private set; }

        /// <summary>What the edit does to <see cref="Content"/> as a whole; <see cref="ContentChange.None"/> for an edit of a tree or a slot.</summary>
        public ContentChange Change { get; private set; }

        /// <summary>The current edit's tree.</summary>
        public byte Tree { get; private set; }

        /// <summary>Whether the current edit is a delete.</summary>
        public bool IsDelete { get; private set; }

        /// <summary>Whether the current edit sets or clears one bit of the value.</summary>
        public bool IsBit { get; private set; }

        /// <summary>The bit it is about, and whether it is set.</summary>
        public (int Number, bool Set) Bit { get; private set; }

        /// <summary>The current edit's key.</summary>
        public ReadOnlySpan<byte> Key { get; private set; }

        /// <summary>The current edit's value.</summary>
        public ReadOnlySpan<byte> Value { get; private set; }

        /// <summary>Whether the edit last read is of a form this build does not know: nothing behind it can be read.</summary>
        public bool IsUnknown { get; private set; }

        /// <summary>Go to the next edit; false behind the last, and at one that <see cref="IsUnknown"/>.</summary>
        public bool Next()
        {
            while (_left > 0 && _rest[1] == InOperation)
            {
                Content = BinaryPrimitives.ReadUInt32BigEndian(_rest[EditHeaderBytes..]);
                _rest = _rest[(EditHeaderBytes + sizeof(uint))..];
                _left--;
            }
            if (_left == 0) return false;
            _left--;
            if (_rest[1] is < PutOperation or > DropOperation)
            {
                IsUnknown = true;
                return false;
            }
            int keyBytes = BinaryPrimitives.ReadUInt16LittleEndian(_rest[2..]), valueBytes = BinaryPrimitives.ReadInt32LittleEndian(_rest[4..]);
            (Tree, IsDelete, IsBit) = (_rest[0], _rest[1] == DeleteOperation, _rest[1] is SetBitOperation or ClearBitOperation);
            Key = _rest.Slice(EditHeaderBytes, keyBytes);
            Value = _rest.Slice(EditHeaderBytes + keyBytes, valueBytes);
            Change = _rest[1] switch
            {
                BeginOperation => ContentChange.Begin, TakeOperation => ContentChange.Take, DropOperation => ContentChange.Drop, _ => ContentChange.None,
            };
            if (Change != ContentChange.None) Content = BinaryPrimitives.ReadUInt32BigEndian(Key);
            if (IsBit) Bit = (BinaryPrimitives.ReadInt32LittleEndian(Value), _rest[1] == SetBitOperation);
            _rest = _rest[(EditHeaderBytes + keyBytes + valueBytes)..];
            return true;
        }
    }
}

/// <summary>What an edit does to a content as a whole.</summary>
internal enum ContentChange
{
    /// <summary>Nothing: it is of a tree or a slot.</summary>
    None,

    /// <summary>It is there from now on, with no record, beside the current one (<see cref="PagedFile.New"/>).</summary>
    Begin,

    /// <summary>It is the current one from now on, and the one before it is dropped.</summary>
    Take,

    /// <summary>It is dropped.</summary>
    Drop,
}
