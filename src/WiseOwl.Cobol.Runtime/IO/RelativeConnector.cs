// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// A typed-native RELATIVE-organization file connector (ISO/IEC 1989:2023 §2023:9.1.7.3): a sparse 1-based slot model,
/// each record is identified by its relative record number (RRN); slots between records "do not exist" for READ.
/// The connector's state: the file position indicator (§2023:9.1.11) is a slot number + an inclusive flag (set by
/// OPEN/START, advanced exclusively by READ), '46' poisoning after an unsuccessful READ/START (§2023:14.9.30.4 GR21 /
/// §2023:9.1.13.7 GR6), and the '43' previous-op-was-READ rule for sequential-access REWRITE/DELETE (§2023:14.9.35.4 GR5 /
/// §2023:14.9.10.4 GR2). Records cross this boundary as their character image (a <see cref="string"/>).
/// <para>The records live in the keyed store engine, each in a slot at a calculated place (<see cref="RelativeStore"/>), every statement that changes it one record of the file's
/// statement log, so the file is, after every statement, in the state
/// its last completed statement left it, whatever happens to the run unit. The statuses and their order (docs/conformance DOC-A.1-104) are decided by this connector.</para>
/// </summary>
internal sealed class RelativeConnector : KeyedConnector
{
    private readonly int _keyDigits;   // RELATIVE KEY digit capacity (0 = no RELATIVE KEY clause)

    /// <summary>The attached per-physical-file store: every connector over one host path sees one
    /// store, so a DELETE through one is a deletion for all. A placeholder until OPEN attaches (and again after CLOSE
    /// detaches). Every change goes through the store's own <c>Insert</c>/<c>Replace</c>/<c>Delete</c>, each one
    /// statement of the page layer; there is no second way to change it.</summary>
    private RelativeStore _st = new();

    /// <summary>The records this connector sees.</summary>
    private RelativeRecords Records => _st.Records(CommitControlled);

    private long _fpi;                   // file position indicator: the current slot (§2023:9.1.11); its validity is FpiValid
    /// <summary>Which arm of §2023:14.9.30.4 GR21's relative selection governs the next sequential READ: true while
    /// the file position indicator "was established by a prior successful OPEN or START statement" (rule b, the
    /// indicator is inclusive and the direction is not consulted), false once a READ established it (rule c,
    /// exclusive, and the direction selects). Nothing in this organization's rules distinguishes an indicator set by
    /// OPEN from one set by START.</summary>
    private bool _inclusive;
    private long _pendingKey;            // the RELATIVE KEY item's value, set by the compiler before keyed verbs
    private long _lastReleasedSlot;      // highest RRN this connector has released since OPEN (§2023:14.9.51.4 GR29a's "ascending")
    private long _lastSlot;              // last slot read/written: the GR25/GR29a store-back + seq REWRITE/DELETE target


    /// <summary>The RRN of the record last made available / released: the §2023:14.9.30.4 GR25 and §2023:14.9.51.4 GR29a
    /// MOVE-back source the generated code stores into the RELATIVE KEY item.</summary>
    public long LastSlot => _lastSlot;

    /// <summary>Stage the RELATIVE KEY item's value for the next keyed operation (§2023:14.9.30.4 GR29, §2023:14.9.35.4 GR21,
    /// §2023:14.9.51.4 GR29b, §2023:14.9.10.4 GR4). The compiler decodes the typed key field, never raw bytes.</summary>
    public void SetPendingKey(long rrn) => _pendingKey = rrn;

    // ── Record-lock identity (ISO §2023:9.1.16): a relative record's identity is its RRN ─────────────────────────

    /// <inheritdoc/>
    public override string LastReadRecordId =>
        _lastSlot > 0 ? Identity(_lastSlot) : "";

    /// <summary>The §2023:9.1.16 lock identity of a record: its relative record number.</summary>
    private static string Identity(long slot) => slot.ToString(System.Globalization.CultureInfo.InvariantCulture);

    /// <inheritdoc/>  (sequential access targets the last-read slot, §2023:14.9.35.4 GR5 / §2023:14.9.10.4 GR2;
    /// random/dynamic the slot named by the RELATIVE KEY item, §2023:14.9.35.4 GR21 / §2023:14.9.10.4 GR4, the
    /// ACCESS MODE alone selects the target, see <see cref="KeyedConnector"/>)
    protected override string MutationTargetRecordIdCore(string recordImage, RecordExtents? recordExtents) => Access == FileAccessMode.Sequential
        ? SequentialMutationTarget
        : _pendingKey > 0 ? Identity(_pendingKey) : "";

    /// <inheritdoc/>  (Write sets <see cref="_lastSlot"/> to the released RRN on success, §2023:14.9.51.4 GR29)
    public override string LastWrittenRecordId => LastReadRecordId;

    // RECORD IS VARYING: each record's frame carries its exact length, so a varying record persists at the length it
    // was written (§2023:13.18.43.4 GR13) and reports it on READ (GR15); WRITE/REWRITE outside the VaryMin/VaryMax bounds is
    // the GR14/§2023:14.9.35.4 GR20 '44'.

    public RelativeConnector(string hostPath, int recordWidth, FileAccessMode access, int relativeKeyDigits,
        int varyMin = -1, int varyMax = -1)
        : base(hostPath, recordWidth, access, varyMin, varyMax)
    {
        _keyDigits = relativeKeyDigits;
    }

    /// <inheritdoc/>
    /// <remarks>The RELATIVE KEY item's digit count is deliberately not a fixed file attribute: §2023:12.4.5.13.3
    /// SR3 puts that item outside the record ("shall not be defined in a record description entry
    /// subordinate to the associated file-name"), it is a property of the referencing program rather than of the
    /// physical file, and §2023:9.1.6's list does not name it. A too-small RELATIVE KEY item is the '14' the
    /// connector already reports (§2023:9.1.13.4 GR2), not a file attribute conflict.</remarks>
    protected override string DeclaredOrganization => FixedFileAttributes.Relative;

    /// <summary>§2023:14.9.6.4 GR2d: <i>"A file with organization other than sequential, that resides on a mass
    /// storage device."</i> The category is settled by the ORGANIZATION alone, so it needs no medium
    /// determination.</summary>
    public override PhysicalFileCategory Category => PhysicalFileCategory.NonSequential;

    // ── The engine ─────────────────────────────────────

    /// <inheritdoc/>
    private protected override KeyedStore AttachedStore => _st;

    /// <inheritdoc/>
    private protected override KeyedStore AttachStore(bool create) =>
        _st = SharedStores is { } table
            ? create ? table.AttachCreated(HostPath, HandleIdentity, new RelativeStore()) : table.Attach<RelativeStore>(HostPath, HandleIdentity)
            : new RelativeStore();

    /// <inheritdoc/>
    private protected override KeyedStore NewStore() => new RelativeStore();

    /// <inheritdoc/>
    private protected override void ForgetStore() => _st = new RelativeStore();

    /// <inheritdoc/>
    private protected override bool InheritStore(KeyedStore store)
    {
        if (store is not RelativeStore relative) return false;
        _st = relative;
        return true;
    }

    /// <inheritdoc/>
    private protected override RestoreRecord Restoring => RelativeStore.Restore;

    /// <inheritdoc/>
    internal override StoreOrders Orders => StoreOrders.RecordNumbers with { For = DeclaredAttributes };

    /// <inheritdoc/>  (a relative record's lock identity is its record number in decimal, <see cref="LastReadRecordId"/>)
    private protected override byte[]? IdentityOf(string recordId) =>
        long.TryParse(recordId, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out long rrn)
        && rrn > 0 ? RelativeStore.Key(rrn) : null;

    // ── OPEN (ISO §2023:14.9.27; the arms are KeyedConnector.OpenCore's) ─────────────────────────────────────────────

    /// <inheritdoc/>
    private protected override void ResetPosition()
    {
        _pendingKey = 0;
        _lastSlot = 0;
        _lastReleasedSlot = 0;
    }

    /// <inheritdoc/>
    /// <remarks>§2023:14.9.27.4 GR14: the file position indicator is 1 on INPUT/I-O, an inclusive indicator (§2023:14.9.30.4 GR21
    /// rule b). Nothing is captured here for EXTEND. The extend release number is not measured
    /// once, at the OPEN, into a private base: §2023:14.9.51.4 GR29a says in the same breath that under sharing "the
    /// record numbers are not necessarily consecutive", which can only be true of a number taken from the file AT THE
    /// RELEASE; a private base would let two connectors extending one shared file both capture 2, the second overwriting the first record.
    /// <see cref="NextSequentialSlot"/> asks the live store instead; §2023:14.9.27.4 GR15's positioning is that reading, not a
    /// saved base.</remarks>
    private protected override string? Opened(FileOpenMode mode)
    {
        _fpi = 1;
        _inclusive = true;
        return null;
    }

    /// <summary>The file position indicator (the slot, its validity and whether the next READ includes it) and the highest slot
    /// released since the OPEN (<see cref="OrganizationState"/>).</summary>
    private sealed record SavedState(long Slot, bool Valid, bool Inclusive, long LastReleasedSlot) : OrganizationState;

    /// <inheritdoc/>
    private protected override OrganizationState SaveOrganizationState() => new SavedState(_fpi, FpiValid, _inclusive, _lastReleasedSlot);

    /// <inheritdoc/>
    private protected override void RestoreOrganizationState(OrganizationState state)
    {
        var saved = (SavedState)state;
        (_fpi, FpiValid, _inclusive) = (saved.Slot, saved.Valid, saved.Inclusive);
        RestoreWriteAnchor(state);
    }

    /// <inheritdoc/>
    private protected override void RestoreWriteAnchor(OrganizationState state) => _lastReleasedSlot = ((SavedState)state).LastReleasedSlot;

    // ── READ (ISO §2023:14.9.30) ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>Sequential <c>READ [NEXT]</c>: the first existing slot at/after the FPI (inclusive after
    /// OPEN/START, exclusive after a READ; §2023:14.9.30.4 GR21 relative rules b/c). No such slot → at end '10' (GR24);
    /// an RRN whose significant digits exceed the RELATIVE KEY item's size → '14', at end (GR21 rule d).</summary>
    public string ReadNext(out string image) => ReadSequential(out image, previous: false);

    /// <summary>Sequential <c>READ PREVIOUS</c> (COBOL-2002+; the compiler edition-gates the phrase in the one
    /// check <c>IoConstructGate.CheckReadDirection</c>, COBOL0900). On this organization it selects a
    /// record by exactly the same §2023:14.9.30.4 GR21 rules a READ NEXT does, see
    /// <see cref="SelectSequentialSlot"/> for why the after-OPEN at-end carve-out is the INDEXED block's alone
    /// and why, before 2023, a PREVIOUS after OPEN compares "less than or equal to" the indicator.</summary>
    public string ReadPrevious(out string image) => ReadSequential(out image, previous: true);

    /// <summary>ISO §2023:14.9.30.4 GR21's "When the file is a relative file" selection, rules b)/c): the file
    /// position indicator set by a prior OPEN or START selects "the first existing record that is selected …
    /// regardless of whether NEXT or PREVIOUS is specified" (the inclusive bound), one set by a prior READ
    /// selects the first existing relative key number greater than it under NEXT and less than it under
    /// PREVIOUS. A null <paramref name="slot"/> is rule e)'s at-end condition; with <paramref name="withValue"/> the
    /// record's frame bytes come with it, and each rule is one seek of the store, whatever the gap.
    /// <para>Selection only: it commits nothing. Splitting it out of the read is what lets
    /// <see cref="PeekSequentialRecordId"/> answer GR9's "the record identified for access" BEFORE the position
    /// moves, without a second copy of these rules living in the peek.</para></summary>
    private StoreStatus SelectSequentialSlot(bool previous, bool withValue, out long? slot, out byte[]? value)
    {
        // From 2023 rule b) is direction-blind, and it is the whole rule for an inclusive indicator.
        // §2023:14.9.30.4 GR21, "When the file is a relative file": "b) If the file position indicator was
        // established by a prior successful OPEN or START statement, the first existing record that is selected
        // is made available, regardless of whether NEXT or PREVIOUS is specified." One seek serves both
        // directions, so `previous` is not consulted from 2023: the answer is the first existing record at or
        // after the indicator. That is well defined for every way an inclusive indicator can arise:
        // §2023:14.9.41.4 GR9 a)/b), GR11 and GR12 only ever set a RELATIVE file's indicator to "the relative record
        // number of" an existing record (a comparison satisfied by none is GR9 c)'s invalid key, which
        // invalidates it), so after a START the started-at record itself is the answer in either direction; the
        // one inclusive indicator that can name an empty slot is §2023:14.9.27.4 GR14's OPEN INPUT/I-O "set to 1"
        // over a file whose lowest RRN is higher, and rule b's "first existing record" is then that lowest RRN
        // whichever direction was written.
        // The INDEXED after-OPEN carve-out does not reach this organization. GR21 rule d) 3, "If no such
        // record is found or PREVIOUS is specified and the previous operation on the file was an OPEN
        // statement, the at end condition exists", is written in the "When the file is an indexed file" block
        // alone, and Annex E.2 item 22, the amendment that put it there, is INFORMATIVE (Annex E is headed
        // "(informative)") and names no organization. Enforcing it here would return '10' from a READ PREVIOUS
        // immediately after OPEN INPUT where rule b) owes the first record. Because the relative block's rule
        // b) is the 2023 rule, this organization needs no at-end carve-out at any edition, but the 2002 and 2014 rule is a
        // different one, not rule b) read the same way: §2002:14.8.29.3 GR18c.2 (§2014:14.9.29.3 GR19c.2), for an indicator "established
        // by a prior OPEN or START statement", PREVIOUS selects "the first existing record in the physical file whose record
        // number or key value is less than or equal to the file position indicator". OPEN sets the indicator to 1
        // (§2002:14.8.26.3 GR12), so there a file whose lowest record is above RRN 1 is at end; a START's indicator names an
        // existing record, so its READ PREVIOUS still returns that record.
        // Rule c), an indicator established by a prior successful READ is exclusive and the direction selects:
        // "the first existing record in the physical file whose relative key number is greater than the file
        // position indicator if NEXT is specified or implied or is less than the file position indicator if
        // PREVIOUS is specified is selected".
        var relation = _inclusive
            ? previous && !DialectBehaviors.IsActive(DialectBehavior.RelativeReadPreviousAfterOpenComparesFpi, Edition)
                ? SeekRelation.LessOrEqual                                  // §2002:14.8.29.3 GR18c.2: PREVIOUS compares "less than or equal to"
                : SeekRelation.GreaterOrEqual                               // rule b): ascending, direction ignored
            : previous ? SeekRelation.LessThan : SeekRelation.GreaterThan;  // rule c)
        return Records.Seek(_fpi, relation, withValue, out slot, out value);
    }

    /// <inheritdoc/>
    /// <remarks>The relative organization's §2023:14.9.30.4 GR9 pre-read conflict target: the RRN
    /// <see cref="SelectSequentialSlot"/> names. The remaining precondition beyond
    /// <c>SequentialReadReachesRetrieval</c> is a valid file position indicator (a failed START leaves
    /// none, §2023:14.9.41.4 GR7). A torn page names no record; the READ itself then answers '30'.</remarks>
    public override string PeekSequentialRecordId(bool previous) =>
        SequentialReadReachesRetrieval && FpiValid
        && SelectSequentialSlot(previous, withValue: false, out var s, out _) == StoreStatus.Ok && s is { } slot
            ? slot.ToString(System.Globalization.CultureInfo.InvariantCulture)
            : "";

    /// <inheritdoc/>
    /// <remarks>§2023:14.9.30.4 GR29: a random READ positions to the RRN staged in the RELATIVE KEY item by
    /// <see cref="SetPendingKey"/>; a slot that does not exist is the invalid key condition and holds no lock.
    /// <paramref name="keyIndex"/> and <paramref name="recordImage"/> are the indexed organization's key
    /// selectors and carry nothing here (GR29 names only the RELATIVE KEY item).</remarks>
    public override string PeekRandomReadRecordId(int keyIndex, string recordImage, RecordExtents? recordExtents)
    {
        _ = keyIndex; _ = recordImage;
        return ReadOpenModeGuard() is null && !OptionalAbsent
            && Records.Get(_pendingKey, out _peeked) == StoreStatus.Ok && _peeked is not null
            ? Identity(_pendingKey)
            : "";
    }

    /// <summary>The frame of the record that the peek of the random READ being executed named. Its retrieval makes that one available and asks the store for it no second time: nobody changes the file
    /// between the two, unless the statement waits (<see cref="ForgetFound"/>).</summary>
    private byte[]? _peeked;

    /// <inheritdoc/>
    internal override void ForgetFound()
    {
        base.ForgetFound();
        _peeked = null;
    }

    private string ReadSequential(out string image, bool previous)
    {
        image = Area.BlankRecordArea();
        if (SequentialReadGuard() is { } pre) return Unsuccessful(pre);   // '47'/'46'/'10': FileConnector
        if (!FpiValid) return Unsuccessful(FileStatusCode.NoValidNextRecord);   // '46' §2023:9.1.13.7 6a (failed START)

        if (SelectSequentialSlot(previous, withValue: true, out var found, out var value) is not StoreStatus.Ok)
            return Unsuccessful(FileStatusCode.PermanentError);              // a torn page: '30' §2023:9.1.13.6 GR1
        if (found is not { } s) return Unsuccessful(FileStatusCode.AtEnd);   // §2023:14.9.30.4 GR24b
        if (_keyDigits > 0 && s.ToString(System.Globalization.CultureInfo.InvariantCulture).Length > _keyDigits)
        {
            // §2023:14.9.30.4 GR21 relative rule d: significant digits of the RRN exceed the RELATIVE KEY item → '14',
            // the at-end condition, FPI invalidated.
            return Unsuccessful(FileStatusCode.RelativeKeyOverflow);
        }
        if (Decoded(value) is not { } read) return Unsuccessful(FileStatusCode.PermanentError);
        _fpi = s; FpiValid = true; _inclusive = false;   // GR21 rule f + rule c's exclusive bound
        _lastSlot = s;
        Area.NoteRecordRead(read.Image, read.Extents);   // §2023:13.18.43.4 GR15: the stored frame length
        image = Area.Fit(read.Image);
        // §1985:VIII.4.5.4 GR16: outside the reader's record size the READ is successful, with '04' (RecordArea.RecordLengthConflicts)
        return ReadSucceeded(Area.RecordLengthConflicts(read.Image.Length) ? FileStatusCode.RecordLengthShortLong : FileStatusCode.Success);
    }

    /// <summary>Format-2 random READ (§2023:14.9.30.4 GR29): the FPI takes the RELATIVE KEY item's value (staged by
    /// <see cref="SetPendingKey"/>); no such record → invalid key '23'; an absent optional file → '23' (GR28).</summary>
    public string ReadRandom(out string image)
    {
        image = Area.BlankRecordArea();
        if (ReadOpenModeGuard() is { } notOpen) return Unsuccessful(notOpen);            // '47' §2023:14.9.30.4 GR2
        if (RandomReadAbsentOptionalGuard() is { } absent) return Unsuccessful(absent);  // '23' §2023:9.1.13.5 3) b)
        var value = _peeked;
        if (value is null && Records.Get(_pendingKey, out value) != StoreStatus.Ok)
            return Unsuccessful(FileStatusCode.PermanentError);            // a torn page: '30' §2023:9.1.13.6 GR1
        if (value is null) return Unsuccessful(FileStatusCode.RecordNotFound);   // '23' §2023:9.1.13.5 3a
        if (Decoded(value) is not { } rec) return Unsuccessful(FileStatusCode.PermanentError);
        _fpi = _pendingKey; FpiValid = true; _inclusive = false;
        _lastSlot = _pendingKey;
        Area.NoteRecordRead(rec.Image, rec.Extents);   // §2023:13.18.43.4 GR15: the stored frame length
        image = Area.Fit(rec.Image);
        // §1985:VIII.4.5.4 GR16: outside the reader's record size the READ is successful, with '04' (RecordArea.RecordLengthConflicts)
        return ReadSucceeded(Area.RecordLengthConflicts(rec.Image.Length) ? FileStatusCode.RecordLengthShortLong : FileStatusCode.Success);
    }

    /// <summary>The record a frame holds, in the native character set (§2023:13.18.13.4 GR6a); null for a value this
    /// writer cannot have produced: the torn page it is ('30').</summary>
    private StoredFrame? Decoded(byte[]? value) => value is null ? null : RecordFraming.DecodeFrame(value, 0, CodeSet);

    // ── WRITE / REWRITE / DELETE (ISO §2023:14.9.51 / §2023:14.9.35 / §2023:14.9.10) ───────────────────────────────────────

    /// <summary>The highest RELATIVE record number permitted for a RELATIVE file: ISO §2023:14.9.51.4 GR29b's
    /// <i>"If the relative key data item contains a value that is less than 1 or greater than the highest relative
    /// record number permitted for the file, the execution of the WRITE statement is unsuccessful, and the I O
    /// status for the write file connector is set to '34'"</i>. The implementor's number (Annex A.1 item 107,
    /// docs/conformance <c>DOC-A.1-107</c>): 2 147 483 647, the §2023:12.4.5.13 key item's domain, a determination the
    /// engine (whose record numbers have 64 bits) does not require. A key above it is not a relative record
    /// number this implementation permits at all; a key below it costs one extent of slots at most, however sparse the file.</summary>
    public const long HighestRelativeRecordNumber = int.MaxValue;

    /// <summary>WRITE (§2023:14.9.51.4 GR29): sequential access releases consecutive RRNs (OUTPUT from 1, EXTEND from
    /// highest+1); RRN digit overflow of the key item, or a number above <see cref="HighestRelativeRecordNumber"/>, which is beyond
    /// the boundary of the file → invalid key '24' (GR29a, GR33b, GR33c). Random/dynamic writes the
    /// slot staged in the key item: occupied → '22' (GR33a), key &lt; 1 or above
    /// <see cref="HighestRelativeRecordNumber"/> → permanent error '34' (GR29b, from 2014; below it the invalid key '24',
    /// <see cref="DialectBehavior.RelativeWriteKeyOutOfRangeIsPermanentError"/>). A record whose pages would take the
    /// store past the boundary of the physical file (the format's 2^32 pages, or the host's maximum file size) →
    /// invalid key '24' (GR33b); a medium that refuses the statement's pages → '30' (§2023:9.1.13.6 GR1), the
    /// file as the previous statement left it; a record holding a character with no byte image → '91'
    /// (<see cref="FileConnector.RecordHasCharacterWithoutByteImage"/>). Open-mode legality per §2023:9.1.13.7 GR8 ('48').
    /// <para>The rules are tested in the order the general rules state them (docs/conformance DOC-A.1-104):
    /// the open mode (GR3, '48'), the record size (GR14, '44') and the record's content ('91'),
    /// both through <see cref="KeyedConnector.RecordRulesFailure"/>, and only then the release rules of GR29 and the
    /// invalid key conditions of GR33. The key rules do not come first: a too-short record written to an
    /// occupied slot would answer '22' and run the INVALID KEY phrase where GR14's '44' is a logic error.</para></summary>
    /// <param name="image">The image of the record area.</param>
    /// <param name="length">The record's length in bytes, or -1 for the image's own.</param>
    /// <param name="extents">The record's extent table when a variable-length group record is written
    /// (determination D-FRA (v)), stored with it.</param>
    public string Write(string image, int length = -1, RecordExtents? extents = null)
    {
        // §2023:14.9.51.4 GR29a "If the access mode of the write file connector is sequential…" vs. GR29 b)
        // "If the access mode … is random or dynamic…": the ACCESS MODE alone selects the release rule
        // (the open mode only picks the starting RRN inside GR29 a), 1 for output, highest+1 for extend).
        // The open mode is not a disjunct here: a random- or dynamic-access connector open
        // in the extend mode is illegal source (§2023:14.9.27.3 SR2) but a reachable runtime state, and Table 20
        // leaves its WRITE cell blank, §2023:9.1.13.7 item 8 b) is what it must answer, not GR29 a)'s append.
        bool sequentialRelease = Access == FileAccessMode.Sequential;
        // '48' §2023:9.1.13.7 8) a) by the sequential access mode, else 8 b) (Table 20's Random/Extend and Dynamic/Extend WRITE cells are blank)
        if (WriteOpenModeGuard(sequentialRelease) is { } notOpen) return Status = notOpen;
        if (RecordRulesFailure(image, length, out string rec) is { } badRecord)
            return Status = badRecord;                                     // '44' §2023:14.9.51.4 GR14, then '91'
        long slot;
        if (sequentialRelease)
        {
            if (NextSequentialSlot(out slot) is { } torn) return Status = torn;
            if (slot > HighestRelativeRecordNumber) return Status = FileStatusCode.BoundaryViolation;   // '24' §2023:14.9.51.4 GR33b, §2023:9.1.13.5 GR4
            if (_keyDigits > 0 && slot.ToString(System.Globalization.CultureInfo.InvariantCulture).Length > _keyDigits)
                return Status = FileStatusCode.BoundaryViolation;          // '24' §2023:14.9.51.4 GR29a, GR33c
        }
        else
        {
            slot = _pendingKey;
            if (slot is < 1 or > HighestRelativeRecordNumber)
                // '34' §2023:14.9.51.4 GR29b (from 2014, §2014:14.9.47.3 GR26b; below 2014 the attempt is a write beyond
                // the externally defined boundaries of the file, the invalid key condition '24' (§2002:14.8.47.3 GR29b),
                // §1985:VIII.1.3.4 GRL2.3c)
                return Status = DialectBehaviors.IsActive(DialectBehavior.RelativeWriteKeyOutOfRangeIsPermanentError, Edition)
                    ? FileStatusCode.PermanentBoundary : FileStatusCode.BoundaryViolation;
        }
        if (Modes.Mode is not FileOpenMode.Extend)   // an extend release takes a number above every record's
        {
            if (_st.IsTaken(slot, CommitControlled, out bool present) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
            if (present) return Status = FileStatusCode.DuplicateKey;      // '22' §2023:14.9.51.4 GR33a
        }
        var frame = RecordFraming.EncodeFrame(RecordArea.Framed(rec, image, extents), 0, CodeSet);
        // The transactions' HOLDINGS: after the invalid key conditions (GR33, which ignore locks), before the
        // record is touched, a record number another transaction deleted is still its holding.
        if (MutationGate(() => [TransactionKeys.Record(RelativeStore.Key(slot))], () => Write(image, length, extents),
                record: () => Identity(slot)) is { } ended)
            return ended;                                                  // '51' (RETRY: §2023:14.9.51.4 GR16), '54' / '53'
        if (RemovedFileRefusal is { } gone) return Status = gone;
        var written = _st.Insert(slot, frame, Entered, out bool inserted, TransactionFor(RelativeStore.Key(slot), beforeImage: null));
        if (RecordWriteFailed(written) is { } refused) return Status = refused;   // '24' §2023:14.9.51.4 GR33b / '30' §2023:9.1.13.6 GR1
        if (!inserted) return Status = FileStatusCode.DuplicateKey;        // '22' - the store declined (GR33a)
        if (sequentialRelease) _lastReleasedSlot = slot;
        _lastSlot = slot;                                                  // GR29 a): MOVEd back into the key item
        return RecordProcessed(Status = FileStatusCode.Success);
    }

    /// <summary>The relative record number the next sequential-access release takes, ISO §2023:14.9.51.4
    /// GR29 a): <i>"If the open mode of the write file connector is output, the first record released after
    /// the OPEN is 1. If the open mode is extend, the first record released after the OPEN is assigned a
    /// record number that is one greater than the highest relative record number existing in the physical
    /// file. Subsequent records released have relative record numbers that are ascending ordinal numbers.
    /// If the physical file is shared and the open mode is extend, the record numbers are not necessarily
    /// consecutive. Otherwise, they are consecutive."</i>
    /// <para>In the output mode the number is the one after the last this connector released. Another connector can have written it
    /// since: consecutive numbers leave no other one to take, so the WRITE meets the invalid key condition of a record that exists
    /// ('22', GR33a), releases nothing, and the next WRITE asks for the same number.</para>
    /// <para>In the extend mode it is one greater than the highest number in the file at this moment, so what other connectors add
    /// is passed over, and greater than the last number this connector released: a connector open I-O may DELETE the
    /// top record (§2023:14.9.10.4 GR5), and the numbers released here still ascend.</para>
    /// Returns '30' for a torn page, or null.</summary>
    private string? NextSequentialSlot(out long slot)
    {
        slot = _lastReleasedSlot + 1;
        if (Modes.Mode is not FileOpenMode.Extend) return null;
        if (_st.Highest(CommitControlled, out long highest) != StoreStatus.Ok) return FileStatusCode.PermanentError;
        slot = Math.Max(slot, highest + 1);
        return null;
    }

    /// <summary>REWRITE (§2023:14.9.35): open mode must be I-O ('49', §2023:9.1.13.7 GR9). Sequential access replaces
    /// the prior READ's record (no prior successful READ → '43', GR5); random/dynamic replaces the slot named by
    /// the key item (absent → '23', GR21). The FPI is unaffected (GR13). A replacing record whose pages would take
    /// the store past the boundary of the physical file is §2023:9.1.13.5 GR4's "attempt … to write outside the
    /// externally-defined boundaries", '24', the WRITE's own boundary; a medium that refuses the pages, '30'; one
    /// holding a character with no byte image, '91'.</summary>
    /// <param name="image">The image of the record area.</param>
    /// <param name="length">The record's length in bytes, or -1 for the image's own.</param>
    /// <param name="extents">The replacing record's extent table (D-FRA (v)), a relative record is
    /// replaced whole (GR18), so its table is replaced with it.</param>
    public string Rewrite(string image, int length = -1, RecordExtents? extents = null)
    {
        // §2023:14.9.35.4 GR18: a relative record's size may differ from the replaced record's; GR20 still bounds it.
        // In the general rules' order (DOC-A.1-104): GR3's '49' and GR5's '43', then GR20's size '44'
        // and the content's '91', and only then the record the statement replaces, GR21's '23' for random/dynamic access.
        if (AccessedRecordRefusal(PrevOpWasSuccessfulRead) is { } refusedFirst) return Status = refusedFirst;   // '49' GR3, '43' GR5
        bool sequential = Access == FileAccessMode.Sequential;   // §2023:14.9.35.4 GR5 vs. GR21: the ACCESS MODE alone
        if (ImplicitRecord is null) image = Area.WithAreaTail(image, length, extents);   // the record area past the program's storage
        if (RecordRulesFailure(image, length, out string rec) is { } badRecord)
            return Status = badRecord;                                                          // '44' GR20, then '91'
        long slot = sequential ? _lastSlot : _pendingKey;
        // GR21 for random/dynamic access; for sequential access GR5's "the record that was accessed by the READ
        // statement", which another connector may have deleted since (§2023:14.9.10.4 GR5: it "can no longer be
        // accessed"), the record does not exist, '23', as the indexed organization answers (DOC-A.1-104 (4)).
        if (IsThere(slot, out bool present, out var before) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
        if (!present) return Status = FileStatusCode.RecordNotFound;                     // '23'
        var frame = RecordFraming.EncodeFrame(RecordArea.Framed(rec, image, extents), 0, CodeSet);
        if (MutationGate(() => [TransactionKeys.Record(RelativeStore.Key(slot))], () => Rewrite(image, length, extents),
                record: () => Identity(slot)) is { } ended)
            return ended;                                                  // '51', '54' / '53'
        var replaced = _st.Replace(slot, frame, Entered, out bool done, TransactionFor(RelativeStore.Key(slot), before));
        if (RecordWriteFailed(replaced) is { } refused) return Status = refused;   // '24' (§2023:9.1.13.5 GR4) / '30' (§2023:9.1.13.6 GR1)
        return RecordProcessed(Status = done ? FileStatusCode.Success : FileStatusCode.RecordNotFound);
    }

    /// <summary>DELETE RECORD (§2023:14.9.10): open mode must be I-O ('49', GR1). Sequential access removes the prior
    /// READ's record ('43' without one, GR2); random/dynamic removes the slot named by the key item (absent →
    /// invalid key '23', GR4). The FPI is unaffected (GR9). A medium that refuses the statement's pages → '30'.</summary>
    public string Delete()
    {
        if (AccessedRecordRefusal(PrevOpWasSuccessfulRead) is { } refusedFirst) return Status = refusedFirst;   // '49' GR1, '43' GR2
        bool sequential = Access == FileAccessMode.Sequential;   // §2023:14.9.10.4 GR2 vs. GR4: the ACCESS MODE alone
        // A missing record is '23', not a success over nothing: GR4's invalid key for random/dynamic access; for
        // sequential access GR2's "the record that was accessed by that READ statement", which another connector may
        // have deleted since (the indexed organization's answer, DOC-A.1-104 (4)).
        long slot = sequential ? _lastSlot : _pendingKey;
        if (slot < 1) return Status = FileStatusCode.RecordNotFound;
        // GR4's invalid key first ('23', which ignores locks), then the transactions' HOLDINGS; under commit
        // control the DELETE holds the record number, which stays held after the record is gone.
        if (IsThere(slot, out bool present, out var before) != StoreStatus.Ok) return Status = FileStatusCode.PermanentError;
        if (!present) return Status = FileStatusCode.RecordNotFound;
        if (MutationGate(() => [TransactionKeys.Record(RelativeStore.Key(slot))], Delete, record: () => Identity(slot)) is { } ended)
            return ended;                                                  // '51'
        var deleted = _st.Delete(slot, Entered, out bool done, TransactionFor(RelativeStore.Key(slot), before));
        if (Failed(deleted) is { } refused) return Status = refused;       // '30' §2023:9.1.13.6 GR1, the boundary too
        return RecordProcessed(Status = done ? FileStatusCode.Success : FileStatusCode.RecordNotFound);
    }

    /// <summary>Whether the record that a REWRITE or DELETE names is there, and under commit control its frame, which a ROLLBACK puts back. No other statement reads the record it replaces.</summary>
    private StoreStatus IsThere(long slot, out bool present, out byte[]? before)
    {
        before = null;
        if (!CommitControlled) return Records.Holds(slot, out present);
        var status = Records.Get(slot, out before);
        present = before is not null;
        return status;
    }

    // ── START (ISO §2023:14.9.41) ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>START KEY rel-op (GR9): a NUMERIC comparison over RRNs against <paramref name="operand"/> (the
    /// RELATIVE KEY item's value, GR10), forward search for =, &gt;, &gt;=; reverse search for &lt;, &lt;= (the
    /// first record satisfying the comparison searching the file in reverse order, GR9b). Not satisfied → invalid
    /// key '23' with the FPI invalidated (GR7/GR9c). Open mode must be input or I-O (GR1 → '47'). Each comparison is
    /// one seek of the store.</summary>
    public string Start(string op, long operand)
    {
        if (StartOpenModeGuard() is { } notOpen) return Unsuccessful(notOpen);   // '47' §2023:14.9.41.4 GR1 + GR7
        if (OptionalAbsent) return StartFail();                           // '23' §2023:14.9.41.4 GR5
        var relation = op switch
        {
            "==" => SeekRelation.Equal,
            ">" => SeekRelation.GreaterThan,
            ">=" => SeekRelation.GreaterOrEqual,
            "<" => SeekRelation.LessThan,
            "<=" => SeekRelation.LessOrEqual,
            _ => throw new ArgumentException($"'{op}' is not a START relational operator", nameof(op)),
        };
        // A key below 1 names no record: = and the reverse comparisons find none, and the forward ones start below the
        // lowest record number, where the seek from 0 starts too.
        if (operand < 1 && relation is SeekRelation.Equal) return StartFail();
        if (Records.Seek(operand, relation, withValue: false, out var found, out _) != StoreStatus.Ok)
            return Unsuccessful(FileStatusCode.PermanentError);           // a torn page: '30' §2023:9.1.13.6 GR1
        return found is { } f ? StartAt(f) : StartFail();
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
        RecordExtents? areaExtents) => ReadRandom(out image);

    /// <inheritdoc/>
    internal override string DeleteOperation(string keyedRecordImage, RecordExtents? areaExtents) => Delete();

    /// <summary>START FIRST/LAST (COBOL-2002+; §2023:14.9.41.4 GR11/GR12): the lowest / highest existing RRN; an empty
    /// (or absent optional) file → invalid key '23'.</summary>
    public override string StartFirstLast(bool last)
    {
        if (StartOpenModeGuard() is { } notOpen) return Unsuccessful(notOpen);   // '47' §2023:14.9.41.4 GR1 + GR7
        if (OptionalAbsent) return StartFail();
        if (Records.Edge(last, out var edge) != StoreStatus.Ok) return Unsuccessful(FileStatusCode.PermanentError);
        return edge is { } e ? StartAt(e) : StartFail();
    }

    private string StartAt(long slot)
    {
        _fpi = slot; FpiValid = true; _inclusive = true;
        return StartPositioned();
    }
}
