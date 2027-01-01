// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// A typed-native INDEXED-organization file connector (ISO/IEC 1989:2023 §2023:9.1.7.4): records identified by a unique
/// prime record key plus optional ALTERNATE record keys (each a byte range of the record's character image,
/// §2023:12.4.5.12/§2023:12.4.5.6).
/// <para>The records live in the keyed store engine:
/// the prime tree (the prime key's channel bytes → the record's frame) and one composite
/// tree per alternate key ((the key's bytes, the record's release ordinal under it) → the prime key), each under the key
/// order its collating sequence selects (<see cref="IndexedKeyOrders"/>), in <see cref="IndexedStore"/>. A record is n +
/// 1 entries; every statement that changes one is one record of the file's statement log, so a READ by key
/// is a seek, READ NEXT a cursor step and START a seek under the partial key, with no per-call sort or whole-file scan.
/// The statuses and their order are this connector's (docs/conformance DOC-A.1-104).</para>
/// <para>The duplicate order is each key's release ordinal (§2023:14.9.30.4 GR26, §2023:14.9.51.4 GR40, §2023:14.9.35.4 GR24):
/// a WRITE mints one ordinal from the file's release mint and stamps it under every key; a REWRITE
/// re-stamps only the keys it changed, each moved to the end of its duplicate set by a fresh ordinal; the ordinal is the
/// trailing part of the alternate tree's entry key, so a tree's order is its duplicate order and nothing is ever
/// renumbered.</para>
/// <para>The file position indicator is a key value and nothing else. §2023:14.9.41.4 GR17e.1
/// ("The file position indicator is set to the value of the key of reference in the first logical record whose key
/// satisfies the comparison") and §2023:14.9.30.4 GR21g/GR32 say the same of a READ. The standard never puts a
/// duplicate POSITION in it, which is why §2023:14.9.30.4 GR21 rules e) and f) have to name "the record that was made
/// available by that prior READ statement" instead of consulting it. This connector models exactly that: the FPI
/// (<c>_fpiKey</c>) is the key value, and the prior READ's position within its set of duplicates
/// (<c>_readOrdinal</c>) is separate state consulted only under rules e)/f). Modelling the FPI as the pair
/// (key, ordinal) would make a START into a duplicate set resume at the wrong end and lose the rest of the set.
/// Positions are held as VALUES, not record references, so they survive an interleaved REWRITE/DELETE of the
/// current record (§2023:14.9.10.4 GR9) and another run unit's change: every sequential READ is a fresh seek from them.</para>
/// </summary>
internal sealed class IndexedConnector : KeyedConnector
{
    /// <summary>The prime key's byte windows, in order (<see cref="KeySegment"/>; one for data-name-1, one per
    /// data-name-2 of the SOURCE phrase), and their total width: the key's length.</summary>
    private readonly KeySegment[] _prime;
    private readonly int _primeLen;
    private readonly CobolCollation? _primeCollation;   // §2023:12.4.5.7 prime-key collating sequence as declared (the CobolCollation carrier); null = native ordinal
    /// <summary>Whether the prime key's declared sequence is a national one (§2023:12.4.5.7.4 GR3 and GR6): it compares the key's
    /// two-byte national positions. False beside a null sequence, whose order is the bytes' own for either class.</summary>
    private readonly bool _primeNational;
    private readonly List<(KeySegment[] Segments, int Len, bool Dups, CobolCollation? Collation, bool National, string? Suppress)> _alts = [];
    /// <summary>The key sequences in effect for the current OPEN (index 0 the prime key, 1.. the alternates) each the
    /// declared sequence's <see cref="CobolCollation.KeyOrderSnapshot"/> taken by <see cref="FreezeOpenSequences"/>. Every key
    /// comparison and the declared attributes read these (<see cref="SequenceOf"/>), never the declared carriers: a
    /// declared current-locale sequence (<see cref="LocaleCollation.Current"/>) resolves the run unit's locale at each
    /// use, and a SET LOCALE between two statements on the open file would otherwise reorder the keys it holds.</summary>
    private CobolCollation?[] _openSequences = [];
    /// <summary>True when any key's position varies with the record (<see cref="KeyOf"/>): such a key is located
    /// in the record as written (its length is what places it) so no key is ever sliced from a record image
    /// padded or truncated to the area width (<see cref="AreaKey"/>, and the WRITE / REWRITE key image).</summary>
    private bool _layoutKeys;

    /// <summary>The attached per-physical-file store: every connector over one host path drives one set
    /// of trees and one release mint. A placeholder until OPEN attaches (and after CLOSE detaches).</summary>
    private IndexedStore _st = new();

    /// <summary>The records this connector sees.</summary>
    private IndexedRecords Records => _st.Records(CommitControlled);

    /// <summary>The key orders of this connector's trees and each alternate key's SUPPRESS WHEN value as channel bytes:
    /// chosen at every OPEN, once the file's CODE-SET is known.</summary>
    private IndexedKeyOrders _orders = null!;
    private byte[]?[] _suppress = [];

    /// <summary>The key-index spelling of the prime record KEY: <c>_alts</c> is indexed from 0, so the prime key
    /// is the one index below it, the same value as <see cref="PrimeKey"/>, the prime tree's.
    /// Every key-index parameter on this connector reads it, and it is what §2023:14.9.27.4 GR14 and §2023:14.9.41.4 GR18/GR19
    /// mean by "the prime record key" / "the primary key".</summary>
    private const int PrimeKey = IndexedStore.PrimeKey;

    private int _refKey = PrimeKey;      // key of reference: PrimeKey, or i = i-th alternate (§2023:14.9.30.4 GR30/GR31)
    private byte[] _fpiKey = [];         // The file position indicator: a key value (§2023:14.9.41.4 GR17e.1; §2023:9.1.11)
    private ulong _readOrdinal;          // Not the FPI: the prior READ's record's release ordinal under the key of
                                         // reference, §2023:14.9.30.4 GR21 e)/f)'s "the record that was made available
                                         // by that prior READ statement" and its "logical position within the set
                                         // of duplicates". Meaningful only while _positioner is 'R'.
    private char _positioner = 'O';      // 'O' OPEN / 'S' START / 'R' READ: selects GR21 rule d) vs. e)/f)
    private byte[]? _lastWrittenPrime;   // sequential-access ascending check (§2023:14.9.51.4 GR38; EXTEND seeds highest)
    private byte[]? _lastReadPrime;      // sequential-access REWRITE/DELETE target (§2023:14.9.35.4 GR22 / §2023:14.9.10.4 GR2)
    private byte[]? _lastWrittenPrimeId; // the record released by the last successful Write (§2023:14.9.51.4 GR11)

    // ── Record-lock identity (ISO §2023:9.1.16): an indexed record's identity is its prime record key ────────────

    /// <inheritdoc/>
    public override string LastReadRecordId => Identity(_lastReadPrime);

    /// <inheritdoc/>  (sequential access targets the last-read record, §2023:14.9.35.4 GR22 / §2023:14.9.10.4 GR2;
    /// random/dynamic the record whose prime key is the record area's key slice, §2023:14.9.35.4 GR23 /
    /// §2023:14.9.10.4 GR3, the ACCESS MODE alone selects the target, see <see cref="KeyedConnector"/>)
    protected override string MutationTargetRecordIdCore(string recordImage, RecordExtents? recordExtents)
    {
        if (Access == FileAccessMode.Sequential) return SequentialMutationTarget;
        string named = AreaKey(recordImage, recordExtents, PrimeKey);
        // The record's lock identity is the spelling its prime tree holds (§2023:12.4.5.12.4 GR1: key equality is the file's
        // collating sequence's, so the key a statement names the record by may be another image of the same key), the one
        // a READ locked it under (FindRandom); no record by that key (or a torn page, which the statement's own body then
        // answers '30') names the record by the statement's own image.
        return KeyBytes(named) is { } key && Records.Get(key, out var stored, out _) == StoreStatus.Ok && stored is not null
            ? Identity(stored)
            : named;
    }

    /// <inheritdoc/>
    public override string LastWrittenRecordId => Identity(_lastWrittenPrimeId);

    // RECORD IS VARYING: each record's frame carries its exact length; key slices pad on demand (KeyOf), so a varying
    // record persists at its written length (§2023:13.18.43.4 GR13) and reports it on READ (GR15). Out-of-bounds
    // WRITE/REWRITE is the GR14/§2023:14.9.35.4 GR20 '44'.

    /// <param name="hostPath">The path of the physical file.</param>
    /// <param name="recordWidth">The size of the record area, in bytes.</param>
    /// <param name="access">The ACCESS MODE of the file.</param>
    /// <param name="primeKey">The prime record key's byte windows in order (§2023:12.4.5.12): one for data-name-1, one per
    /// data-name-2 of the SOURCE phrase (GR2), each with its record type's layout when a variable-length member
    /// precedes it.</param>
    /// <param name="varyMin">The fewest bytes of a record, or -1 for a file of fixed-length records.</param>
    /// <param name="varyMax">The most bytes of a record, or -1 for a file of fixed-length records.</param>
    /// <param name="primeCollation">The collating sequence of the prime key, or null for the native one.</param>
    /// <param name="primeNational">Whether <paramref name="primeCollation"/> is a national sequence, declared for a key of
    /// class national (§2023:12.4.5.7.4 GR3 and GR6).</param>
    public IndexedConnector(string hostPath, int recordWidth, FileAccessMode access, KeySegment[] primeKey,
        int varyMin = -1, int varyMax = -1, CobolCollation? primeCollation = null, bool primeNational = false)
        : base(hostPath, recordWidth, access, varyMin, varyMax)
    {
        _prime = CheckedKey(primeKey);
        _primeLen = WidthOf(_prime);
        _primeCollation = primeCollation;
        _primeNational = primeCollation is not null && primeNational;
        _layoutKeys = _prime.Any(s => s.Layout is not null);
    }

    /// <summary>Register one ALTERNATE RECORD KEY's byte windows and WITH DUPLICATES phrase (§2023:12.4.5.6), with its
    /// optional §2023:12.4.5.7 collating sequence (null = native ordinal; <paramref name="national"/> when it is a national one,
    /// declared for a key of class national) and §2023:12.4.5.6.4 GR6 SUPPRESS WHEN value (null = no suppression). <paramref name="key"/> is shaped as the prime key's is (one segment per
    /// data-name-2 of the SOURCE phrase, §2023:12.4.5.6.4 GR2).</summary>
    public void AddAlternateKey(KeySegment[] key, bool duplicates, CobolCollation? collation = null, bool national = false, string? suppress = null)
    {
        var segments = CheckedKey(key);
        _alts.Add((segments, WidthOf(segments), duplicates, collation, collation is not null && national, suppress));
        _layoutKeys |= segments.Any(s => s.Layout is not null);
    }

    /// <summary>A key has at least one window (the general formats print data-name-1, or one or more data-name-2),
    /// so an empty one is a generation defect and fails loudly here rather than as a zero-length key that every
    /// record would duplicate.</summary>
    private static KeySegment[] CheckedKey(KeySegment[] key) =>
        key is { Length: > 0 } ? key : throw new ArgumentException("a record key has at least one segment", nameof(key));

    private static int WidthOf(KeySegment[] key)
    {
        int width = 0;
        foreach (var s in key) width += s.Length;
        return width;
    }

    /// <inheritdoc/>
    protected override string DeclaredOrganization => FixedFileAttributes.Indexed;

    /// <summary>§2023:14.9.6.4 GR2d: <i>"A file with organization other than sequential, that resides on a mass
    /// storage device."</i> The category is settled by the ORGANIZATION alone, so it needs no medium
    /// determination.</summary>
    public override PhysicalFileCategory Category => PhysicalFileCategory.NonSequential;

    /// <inheritdoc/>
    /// <remarks>§2023:9.1.6 names the prime record key, the alternate record keys, the SUPPRESS WHEN attribute and
    /// "the collating sequence of the keys for indexed files" as fixed attributes of the physical file: the
    /// index structure this connector builds is exactly those. Index 0 is the prime key; the alternates follow in
    /// declaration order, which is the order their key numbers are assigned in, and §2023:12.4.5.6.4 GR6's key suppression
    /// value is an ALTERNATE key's attribute only.
    /// <para>For indexed files this is not only implementor latitude. §2023:12.4.5.12.4 GR3: "The data description
    /// of data-name-1 or data-name-2 as well as their relative location within a record shall be the same as
    /// that used when the file was created", and §2023:12.4.5.6.4 GR3 says the same of every alternate key AND that
    /// "The number of alternate record keys for the file shall also be the same as that used when the physical
    /// file was created". Those are normative requirements with no consequence stated where they are written;
    /// §2023:14.9.27.4 GR10's file attribute conflict condition is the mechanism that detects a violation, so
    /// putting the key descriptors in the validated set is what gives those two rules an effect.</para>
    /// <para>The recorded descriptor is the key's byte window plus its collating sequence, and that is the whole
    /// of "the data description … as well as their relative location" this implementation can act on:
    /// §2023:12.4.5.12.3 SR2 confines a record key to category alphanumeric or category national,
    /// §2023:12.4.5.12.4 GR1 makes key equality a
    /// relation condition under the file's collating sequence (recorded, with the class of a declared one, via
    /// <see cref="FixedFileAttributes.Fingerprint"/>), and both native sequences are one code-unit ordinal over
    /// the UTF-16 substrate (docs/conformance DOC-A.1-33/188), so two descriptions with the same window and the
    /// same sequence order every key value identically, whatever their category.</para></remarks>
    protected override IReadOnlyList<FixedFileAttributes.KeyDescriptor> DeclaredKeys
    {
        get
        {
            var keys = new List<FixedFileAttributes.KeyDescriptor>(_alts.Count + 1)
            {
                new(Windows(_prime), false, null, FixedFileAttributes.Fingerprint(SequenceOf(PrimeKey), _primeNational)),
            };
            for (int i = 0; i < _alts.Count; i++)
            {
                var (segments, _, dups, _, national, suppress) = _alts[i];
                keys.Add(new(Windows(segments), dups, suppress, FixedFileAttributes.Fingerprint(SequenceOf(i), national)));
            }
            return keys;
            // The recorded descriptor is each window's offset and length; a layout is how a record is READ, not
            // an attribute of the physical file.
            static KeySegment[] Windows(KeySegment[] key) => [.. key.Select(s => s with { Layout = null })];
        }
    }

    /// <inheritdoc/>
    /// <remarks>The format bounds a key by its leaf (docs/conformance DOC-A.1-129): a key's channel bytes
    /// are one per character position, and a tree key holds at most <see cref="BTree.MaxKeyBytes"/> bytes (the
    /// prime key's whole, an alternate key's with its 8-byte release ordinal after it) so a declaration with a longer key
    /// is one the physical format cannot hold, and the OPEN refuses it before any file is touched.
    /// <para>Under commit control the prime key is also a HOLDINGS key after its kind byte
    /// (<see cref="TransactionKeys.MaxIdentityBytes"/>), so one byte less fits.</para></remarks>
    private protected override bool FormatHolds() =>
        base.FormatHolds()
        && _primeLen <= (CommitControlled ? TransactionKeys.MaxIdentityBytes : BTree.MaxKeyBytes)
        && _alts.All(a => a.Len <= BTree.MaxKeyBytes - CompositeKeyOrder.OrdinalBytes);

    // ── The engine ─────────────────────────────────────

    /// <summary>The collating sequence key <paramref name="keyIndex"/> (&lt; 0, <see cref="PrimeKey"/>: the prime key)
    /// is ordered by for the current OPEN; null = native ordinal. Before the first OPEN, the declared one.</summary>
    private CobolCollation? SequenceOf(int keyIndex)
    {
        int slot = keyIndex < 0 ? 0 : keyIndex + 1;
        if (slot < _openSequences.Length) return _openSequences[slot];
        return keyIndex < 0 ? _primeCollation : _alts[keyIndex].Collation;
    }

    /// <inheritdoc/>
    private protected override void FreezeOpenSequences()
    {
        var sequences = new CobolCollation?[_alts.Count + 1];
        sequences[0] = _primeCollation?.KeyOrderSnapshot();
        for (int i = 0; i < _alts.Count; i++) sequences[i + 1] = _alts[i].Collation?.KeyOrderSnapshot();
        _openSequences = sequences;
    }

    /// <inheritdoc/>
    private protected override void RequireOpenSequences()
    {
        foreach (var sequence in _openSequences) sequence?.Require();
    }

    /// <summary>The locale condition of a statement's own KEY, asked once, before the file is searched by it (ISO
    /// §2023:8.8.4.2.11: <i>"If the locale does not define a collating sequence for all characters of the operands, the
    /// EC-LOCALE-INCOMPATIBLE exception condition is set to exist"</i>; the comparison of record keys is a relation
    /// condition's, §2023:12.4.5.12.4 GR1). With the checking enabled the statement is unsuccessful: '9A' with the condition's
    /// name, the file unchanged; null when the sequence orders the key, or when the checking is off (the engine's order
    /// then stands, determination L6). Changes no position: a READ or START goes through <see cref="ReadKeyUnordered"/>.</summary>
    private string? KeyUnordered(int keyIndex, ReadOnlySpan<byte> key)
    {
        if (OrderOf(keyIndex) is not WeightedKeyOrder order) return null;
        try { order.RequireOrdered(key); }
        catch (Exceptions.CobolFatalException e) when (IsKeySequenceCondition(e)) { return SetIoCondition(FileStatusCode.KeyOutsideLocaleSequence, e.EcName); }
        return null;
    }

    /// <summary><see cref="KeyUnordered"/> of a READ or START, which leaves no valid record position (§2023:14.9.30.4 GR18,
    /// §2023:14.9.41.4 GR7).</summary>
    private string? ReadKeyUnordered(int keyIndex, ReadOnlySpan<byte> key)
    {
        if (KeyUnordered(keyIndex, key) is not { } refused) return null;
        InvalidateFilePosition();
        return refused;
    }

    /// <inheritdoc/>
    private protected override KeyedStore AttachedStore => _st;

    /// <inheritdoc/>
    private protected override KeyedStore AttachStore(bool create) =>
        _st = SharedStores is { } table
            ? create ? table.AttachCreated(StorePath, HandleIdentity, new IndexedStore()) : table.Attach<IndexedStore>(StorePath, HandleIdentity)
            : new IndexedStore();

    /// <inheritdoc/>
    private protected override KeyedStore NewStore() => new IndexedStore();

    /// <inheritdoc/>
    private protected override void AttachCreated(KeyedStore created) =>
        _st = SharedStores is { } table ? table.AttachCreated(StorePath, HandleIdentity, (IndexedStore)created) : (IndexedStore)created;

    /// <inheritdoc/>
    private protected override void ForgetStore() => _st = new IndexedStore();

    /// <inheritdoc/>
    private protected override bool InheritStore(KeyedStore store)
    {
        if (store is not IndexedStore indexed) return false;
        _st = indexed;
        return true;
    }

    /// <inheritdoc/>
    /// <remarks>Independent of the store the connector is attached to: the trees it restores are given the file's frame slots by
    /// the file they restore (<see cref="IndexedStore.Restoring"/>), because a CLOSE under commit control hands this factory to the
    /// state it keeps (<c>KeptFile.Restoring</c>), and a ROLLBACK of that state runs after the connector has been displaced or
    /// associated with another file.</remarks>
    private protected override RestoreRecord Restoring => _restoring ??= IndexedStore.Restoring(AlternateEntries);

    private RestoreRecord? _restoring;

    /// <inheritdoc/>
    private protected override StoreOrders Orders => new(_orders.Prime, _orders.Trees, new HoldingsKeyOrder(_orders.Prime, _orders.Alternates));

    /// <inheritdoc/>
    private protected override byte[]? IdentityOf(string recordId) => recordId.Length == 0 ? null : KeyBytes(recordId);

    /// <summary>Every alternate tree entry a record's frame has, the key value under each alternate key (suppression
    /// applied, §2023:12.4.5.6.4 GR6) composed with the record's release ordinal under that key: what a DELETE removes and what
    /// a ROLLBACK rebuilds from a before-image's ordinal vector. Null for a frame this writer cannot have
    /// produced (a torn page, '30'). <paramref name="frameSlots"/> is the number of release ordinals the file's frames carry
    /// (<see cref="IndexedRecords.FrameSlots"/>).</summary>
    private IReadOnlyList<(int Key, byte[] Entry)>? AlternateEntries(int frameSlots, byte[] frame)
    {
        if (Decoded(frameSlots, frame) is not { } record) return null;
        var entries = new List<(int Key, byte[] Entry)>(_alts.Count);
        for (int i = 0; i < _alts.Count; i++)
            if (AlternateValue(record.Image, record.Extents, i) is { } value)
                entries.Add((i, CompositeKeyOrder.Compose(value, OrdinalOf(record, i))));
        return entries;
    }

    /// <summary>The HOLDINGS key of a unique alternate key's value: a key declared WITH DUPLICATES
    /// needs no holding, so null for one.</summary>
    private byte[]? UniqueValueHolding(int keyIndex, byte[]? value) =>
        value is null || _alts[keyIndex].Dups ? null : TransactionKeys.Value(keyIndex, value);

    /// <summary>The key's channel bytes: the bytes its tree compares: one per character position, the
    /// file's CODE-SET conversion applied, as the frame payload carries them. Null for a value holding a character with no
    /// byte image, which no stored key can carry (a WRITE refused it with '91').</summary>
    private byte[]? KeyBytes(string native) =>
        RecordHasCharacterWithoutByteImage(native) ? null
        : FileCharacterSet.Medium.GetBytes(FileCharacterSet.ToChannel(native, CodeSet));

    /// <summary>The §2023:9.1.16 lock identity of a record: its prime key in the native character set (null: none).</summary>
    private string Identity(byte[]? prime)
    {
        if (prime is null) return "";
        if (!ReferenceEquals(prime, _identified))
            (_identified, _identity) = (prime, FileCharacterSet.FromChannel(FileCharacterSet.Medium.GetString(prime), CodeSet));
        return _identity;
    }

    /// <summary>The prime key <see cref="Identity"/> answered last, and its answer: one statement asks several times for the record it reads.</summary>
    private byte[]? _identified;
    private string _identity = "";

    /// <summary>The order of key <paramref name="keyIndex"/>'s values (not its tree's entries: an alternate tree's
    /// composite order adds the ordinal).</summary>
    private IKeyOrder OrderOf(int keyIndex) => keyIndex < 0 ? _orders.Prime : _orders.Alternates[keyIndex];

    /// <summary>The key order a key's collating sequence selects: ordinal bytes for the native sequence over
    /// the native character set, weighted (decode, then the sequence, §2023:12.4.5.7.4) for a declared sequence or a CODE-SET
    /// conversion, whose channel byte order is the coded set's. <paramref name="keyLength"/> is the key's length in
    /// bytes, the record key a START's partial key is a prefix of (§2023:14.9.41.4 GR14); <paramref name="national"/> says
    /// the sequence is a national one, over the key's two-byte positions.</summary>
    private IKeyOrder KeyOrder(CobolCollation? collation, int keyLength, bool national) =>
        collation is null && CodeSet is null ? KeyOrders.Ordinal : new WeightedKeyOrder(CodeSet, collation, keyLength, national);

    // ── OPEN (ISO §2023:14.9.27; the arms are KeyedConnector.OpenCore's) ─────────────────────────────────────────────

    /// <inheritdoc/>
    /// <remarks>§2023:14.9.27.4 GR14: the prime key becomes the key of reference and the file position indicator is set to
    /// the lowest collating position; the key orders are chosen here, once the file's CODE-SET is known.</remarks>
    private protected override void ResetPosition()
    {
        _refKey = PrimeKey;
        _fpiKey = []; _readOrdinal = 0; _positioner = 'O';
        _lastWrittenPrime = null;
        _lastReadPrime = null;
        _lastWrittenPrimeId = null;
        var alternates = _alts.Select((a, i) => KeyOrder(SequenceOf(i), a.Len, a.National)).ToArray();
        _orders = new IndexedKeyOrders(KeyOrder(SequenceOf(PrimeKey), _primeLen, _primeNational), alternates,
            [.. alternates.Select(order => (IKeyOrder)new CompositeKeyOrder(order))]);
        _suppress = [.. _alts.Select(a => a.Suppress is { } value ? KeyBytes(value) : null)];
    }

    /// <inheritdoc/>
    /// <remarks>§2023:14.9.27.4 GR15: EXTEND positions after the highest prime key, which seeds the GR38 ascending-sequence
    /// check, the prime tree's last key.</remarks>
    private protected override string? Opened(FileOpenMode mode)
    {
        if (mode is not FileOpenMode.Extend) return null;
        if (Records.Edge(PrimeKey, last: true, out var cursor) != StoreStatus.Ok) return FileStatusCode.PermanentError;
        if (cursor is { HasCurrent: true }) _lastWrittenPrime = cursor.Key;   // §2023:14.9.51.4 GR38: highest existing
        return null;
    }

    /// <summary>The key of reference, the file position indicator (the key value, its validity, where in its set of duplicates the
    /// prior READ stood and which statement set it) and the highest prime key released since the OPEN
    /// (<see cref="OrganizationState"/>). A key value is never written in place, so the arrays are shared.</summary>
    private sealed record SavedState(int KeyOfReference, byte[] KeyValue, bool Valid, ulong ReadOrdinal, char Positioner, byte[]? LastWrittenPrime)
        : OrganizationState;

    /// <inheritdoc/>
    private protected override OrganizationState SaveOrganizationState() =>
        new SavedState(_refKey, _fpiKey, FpiValid, _readOrdinal, _positioner, _lastWrittenPrime);

    /// <inheritdoc/>
    private protected override void RestoreOrganizationState(OrganizationState state)
    {
        var saved = (SavedState)state;
        (_refKey, _fpiKey, FpiValid, _readOrdinal, _positioner) =
            (saved.KeyOfReference, saved.KeyValue, saved.Valid, saved.ReadOrdinal, saved.Positioner);
        RestoreWriteAnchor(state);
    }

    /// <inheritdoc/>
    private protected override void RestoreWriteAnchor(OrganizationState state) => _lastWrittenPrime = ((SavedState)state).LastWrittenPrime;

    // ── The record an entry names ───────────────────────────────────────────────────────────────────────────────

    /// <summary>One record a tree entry names: its prime key, its frame (decoded), the key of reference's value in it and
    /// its release ordinal under that key.</summary>
    private readonly record struct Found(byte[] Prime, StoredFrame Record, byte[] KeyPart, ulong Ordinal);

    /// <summary>The record a frame value holds, its image normalized as the WRITE stored it: a varying file's frames keep
    /// their exact stored lengths (§2023:13.18.43.4 GR15 reports them on READ), fixed frames normalize to the record width; null
    /// for a value this writer cannot have produced (the torn page it is, '30').</summary>
    private StoredFrame? Decoded(byte[] frame) => Decoded(Records.FrameSlots, frame);

    /// <summary><see cref="Decoded(byte[])"/> for a frame of a file whose frames carry <paramref name="frameSlots"/> ordinals.</summary>
    private StoredFrame? Decoded(int frameSlots, byte[] frame) =>
        RecordFraming.DecodeFrame(frame, frameSlots, CodeSet) is not { } stored ? null
        : Area.IsVarying ? stored
        : stored with { Image = Area.Fit(stored.Image), Extents = null };   // a fitted fixed record is not the image a table describes

    /// <summary>A record's release ordinal under <paramref name="keyIndex"/> (slot 0 the prime key's; a slot past the
    /// frame's, a key the file does not record, under the <c>WISEOWL_COBOL_KEYCHECK</c> opt-out, reads 0).</summary>
    private static ulong OrdinalOf(StoredFrame record, int keyIndex)
    {
        int slot = keyIndex + 1;
        return record.Ordinals is { } o && (uint)slot < (uint)o.Length ? (ulong)o[slot] : 0;
    }

    /// <summary>The record the cursor's entry names, or the next one in <paramref name="forward"/>'s direction, as long as its key begins with
    /// <paramref name="equalTo"/> (null: whatever it is). A prime tree entry is the record. An alternate tree entry names it by its
    /// prime key, and is the record's only when the record still carries the entry's ordinal under that key, always, but
    /// under the <c>WISEOWL_COBOL_KEYCHECK</c> opt-out, where a connector whose description omits a key the file records does
    /// not maintain that key's tree (IndexedStore): such an entry is not an access path to any record and is passed
    /// over. Null when the walk runs out.</summary>
    private StoreStatus Resolve(BTreeCursor cursor, int keyIndex, bool forward, byte[]? equalTo, out Found? found) =>
        Resolve(Records, cursor, keyIndex, forward, equalTo, out found);

    private StoreStatus Resolve(IndexedRecords records, BTreeCursor cursor, int keyIndex, bool forward, byte[]? equalTo, out Found? found)
    {
        found = null;
        while (cursor.HasCurrent)
        {
            byte[] entry = cursor.Key;
            byte[] keyPart = keyIndex < 0 ? entry : IndexedStore.Split(entry).KeyPart;
            if (equalTo is not null && OrderOf(keyIndex).ComparePrefix(keyPart, equalTo) != 0) return StoreStatus.Ok;
            var status = cursor.ReadValue(out var value);
            if (status != StoreStatus.Ok) return status;
            byte[] prime = keyIndex < 0 ? entry : value;
            byte[]? frame = value;
            if (keyIndex >= 0 && (status = records.Get(prime, out frame)) != StoreStatus.Ok) return status;
            if (frame is not null)
            {
                if (Decoded(frame) is not { } record) return StoreStatus.PermanentError;
                ulong ordinal = keyIndex < 0 ? OrdinalOf(record, PrimeKey) : IndexedStore.Split(entry).Ordinal;
                if (keyIndex < 0 || OrdinalOf(record, keyIndex) == ordinal)
                {
                    found = new Found(prime, record, keyPart, ordinal);
                    return StoreStatus.Ok;
                }
            }
            if ((status = forward ? cursor.Next() : cursor.Previous()) != StoreStatus.Ok) return status;
        }
        return StoreStatus.Ok;
    }

    // ── READ (ISO §2023:14.9.30) ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>Sequential <c>READ [NEXT]</c> in (key-of-reference value, that key's release ordinal) order
    /// (§2023:14.9.30.4 GR21 indexed rules d-g; GR26, duplicates in release order). Sets '02' when the key of
    /// reference is an alternate and the following record duplicates the key just read (GR27a).</summary>
    public string ReadNext(out string image) => ReadSequential(out image, previous: false);

    /// <summary>Sequential <c>READ PREVIOUS</c> (COBOL-2002+; compiler-gated), the same walk in reverse
    /// (§2023:14.9.30.4 GR21 d-g apply symmetrically, and GR26 makes a duplicate set's reverse order the reverse of
    /// its release order; this connector orders both directions identically). Immediately after OPEN → at end at 2023; at 2002/2014 the first record
    /// whose key is less than or equal to the OPEN's lowest-ordinal position, which only a key of that lowest value
    /// is (<see cref="DialectBehavior.IndexedReadPreviousAfterOpenAtEnd"/>).</summary>
    public string ReadPrevious(out string image) => ReadSequential(out image, previous: true);

    /// <summary>ISO §2023:14.9.30.4 GR21's "When the file is an indexed file" selection, rules d)/e)/f) over the key of
    /// reference's tree, one seek from the position held as values: the record to be made available (null is rule d) 3/e)
    /// 3/f) 3's at-end condition).
    /// <para>Selection only: it commits nothing. Keeping it apart from the read is what lets
    /// <see cref="PeekSequentialRecordId"/> answer GR9's "the record identified for access" BEFORE the file
    /// position indicator and the duplicate-set ordinal move, without a second copy of these rules.</para>
    /// </summary>
    private StoreStatus SelectSequentialRecord(bool previous, out Selection? selected)
    {
        selected = null;
        // Which rule governs this walk is decided by the previous operation, not by a stored position.
        // §2023:14.9.30.4 GR21 rule d) applies when the previous operation was an OPEN or a START:
        // the FPI then holds a KEY VALUE and nothing else (§2023:14.9.41.4 GR17e.1), so the comparison is on the
        // key alone and a duplicate set is entered at the end §2023:14.9.30.4 GR26 names for the direction,
        // first-released going forward, last-released going backward: a seek on the KEY part of the entries. Rules
        // e)/f) apply when it was a READ: only then is there a "record that was made available by that prior READ
        // statement" whose "logical position within the set of duplicates" the walk resumes strictly after (or
        // before): a seek on the whole entry, the key and its ordinal.
        // §2023:14.9.30.4 GR21d 3, "If no such record is found or PREVIOUS is specified and the previous
        // operation on the file was an OPEN statement, the at end condition exists". That sentence is the 2023
        // rule, and Annex E.2 item 22 is the informative record that 2023 amended it ("READ PREVIOUS statement
        // following an OPEN statement. Ensure that an at end condition occurs"). At 2002 and 2014 the
        // after-OPEN PREVIOUS is the ordinary comparison (§2002:14.8.29.3 GR18c.2 / §2014:14.9.29.3 GR19c.2):
        // "the first existing record in the physical file whose record number or key value is less than or equal to
        // the file position indicator", and OPEN set that indicator to "the characters that have the lowest ordinal
        // position in the collating sequence associated with the file" (§2002:14.8.26.3 GR12, §2014:14.9.26.3 GR12). Only a record whose
        // key is that lowest value qualifies, so the usual answer is at end (the standard's own NOTE: "normally get
        // an at end condition for indexed"); 2023 makes it unconditional. The edition is the compiling program's,
        // baked on the connector at registration.
        bool afterOpenPrevious = previous && _positioner == 'O';
        if (afterOpenPrevious && DialectBehaviors.IsActive(DialectBehavior.IndexedReadPreviousAfterOpenAtEnd, Edition))
            return StoreStatus.Ok;
        bool composite = _refKey >= 0;
        bool forward = !previous;
        StoreStatus status;
        BTreeCursor? cursor;
        if (_positioner == 'O' && !previous)
            // §2023:14.9.27.4 GR14: OPEN INPUT/I-O positions the FPI at the lowest record in the key of reference's
            // collating sequence, so the first READ NEXT yields it. The tree's first entry is the lowest under its
            // order, whatever weight the sequence gives the pad SPACE.
            status = Records.Edge(_refKey, last: false, out cursor);
        else if (afterOpenPrevious)
        {
            // §2002:14.8.29.3 GR18c.2 with §2002:14.8.26.3 GR12: the FPI is the lowest-ordinal key, and PREVIOUS
            // selects the last record whose key is less than or equal to it. A value holding a character with no byte
            // image has no stored key to equal, so no record qualifies.
            if (LowestKey() is not { } lowest) return StoreStatus.Ok;
            status = Records.Seek(_refKey, lowest, SeekRelation.LessOrEqual, prefix: false, out cursor);
        }
        else if (_positioner != 'R')
            status = Records.Seek(_refKey, _fpiKey, previous ? SeekRelation.LessOrEqual : SeekRelation.GreaterOrEqual,
                prefix: composite, out cursor);
        else
            status = Records.Seek(_refKey, composite ? CompositeKeyOrder.Compose(_fpiKey, _readOrdinal) : _fpiKey,
                previous ? SeekRelation.LessThan : SeekRelation.GreaterThan, prefix: false, out cursor);
        if (status != StoreStatus.Ok || cursor is null) return status;
        status = Resolve(cursor, _refKey, forward, null, out var found);
        // §2023:14.9.30.4 GR21e (§1985:IX.4.5.4 GR4d): a key without duplicates is compared by its value alone. The entry beyond the one the READ
        // stood on can have the same value: another record was given it since, and it is not beyond the value the indicator holds.
        if (_positioner == 'R' && composite && !_alts[_refKey].Dups)
            while (status == StoreStatus.Ok && found is { } same && OrderOf(_refKey).Compare(same.KeyPart, _fpiKey) == 0)
                if ((status = forward ? cursor.Next() : cursor.Previous()) == StoreStatus.Ok) status = Resolve(cursor, _refKey, forward, null, out found);
        if (status == StoreStatus.Ok && found is { } f) selected = new(f, cursor);
        return status;
    }

    /// <summary>§2023:14.9.30.4 GR27a's '02': whether the key of reference is an alternate key and the next record in the walk duplicates the key of
    /// <paramref name="selected"/>; the ordinal order makes "next" the next entry of the same key part.</summary>
    private StoreStatus DuplicateFollows(bool previous, Selection selected, out bool follows)
    {
        follows = false;
        if (_refKey < 0) return StoreStatus.Ok;
        var cursor = selected.Cursor!;
        var status = previous ? cursor.Previous() : cursor.Next();
        if (status != StoreStatus.Ok) return status;
        status = Resolve(cursor, _refKey, !previous, selected.Record.KeyPart, out var adjacent);
        follows = adjacent is not null;
        return status;
    }

    /// <summary>The record a READ makes available, and where the walk stands on it (null for a random READ of the prime key).</summary>
    private readonly record struct Selection(Found Record, BTreeCursor? Cursor);

    /// <summary>What the peek of the statement being executed selected. Its retrieval makes that record available without a second search: nobody changes the file between the two,
    /// unless the statement waits (<see cref="ForgetFound"/>).</summary>
    private Selection? _peeked;

    /// <inheritdoc/>
    internal override void ForgetFound()
    {
        base.ForgetFound();
        _peeked = null;
    }

    /// <summary>The key value an OPEN's file position indicator holds on an indexed file, "the characters that have the
    /// lowest ordinal position in the collating sequence associated with the file" (§2002:14.8.26.3 GR12;
    /// §2023:14.9.27.4 GR14), over the key of reference's length: the key sequence's LOW-VALUE character repeated
    /// (§2023:8.3.3.6.4 GR7), as the tree's channel bytes. Null when that character has no byte image.</summary>
    private byte[]? LowestKey()
    {
        var (length, national) = _refKey < 0 ? (_primeLen, _primeNational) : (_alts[_refKey].Len, _alts[_refKey].National);
        char low = SequenceOf(_refKey)?.LowValue ?? NativeCollatingSequence.LowValue;
        return KeyBytes(national ? NationalImage.Bytes(new string(low, length / NationalImage.BytesPerNational)) : new string(low, length));
    }

    /// <inheritdoc/>
    /// <remarks>The indexed organization's §2023:14.9.30.4 GR9 pre-read conflict target: the prime key of the record
    /// <see cref="SelectSequentialRecord"/> names, which is this organization's lock identity (§2023:9.1.16). The
    /// remaining precondition beyond <c>SequentialReadReachesRetrieval</c> is a valid file position indicator
    /// (a failed START leaves none, §2023:14.9.41.4 GR7). A torn page names no record; the READ itself then answers '30'.</remarks>
    public override string PeekSequentialRecordId(bool previous) =>
        SequentialReadReachesRetrieval && FpiValid
        && SelectSequentialRecord(previous, out _peeked) == StoreStatus.Ok && _peeked is { } peeked
            ? Identity(peeked.Record.Prime)
            : "";

    /// <inheritdoc/>
    /// <remarks>§2023:14.9.30.4 GR32's lookup, run without assigning the key of reference: GR10 d) requires it
    /// unchanged when the record operation conflict condition arises, and <see cref="ReadRandom"/> assigns
    /// <c>_refKey</c> as its first act.</remarks>
    public override string PeekRandomReadRecordId(int keyIndex, string recordImage, RecordExtents? recordExtents)
    {
        if (ReadOpenModeGuard() is not null || OptionalAbsent) return "";
        return FindRandom(keyIndex, KeyBytes(AreaKey(recordImage, recordExtents, keyIndex)), out _peeked) == StoreStatus.Ok
            && _peeked is { } peeked ? Identity(peeked.Record.Prime) : "";
    }

    /// <summary>ISO §2023:14.9.30.4 GR32's record identification for a random READ, the record whose key of reference equals
    /// <paramref name="value"/>, and among duplicate alternates <i>"the first record in a sequence of duplicates that was
    /// released to the operating environment"</i>: the first entry of the key's tree whose key part equals the value,
    /// because the smallest ordinal sorts first. §2023:12.4.5.6.4 GR6's SUPPRESS WHEN records have no entry. Selection
    /// only: it establishes no key of reference and moves no position.</summary>
    private StoreStatus FindRandom(int keyIndex, byte[]? value, out Selection? selected)
    {
        selected = null;
        if (value is null) return StoreStatus.Ok;
        if (keyIndex < 0)
        {
            var status = Records.Get(value, out var stored, out var frame);
            if (status != StoreStatus.Ok || frame is null) return status;
            if (Decoded(frame) is not { } record) return StoreStatus.PermanentError;
            // The record is named by the spelling its prime tree holds, never the one the READ asked for it by: this key is
            // the record's §2023:9.1.16 lock identity and its HOLDINGS identity (IndexedStore.Get).
            selected = new(new Found(stored!, record, stored!, OrdinalOf(record, PrimeKey)), Cursor: null);
            return StoreStatus.Ok;
        }
        var seek = Records.Seek(keyIndex, value, SeekRelation.Equal, prefix: true, out var cursor);
        if (seek != StoreStatus.Ok || cursor is null) return seek;
        var resolved = Resolve(cursor, keyIndex, forward: true, value, out var found);
        if (found is { } f) selected = new(f, cursor);
        return resolved;
    }

    private string ReadSequential(out string image, bool previous)
    {
        image = Area.BlankRecordArea();
        if (SequentialReadGuard() is { } pre) return Unsuccessful(pre);   // '47'/'46'/'10': FileConnector
        if (!FpiValid) return Unsuccessful(FileStatusCode.NoValidNextRecord);   // '46' §2023:9.1.13.7 6a (failed START)
        var selected = _peeked;
        if (selected is null && SelectSequentialRecord(previous, out selected) != StoreStatus.Ok)
            return Unsuccessful(FileStatusCode.PermanentError);              // a torn page: '30' §2023:9.1.13.6 GR1
        if (selected is not { Record: var found } selection) return Unsuccessful(FileStatusCode.AtEnd);   // §2023:14.9.30.4 GR24b
        if (DuplicateFollows(previous, selection, out bool duplicate) != StoreStatus.Ok)
            return Unsuccessful(FileStatusCode.PermanentError);              // decided before anything commits: '30', the position untouched
        _fpiKey = found.KeyPart;                                           // GR21 rule g: a KEY VALUE
        _readOrdinal = found.Ordinal;                                      // GR21 e)/f), where in its set of duplicates
        FpiValid = true; _positioner = 'R';
        _lastReadPrime = found.Prime;
        Area.NoteRecordRead(found.Record.Image, found.Record.Extents);   // §2023:13.18.43.4 GR15: the stored frame length
        image = Area.Fit(found.Record.Image);
        return ReadSucceeded(IndexedReadStatus(found.Record.Image.Length, duplicate));
    }

    /// <summary>Format-2 random READ (§2023:14.9.30.4 GR30-GR32): <paramref name="keyIndex"/> becomes the key of
    /// reference (persisting for subsequent dynamic sequential reads, GR30/GR31); the key VALUE is sliced from
    /// the record area image (<paramref name="keyedRecordImage"/>, GR32, the program stored it there). Among
    /// duplicate alternates the first released record is made available (GR32, the smallest release ordinal
    /// under that key); no record →
    /// invalid key '23'; an absent optional file → '23' (GR28).</summary>
    public string ReadRandom(int keyIndex, string keyedRecordImage, out string image, RecordExtents? areaExtents = null)
    {
        image = Area.BlankRecordArea();
        if (ReadOpenModeGuard() is { } notOpen) return Unsuccessful(notOpen);            // '47' §2023:14.9.30.4 GR2
        _refKey = keyIndex;                                                // GR30/GR31
        if (RandomReadAbsentOptionalGuard() is { } absent) return Unsuccessful(absent);  // '23' §2023:9.1.13.5 3) b)
        byte[]? value = KeyBytes(AreaKey(keyedRecordImage, areaExtents, keyIndex));
        if (value is not null && ReadKeyUnordered(keyIndex, value) is { } unordered) return unordered;   // '9A' §2023:8.8.4.2.11
        var selected = _peeked;
        if (selected is null && FindRandom(keyIndex, value, out selected) != StoreStatus.Ok)   // §2023:14.9.30.4 GR32 + §2023:12.4.5.6.4 GR6: the one copy
            return Unsuccessful(FileStatusCode.PermanentError);            // a torn page: '30' §2023:9.1.13.6 GR1
        if (selected is not { Record: var found }) return Unsuccessful(FileStatusCode.RecordNotFound);   // '23' GR32
        // §1985:IX.1.3.4 GRL2.1, '02' for any READ whose key of reference equals the same key in the next record, so a random
        // READ of an alternate key's duplicate set answers it at COBOL-85; from 2002 only the sequential READ does
        // (§2023:14.9.30.4 GR27, DialectBehavior.IndexedDuplicateKeyStatusSequentialOnly).
        // The look-ahead is selection, decided before anything commits, as DuplicateFollows is: a torn page under
        // it is the READ's '30' with the file position untouched, never a quiet '00'.
        bool duplicateFollows = false;
        if (keyIndex >= 0 && !DialectBehaviors.IsActive(DialectBehavior.IndexedDuplicateKeyStatusSequentialOnly, Edition)
            && NextRecordDuplicatesKey(keyIndex, found, out duplicateFollows) != StoreStatus.Ok)
            return Unsuccessful(FileStatusCode.PermanentError);            // a torn page: '30' §2023:9.1.13.6 GR1
        // GR32 sets the FPI "to the value in the key of reference", the key VALUE the program supplied; the
        // duplicate-set position of the record made available is separate state (GR21 e)/f)).
        _fpiKey = value!; _readOrdinal = found.Ordinal; FpiValid = true; _positioner = 'R';
        _lastReadPrime = found.Prime;
        Area.NoteRecordRead(found.Record.Image, found.Record.Extents);   // §2023:13.18.43.4 GR15: the stored frame length
        image = Area.Fit(found.Record.Image);
        return ReadSucceeded(IndexedReadStatus(found.Record.Image.Length, duplicateFollows));
    }

    /// <summary>The status of a successful indexed READ: '04' when the record's length is outside the reader's
    /// record size (§1985:IX.4.5.4 GR18, <see cref="RecordArea.RecordLengthConflicts"/>), else '02' when the next record
    /// duplicates the key of reference (§1985:IX.1.3.4 GRL2.1, §2023:14.9.30.4 GR27), else '00'. Determination: with both
    /// conditions true the one status is '04', the length conflict, which GR18 states as the READ's own outcome and which
    /// the delivered record's content depends on, while '02' only reports a neighbour (docs/conformance).</summary>
    private string IndexedReadStatus(int recordLength, bool duplicateFollows) =>
        Area.RecordLengthConflicts(recordLength) ? FileStatusCode.RecordLengthShortLong
        : duplicateFollows ? FileStatusCode.DuplicateAlternateKey : FileStatusCode.Success;

    /// <summary>Whether the record after <paramref name="found"/> in alternate key <paramref name="keyIndex"/>'s order (key
    /// part, then release ordinal, §2023:14.9.30.4 GR26) has an equal key part: a seek strictly past the entry, selection
    /// only. Serves the COBOL-85 random READ's '02' (§1985:IX.1.3.4 GRL2.1); the sequential READ reads the same fact
    /// through <see cref="DuplicateFollows"/>, from its own cursor.</summary>
    private StoreStatus NextRecordDuplicatesKey(int keyIndex, Found found, out bool duplicateFollows)
    {
        duplicateFollows = false;
        var status = Records.Seek(keyIndex, CompositeKeyOrder.Compose(found.KeyPart, found.Ordinal),
            SeekRelation.GreaterThan, prefix: false, out var cursor);
        if (status != StoreStatus.Ok || cursor is null) return status;
        status = Resolve(cursor, keyIndex, forward: true, found.KeyPart, out var adjacent);
        duplicateFollows = adjacent is not null;
        return status;
    }

    /// <summary><see cref="Duplicates"/> in the other content the record goes into (<see cref="IndexedStore.RecordsBeside(bool)"/>), for a key without duplicates.</summary>
    private StoreStatus IsTakenBeside(IndexedRecords? beside, int keyIndex, byte[] value, byte[]? self, out bool taken)
    {
        taken = false;
        return beside is { } records && !_alts[keyIndex].Dups ? Duplicates(records, keyIndex, value, self, out taken) : StoreStatus.Ok;
    }

    // ── WRITE / REWRITE / DELETE (ISO §2023:14.9.51 / §2023:14.9.35 / §2023:14.9.10) ───────────────────────────────────────

    /// <summary>Whether a record other than the one whose prime key is <paramref name="self"/> (null: any record) has
    /// <paramref name="value"/> under alternate key <paramref name="keyIndex"/>, the uniqueness test of §2023:14.9.51.4
    /// GR40/GR42 c) and §2023:14.9.35.4 GR25c, a seek on the key part (§2023:12.4.5.12.4 GR1: equality under the key's
    /// collating sequence). A key the file has no tree for has no access path to test.</summary>
    private StoreStatus Duplicates(IndexedRecords records, int keyIndex, byte[] value, byte[]? self, out bool exists)
    {
        exists = false;
        var status = records.Seek(keyIndex, value, SeekRelation.Equal, prefix: true, out var cursor);
        if (status != StoreStatus.Ok || cursor is null) return status;
        while (true)
        {
            if ((status = Resolve(records, cursor, keyIndex, forward: true, value, out var found))
                != StoreStatus.Ok || found is not { } f)
                return status;
            if (self is null || _orders.Prime.Compare(f.Prime, self) != 0) { exists = true; return StoreStatus.Ok; }
            if ((status = cursor.Next()) != StoreStatus.Ok) return status;
        }
    }

    /// <summary>Alternate key <paramref name="keyIndex"/>'s value in a record, as its tree's key part, or null when it is
    /// the key's SUPPRESS WHEN value, §2023:12.4.5.6.4 GR6: <i>"an alternate record key access path to a particular record
    /// shall not be provided when the value of data-name-1 or record-key-name-1 in that record is equal to literal-1"</i>,
    /// so the record has no entry in the key's tree and, under that key of reference, <i>"is not considered to exist"</i>
    /// (§2023:14.9.30.4 GR21c) for READ and START. The comparison is the §2023:14.9.51.4 GR35
    /// relation condition under this key's collating sequence; the registered value is already the key's own image (a
    /// figurative or ALL literal repeated to the key's size, a shorter literal space-extended, a national value in national
    /// spaces, <c>FileResolver.KeySuppressionOf</c>), because only the compiler knows the literal's form
    /// and the key's category. The prime key is never suppressible (GR6 scopes suppression to alternate keys).</summary>
    private byte[]? AlternateValue(string image, RecordExtents? extents, int keyIndex)
    {
        byte[] value = KeyBytes(KeyOf(image, extents, keyIndex))!;   // a stored or storable record has a byte image ('91')
        return _suppress[keyIndex] is { } suppress && _orders.Alternates[keyIndex].Compare(value, suppress) == 0 ? null : value;
    }

    /// <summary>A record's frame bytes under the file's ordinal slots (<see cref="IndexedRecords.FrameSlots"/>), the one
    /// codec (<see cref="RecordFraming.EncodeFrame"/>).</summary>
    private byte[] FrameOf(StoredFrame record, long[] ordinals) =>
        RecordFraming.EncodeFrame(record with { Ordinals = ordinals }, Records.FrameSlots, CodeSet);

    /// <summary>WRITE (§2023:14.9.51.4 GR34-GR42): sequential access requires strictly ascending prime keys ('21',
    /// GR38/GR42a); a duplicate prime key → '22' (GR36/GR42b); a duplicate no-DUPLICATES alternate → '22'
    /// (GR40/GR42c); a permitted duplicate alternate succeeds with '02' (§2023:9.1.13.2 2c). The released record takes
    /// the next release ordinal under every key at once, so sequential retrieval order is the actual write order
    /// (GR40). A record whose pages would take the store past the boundary of the physical file → '24' (GR42 d));
    /// a medium that refuses the statement's pages → '30' (§2023:9.1.13.6 GR1), the file as the previous statement
    /// left it. Open-mode legality per §2023:9.1.13.7 GR8.</summary>
    /// <param name="image">The image of the record area.</param>
    /// <param name="length">The record's length in bytes, or -1 for the image's own.</param>
    /// <param name="extents">The record's extent table when a variable-length group record is written
    /// (determination D-FRA (v)): stored with it, and what locates a key the record's
    /// variable-length members precede.</param>
    public string Write(string image, int length = -1, RecordExtents? extents = null)
    {
        var (originalImage, originalExtents) = (image, extents);
        // §2023:14.9.51.4 GR38 "If the access mode of the write file connector is sequential, records shall be
        // released … in ascending order of prime record key values" vs. GR39 "If the access mode … is random
        // or dynamic, WRITE statements may release records … in any order": the ACCESS MODE alone selects the
        // ordering rule (the open mode only seeds GR38's first key, the highest existing one under extend).
        // The open mode is not a disjunct here: a random- or dynamic-access connector open
        // in the extend mode is illegal source (§2023:14.9.27.3 SR2) but a reachable runtime state, and Table 20
        // leaves its WRITE cell blank, item 8 b) is what it must answer, not GR38's append.
        bool sequentialRelease = Access == FileAccessMode.Sequential;
        // '48' §2023:9.1.13.7 8) a) by the sequential access mode, else 8 b) (Table 20's Random/Extend and Dynamic/Extend WRITE cells are blank)
        if (WriteOpenModeGuard(sequentialRelease) is { } notOpen) return Status = notOpen;
        // After the open mode, before the keys (DOC-A.1-104): GR3's '48' is stated before GR14's '44'. Testing the
        // record first would answer '44' for a short record written through a connector open INPUT, where REWRITE
        // and DELETE answer the open mode.
        if (RecordRulesFailure(image, length, out string stored) is { } badRecord)
            return Status = badRecord;                                     // '44' §2023:14.9.51.4 GR14, then '91'
        var framed = RecordArea.Framed(stored, image, extents);
        extents = framed.Extents;
        image = _layoutKeys ? stored : Area.Fit(image);   // key slices come from the record-area image (KeyOf pads on demand)
        byte[] prime = KeyBytes(KeyOf(image, extents, PrimeKey))!;
        if (KeyUnordered(PrimeKey, prime) is { } unordered) return unordered;   // '9A' §2023:8.8.4.2.11
        if (sequentialRelease && _lastWrittenPrime is { } lastPrime && _orders.Prime.Compare(prime, lastPrime) <= 0)
            return Status = FileStatusCode.SequenceError;                  // '21' GR38/GR42a
        if (Records.Get(prime, out var present) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
        // While a transaction replaces the content of the file, a record of another program goes into both, and its keys are asked in both.
        var beside = _st.RecordsBeside(CommitControlled);
        if (present is null && beside is { } other && other.Get(prime, out present) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
        if (present is not null) return Status = FileStatusCode.DuplicateKey;   // '22' GR36/GR42b
        bool duplicateAlt = false;
        var alternates = new byte[]?[_alts.Count];
        for (int i = 0; i < _alts.Count; i++)
        {
            // §2023:14.9.51.4 GR41: a suppressed alternate key provides no access path and never duplicates.
            if ((alternates[i] = AlternateValue(image, extents, i)) is not { } value) continue;
            if (KeyUnordered(i, value) is { } unorderedAlternate) return unorderedAlternate;   // '9A' §2023:8.8.4.2.11
            if (Duplicates(Records, i, value, self: null, out bool exists) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
            if (IsTakenBeside(beside, i, value, self: null, out bool taken) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
            if ((exists || taken) && !_alts[i].Dups) return Status = FileStatusCode.DuplicateKey;   // '22' GR40/GR42c
            if (exists) duplicateAlt = true;
        }
        // The transactions' HOLDINGS: the identity and every unique value this WRITE would insert, after the
        // invalid key conditions (GR42, which ignore locks) and before the record is touched.
        if (MutationGate(() => [TransactionKeys.Record(prime),
                .. alternates.Select((value, i) => UniqueValueHolding(i, value)).OfType<byte[]>()],
                () => Write(originalImage, length, originalExtents), record: () => Identity(prime)) is { } ended)
            return ended;   // '51' (RETRY: GR16), '54' / '53'
        if (RemovedFileRefusal is { } gone) return Status = gone;
        // §2023:14.9.51.4 GR40: the WRITE releases the record, so it is positioned last in the duplicate set of
        // every key at once: one fresh ordinal stamped into every slot (the prime slot doubles as the record's
        // release order in the physical file).
        var released = _st.Release(Entered, prime,
            ordinal => FrameOf(framed, ReleaseOrdinals(ordinal)), alternates, out bool done,
            TransactionFor(prime, beforeImage: null));
        if (RecordWriteFailed(released) is { } refused) return Status = refused;   // '24' §2023:14.9.51.4 GR42d / '30' §2023:9.1.13.6 GR1
        if (!done) return Status = FileStatusCode.DuplicateKey;            // '22' - the tree declined (GR42 b))
        if (sequentialRelease) _lastWrittenPrime = prime;   // GR38's running "highest … written": sequential access only
        _lastWrittenPrimeId = prime;   // §2023:9.1.16 lock identity of the record just released (§2023:14.9.51.4 GR11)
        return RecordProcessed(Status = duplicateAlt ? FileStatusCode.DuplicateAlternateKey : FileStatusCode.Success);
    }

    /// <summary>A freshly released record's ordinal vector: one ordinal in every slot the file records, a WRITE releases
    /// the record under every key at the same instant (§2023:14.9.51.4 GR40).</summary>
    private long[] ReleaseOrdinals(ulong ordinal)
    {
        var ordinals = new long[Records.FrameSlots];
        Array.Fill(ordinals, (long)ordinal);
        return ordinals;
    }

    /// <summary>REWRITE (§2023:14.9.35): open mode I-O ('49'); sequential access requires the previous op to be a
    /// successful READ ('43', GR5) and the prime key to equal the last-read prime ('21', GR22/GR25a);
    /// random/dynamic an existing prime ('23', GR23/GR25b); a no-DUPLICATES alternate conflict with another
    /// record → '22' (GR25c); a changed alternate key, and only a changed one, GR24 a), repositions the record
    /// last in that key's duplicate set (GR24 b: it takes a fresh release ordinal under that key alone); a
    /// duplicate key value created under a permitted-duplicates alternate → '02' (§2023:9.1.13.2 2) c). A replacing record whose
    /// pages would take the store past the boundary of the physical file → '24' (§2023:9.1.13.5 GR4); a medium that refuses
    /// them → '30'.</summary>
    /// <param name="image">The image of the record area.</param>
    /// <param name="length">The record's length in bytes, or -1 for the image's own.</param>
    /// <param name="extents">The replacing record's extent table (D-FRA (v)), replaced with it.</param>
    public string Rewrite(string image, int length = -1, RecordExtents? extents = null)
    {
        var (originalImage, originalExtents) = (image, extents);
        // §2023:14.9.35.4 GR18: an indexed record's size may differ from the replaced record's; GR20 still bounds it.
        // In the general rules' order (DOC-A.1-104): GR3's '49' and GR5's '43' are stated before GR20's '44'.
        if (AccessedRecordRefusal(PrevOpWasSuccessfulRead) is { } refusedFirst) return Status = refusedFirst;   // '49' GR3, '43' GR5
        bool sequential = Access == FileAccessMode.Sequential;   // §2023:14.9.35.4 GR22 vs. GR23: the ACCESS MODE alone
        if (ImplicitRecord is null) image = Area.WithAreaTail(image, length, extents);   // the record area past the program's storage
        if (RecordRulesFailure(image, length, out string stored) is { } badRecord)
            return Status = badRecord;                                                          // '44' GR20, then '91'
        var framed = RecordArea.Framed(stored, image, extents);
        extents = framed.Extents;
        image = _layoutKeys ? stored : Area.Fit(image);   // the WRITE's key image rule
        byte[] prime = KeyBytes(KeyOf(image, extents, PrimeKey))!;
        if (KeyUnordered(PrimeKey, prime) is { } unordered) return unordered;   // '9A' §2023:8.8.4.2.11
        // '21' §2023:14.9.35.4 GR22: the prime key of the replaced record must EQUAL that of the last record read;
        // equality is collating-sequence-based per §2023:12.4.5.12.4 GR1 (the prime key's order), not ordinal.
        if (sequential && (_lastReadPrime is not { } lastPrime || _orders.Prime.Compare(prime, lastPrime) != 0))
            return Status = FileStatusCode.SequenceError;
        if (Records.Get(prime, out var storedPrime, out var frame) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
        if (frame is null) return Status = FileStatusCode.RecordNotFound;                       // '23' GR23
        prime = storedPrime!;   // the record's identity is the spelling its prime tree holds (IndexedStore.Get)
        if (Decoded(frame) is not { } target) return Status = FileStatusCode.PermanentError;
        // Validate first, then change. An early '22' leaves the REWRITE unsuccessful, so nothing may have been
        // repositioned by then; the statement below changes every tree at once or none.
        if (_st.RecordsBeside(CommitControlled, prime, out var beside) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
        bool duplicateAlt = false;
        var moves = new List<(int Key, byte[]? Old, byte[]? New)>();
        for (int i = 0; i < _alts.Count; i++)
        {
            byte[]? now = AlternateValue(image, extents, i);
            if (now is not null && KeyUnordered(i, now) is { } unorderedAlternate) return unorderedAlternate;   // '9A' §2023:8.8.4.2.11
            byte[]? old = AlternateValue(target.Image, target.Extents, i);
            // The one definition of "this REWRITE changed alternate key i" that GR24 a)/b), GR24's SUPPRESS WHEN
            // sub-rules and §2023:9.1.13.2 2) c) all key off. §2023:14.9.35.4 GR24's closing sentence, "The comparison used for
            // determining changes to the key is based on the collating sequence for the file according to the rules
            // for a relation condition", makes it the key's order, not a byte compare; entering OR leaving
            // suppression is a change of its own (GR24's two SUPPRESS WHEN sub-rules both reposition).
            bool changed = (now is null) != (old is null) || now is not null && _orders.Alternates[i].Compare(now, old!) != 0;
            if (changed) moves.Add((i, old is null ? null : CompositeKeyOrder.Compose(old, OrdinalOf(target, i)), now));
            // §2023:12.4.5.6.4 GR6: a key whose value equals its SUPPRESS WHEN value provides no access path, so it is
            // skipped for the uniqueness check (it can never duplicate, §2023:14.9.51.4 GR41 by parity with WRITE).
            if (now is null) continue;
            if (Duplicates(Records, i, now, self: prime, out bool exists) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
            if (IsTakenBeside(beside, i, now, self: prime, out bool taken) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
            if ((exists || taken) && !_alts[i].Dups) return Status = FileStatusCode.DuplicateKey;          // '22' GR25c
            // §2023:9.1.13.2 2) c), '02' is "the record just written CREATED a duplicate key value": a key whose
            // value and suppression state this REWRITE did not change duplicated before the statement ran too,
            // so it created nothing.
            if (exists && changed) duplicateAlt = true;
        }
        // The identity and each unique value this REWRITE inserts are tested against the
        // holdings; under commit control each unique value it frees becomes a holding of the transaction.
        if (MutationGate(() => [TransactionKeys.Record(prime),
                .. moves.Select(m => UniqueValueHolding(m.Key, m.New)).OfType<byte[]>()],
                () => Rewrite(originalImage, length, originalExtents), record: () => Identity(prime)) is { } ended)
            return ended;   // '51', '54' / '53'
        // §2023:14.9.35.4 GR24a ("When the value of a specific alternate record key is not changed, the order of
        // retrieval when that key is the key of reference remains unchanged") so only the keys this REWRITE
        // actually changed are re-stamped and moved; b) puts the record "last within the set of duplicate records" of
        // each of those, which one ordinal off the monotone mint does for all of them at once.
        var replaced = _st.Replace(Entered, prime, ordinal =>
        {
            long[] ordinals = target.Ordinals is { } o ? (long[])o.Clone() : new long[Records.FrameSlots];
            foreach (var (key, _, _) in moves)
                if (key + 1 < ordinals.Length) ordinals[key + 1] = (long)ordinal;   // GR24 b)
            return FrameOf(framed, ordinals);
        }, ordinals: moves.Count > 0 ? 1 : 0, moves, out bool done, TransactionFor(prime, frame,
            () => [.. moves.Select(m => UniqueValueHolding(m.Key, m.Old is null ? null : IndexedStore.Split(m.Old).KeyPart))
                .OfType<byte[]>()]));
        if (RecordWriteFailed(replaced) is { } refused) return Status = refused;   // '24' (§2023:9.1.13.5 GR4) / '30' (§2023:9.1.13.6 GR1)
        if (!done) return Status = FileStatusCode.RecordNotFound;
        return RecordProcessed(Status = duplicateAlt ? FileStatusCode.DuplicateAlternateKey : FileStatusCode.Success);
    }

    /// <summary>DELETE RECORD (§2023:14.9.10): open mode I-O ('49', GR1); sequential access removes the prior READ's
    /// record ('43' without one, GR2); random/dynamic removes the record whose prime key equals the prime key
    /// item's content (sliced from the record area image, GR3; absent → invalid key '23'). The record's n + 1 entries
    /// go in one statement; a medium that refuses its pages → '30'. The FPI is unaffected (GR9): the position survives
    /// because it is held as values (key + release ordinal) the next READ seeks from, not as a reference to the deleted
    /// record.</summary>
    public string Delete(string keyedRecordImage, RecordExtents? areaExtents = null)
    {
        if (AccessedRecordRefusal(PrevOpWasSuccessfulRead) is { } refusedFirst) return Status = refusedFirst;   // '49' GR1, '43' GR2
        byte[]? prime = Access == FileAccessMode.Sequential   // §2023:14.9.10.4 GR2 vs. GR3: the ACCESS MODE alone
            ? _lastReadPrime
            : KeyBytes(AreaKey(keyedRecordImage, areaExtents, PrimeKey));
        if (prime is null) return Status = FileStatusCode.RecordNotFound;
        if (Access != FileAccessMode.Sequential && KeyUnordered(PrimeKey, prime) is { } unordered) return unordered;   // '9A' §2023:8.8.4.2.11
        if (Records.Get(prime, out var storedPrime, out var frame) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
        if (frame is null) return Status = FileStatusCode.RecordNotFound;
        prime = storedPrime!;   // the record's identity is the spelling its prime tree holds (IndexedStore.Get)
        if (AlternateEntries(Records.FrameSlots, frame) is not { } entries) return Status = FileStatusCode.PermanentError;
        // The record's identity is tested against the holdings after GR3's invalid key ('23'), and under commit
        // control the DELETE holds the identity (it stays held after the record is gone) and every unique value it frees.
        if (MutationGate(() => [TransactionKeys.Record(prime)], () => Delete(keyedRecordImage, areaExtents), record: () => Identity(prime)) is { } ended)
            return ended;   // '51'
        var removed = _st.Remove(Entered, prime, entries, out bool done, TransactionFor(prime, frame,
            () => [.. entries.Select(e => UniqueValueHolding(e.Key, IndexedStore.Split(e.Entry).KeyPart)).OfType<byte[]>()]));
        if (Failed(removed) is { } refused) return Status = refused;       // '30' §2023:9.1.13.6 GR1, the boundary too
        return RecordProcessed(Status = done ? FileStatusCode.Success : FileStatusCode.RecordNotFound);
    }

    // ── START (ISO §2023:14.9.41) ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>START KEY rel-op (GR16/GR17): the comparison takes the leftmost <paramref name="length"/> characters
    /// of each stored key (the GR17 temporary-area partial-key model, a generic/shorter operand or the 2002+ WITH LENGTH
    /// count), one seek of the key's tree under its order with the partial key as a prefix of each entry's key part.
    /// An out-of-range length → '23' (GR14). Forward search (=, &gt;, &gt;=) takes the FIRST record in (key
    /// value, release ordinal) order satisfying the comparison; reverse (&lt;, &lt;=) the last: the file searched in
    /// reverse order (GR17 d)). Success establishes <paramref name="keyIndex"/> as the key of reference for subsequent
    /// sequential READs (GR16); failure invalidates the FPI and leaves the key of reference undefined (GR7).</summary>
    /// <param name="keyIndex">The 0-based index of the alternate key, or -1 for the prime key.</param>
    /// <param name="op">The relation, one of <c>==</c>, <c>&gt;</c>, <c>&gt;=</c>, <c>&lt;</c> and <c>&lt;=</c>.</param>
    /// <param name="keyedRecordImage">the record area, not data-name-1's own content.
    /// §2023:14.9.41.4 GR17a ("The specified key is set up by moving the relevant parts of the record area into a
    /// temporary data area") names the record area as the SOURCE and GR16's key of reference as the key, so the
    /// first temporary area is <see cref="KeyOf"/> the area under <paramref name="keyIndex"/>, truncated to the
    /// GR17 b) length the caller passes as <paramref name="length"/>. That is the same extraction the
    /// random READ (§2023:14.9.30.4 GR32) and DELETE (§2023:14.9.10.4 GR3) make from the same image. Taking data-name-1's
    /// own bytes and padding them to the count instead would make a LENGTH that reaches past the operand search for
    /// invented spaces where the record area holds the rest of the key.</param>
    /// <param name="length">The GR17 b) length exactly as arithmetic-expression-1 produced it:
    /// GR14's positive-nonzero-integer-within-the-key predicate is asked of it here, once, and never of a value an
    /// emit-time narrowing has already forced into range.</param>
    /// <param name="areaExtents">The extent table of the record area when it is a variable-length group's, or null.</param>
    public string Start(int keyIndex, string op, string keyedRecordImage, StartKeyLength length,
        RecordExtents? areaExtents = null)
    {
        if (StartOpenModeGuard() is { } notOpen) return Unsuccessful(notOpen);   // '47' §2023:14.9.41.4 GR1 + GR7
        if (OptionalAbsent) return StartFail();                           // '23' GR5
        int keyLength = keyIndex < 0 ? _primeLen : _alts[keyIndex].Len;
        if (!length.TryCompareLength(keyLength, out int compareLength)) return StartFail();   // '23' GR14
        // GR17 a)/b): the first temporary area. KeyOf pads the area to the key's own span, so the slice is
        // always in range once GR14 above has bounded compareLength by that span.
        if (KeyBytes(AreaKey(keyedRecordImage, areaExtents, keyIndex)[..compareLength]) is not { } value) return StartFail();
        if (ReadKeyUnordered(keyIndex, value) is { } unordered) return unordered;   // '9A' §2023:8.8.4.2.11, asked of GR17's temporary area
        var relation = op switch
        {
            "==" => SeekRelation.Equal,
            ">" => SeekRelation.GreaterThan,
            ">=" => SeekRelation.GreaterOrEqual,
            "<" => SeekRelation.LessThan,
            "<=" => SeekRelation.LessOrEqual,
            _ => throw new ArgumentException($"'{op}' is not a START relational operator", nameof(op)),
        };
        // §2023:14.9.41.4 GR17e: the comparison is the file's collating sequence over operands of equal length: the key's
        // order over the leading compareLength positions of each entry's key part.
        if (Records.Seek(keyIndex, value, relation, prefix: true, out var cursor) != StoreStatus.Ok)
            return Unsuccessful(FileStatusCode.PermanentError);           // a torn page: '30' §2023:9.1.13.6 GR1
        if (cursor is null) return StartFail();                           // '23' - no tree, no record satisfies it
        bool forward = relation is SeekRelation.Equal or SeekRelation.GreaterThan or SeekRelation.GreaterOrEqual;
        if (Resolve(cursor, keyIndex, forward, relation == SeekRelation.Equal ? value : null, out var found) != StoreStatus.Ok)
            return Unsuccessful(FileStatusCode.PermanentError);
        if (found is not { } f) return StartFail();                       // '23' - comparison not satisfied
        // GR16: "The key specified in the KEY phrase … becomes the key of reference", and GR17 e) 1. sets the
        // file position indicator to its value in the record the comparison stopped on.
        return StartSucceeded(keyIndex, f.KeyPart);
    }

    /// <inheritdoc/>
    internal override string WriteOperation(string image, int length, Func<LinagePage>? page, WriteAdvance advance,
        RecordExtents? extents, bool nationalRecord) => Write(image, length, extents);

    /// <inheritdoc/>
    internal override string RewriteOperation(string image, int length, RecordExtents? extents, bool nationalRecord) =>
        Rewrite(image, length, extents);

    /// <inheritdoc/>
    internal override string ReadStep(bool previous, out string image) =>
        previous ? ReadPrevious(out image) : ReadNext(out image);

    /// <inheritdoc/>
    internal override string ReadRandomOperation(int keyIndex, string keyedRecordImage, out string image,
        RecordExtents? areaExtents) => ReadRandom(keyIndex, keyedRecordImage, out image, areaExtents);

    /// <inheritdoc/>
    internal override string DeleteOperation(string keyedRecordImage, RecordExtents? areaExtents) => Delete(keyedRecordImage, areaExtents);

    /// <summary>START FIRST/LAST (COBOL-2002+) on an indexed file: §2023:14.9.41.4 GR18 ("If FIRST is specified, the
    /// file position indicator is set to the value of the primary key of the first existing logical record in the
    /// physical file and the key of reference is set to the primary key") and GR19, the same for LAST and the
    /// last existing record. An empty or absent-optional file → invalid key '23' (GR18/GR19's own second
    /// sentence).</summary>
    /// <remarks>The prime key is both the ordering and the outcome. GR18/GR19 name the primary
    /// key twice over: the record selected is the first/last one under the prime ordering (the prime tree's first or
    /// last entry) and the key of reference the statement leaves behind for every subsequent sequential READ (GR16's
    /// last sentence, §2023:14.9.30.4 GR21b's "otherwise") is the prime key too. Walking the inherited key of reference
    /// instead (which §2023:14.9.27.4 GR14 does not justify, being a clause about what OPEN establishes
    /// and not about what START FIRST/LAST does) would answer LAST with the alternate ordering's last record and leave
    /// every following READ NEXT walking that alternate; and where the alternate carries SUPPRESS WHEN (§2023:12.4.5.6.4
    /// GR6) it would additionally hide records the primary-key view must include.</remarks>
    public override string StartFirstLast(bool last)
    {
        if (StartOpenModeGuard() is { } notOpen) return Unsuccessful(notOpen);   // '47' §2023:14.9.41.4 GR1 + GR7
        if (OptionalAbsent) return StartFail();
        // GR18/GR19: "in the physical file": the prime tree, not the inherited key of reference's
        if (Records.Edge(PrimeKey, last, out var cursor) != StoreStatus.Ok)
            return Unsuccessful(FileStatusCode.PermanentError);           // a torn page: '30' §2023:9.1.13.6 GR1
        return cursor is { HasCurrent: true } ? StartSucceeded(PrimeKey, cursor.Key) : StartFail();
    }

    /// <summary>The epilogue of every successful START on an indexed file (§2023:14.9.41.4): the format's own
    /// key-of-reference decision, then the file position indicator set to that key's value in the selected
    /// record.</summary>
    /// <remarks><paramref name="keyOfReference"/> is a required argument so that no START format can leave the
    /// previous one standing. Each format decides it and the standard says so separately (GR16
    /// for the KEY phrase, GR18/GR19's "the key of reference is set to the primary key" for FIRST/LAST) so an
    /// epilogue that read <c>_refKey</c> instead would silently inherit whatever the last START or random READ
    /// established. The file position indicator is a KEY VALUE and nothing else (§2023:14.9.41.4 GR17e.1):
    /// which record of a duplicate set the search stopped on is not recorded, so the following
    /// READ enters the set at the end §2023:14.9.30.4 GR26 names for its direction, which is why
    /// <c>_readOrdinal</c> is deliberately untouched here and <c>_positioner</c> becomes 'S'.</remarks>
    private string StartSucceeded(int keyOfReference, byte[] keyValue)
    {
        _refKey = keyOfReference;
        _fpiKey = keyValue;
        FpiValid = true; _positioner = 'S';
        return StartPositioned();
    }

    // ── Internals ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The key value at <paramref name="keyIndex"/> (−1 = prime), the concatenation of the key's
    /// <see cref="KeySegment"/> slices of the record's character image, in order (§2023:12.4.5.12.4 GR2; a data-name-1
    /// key is one slice, the key is its position range in the record). A key that
    /// follows a variable-length member is found in this record through its record type's layout
    /// (docs/conformance/3 D-KWV): the image is contiguous (§2023:8.5.1.11.2), so its position moves with the
    /// preceding members' current lengths, read from the record's own extent table when it carries one that
    /// describes it (<paramref name="extents"/>; D-FRA (v)), by the take step otherwise, exactly as
    /// a READ of the record decomposes it.</summary>
    private string KeyOf(string image, RecordExtents? extents, int keyIndex)
    {
        var (segments, len) = keyIndex < 0 ? (_prime, _primeLen) : (_alts[keyIndex].Segments, _alts[keyIndex].Len);
        if (segments.Length == 1) return WindowOf(image, extents, segments[0]);
        // §2023:12.4.5.12.4 GR2 / §2023:12.4.5.6.4 GR2, "the concatenation of all occurrences of data-name-2 in the order
        // specified": each window is taken by the same slice a one-window key takes, so a segment a
        // variable-length member precedes is located, and a short record padded, exactly as a whole key is.
        var key = new System.Text.StringBuilder(len);
        foreach (var segment in segments) key.Append(WindowOf(image, extents, segment));
        return key.ToString();
    }

    /// <summary>One <see cref="KeySegment"/> of the key: an (offset, length) slice of the record's character
    /// image.</summary>
    private string WindowOf(string image, RecordExtents? extents, KeySegment segment)
    {
        var (off, len) = (segment.Offset, segment.Length);
        if (segment.Layout is { } layout) off = layout.Position(image, off, extents);
        // A record shorter than the key's span (a RECORD VARYING record, or an area image taken as composed) is
        // extended with the RECORD AREA's own space (§2023:14.9.30.4 GR15: a trailing space "is defined to be the
        // national space character" for a national record area) through the one pad, FitRecord. A byte-level
        // PadRight(' ') here would manufacture U+2020 positions in a national key window, which no stored key equals.
        // The START operand and the stored key both come through here, so they cannot
        // be padded differently.
        if (image.Length < off + len) image = RecordArea.FitRecord(image, off + len, Area.National);
        return image.Substring(off, len);
    }

    /// <summary>The key value in the RECORD AREA image a statement supplies (§2023:14.9.30.4 GR32, §2023:14.9.10.4 GR3,
    /// §2023:14.9.41.4 GR17a): fitted to the area width, as the record area is, except on a connector whose key
    /// positions vary with the record, where the image is taken as composed, because truncating it would move
    /// the key (<see cref="_layoutKeys"/>).</summary>
    private string AreaKey(string areaImage, RecordExtents? areaExtents, int keyIndex)
    {
        // A file of FIXED-length records keys the record in its fixed form (D-FRA (vi)): the shape it is stored in.
        var (image, extents) = Area.FixedForm(areaImage, areaExtents);
        return KeyOf(_layoutKeys ? image : Area.Fit(image), _layoutKeys ? extents : null, keyIndex);
    }
}
