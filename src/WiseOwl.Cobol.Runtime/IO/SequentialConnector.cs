// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// A typed-native sequential file connector. It works on the record's <b>character image</b> (a C#
/// <see cref="string"/>), not on a byte buffer. A COBOL record is a typed value; the only edge
/// where it becomes characters is here, at the on-disk boundary. Two on-disk shapes: <b>line-sequential</b>
/// (newline-framed text, <c>WriteLine</c>/<c>ReadLine</c>) and <b>record-sequential</b> (fixed-width blocks, plus the
/// print-control <c>WRITE … ADVANCING</c> raw stream). The ISO §2023:9.1.13 I-O status codes and the §2023:14.9.30/§2023:14.9.35
/// read-position state machine live on the shared <see cref="FileConnector"/> base; the sequential-specific
/// stream/framing/LINAGE machinery is here.
/// </summary>
internal sealed partial class SequentialConnector : FileConnector, LinageControl.IDevice, RecordCodec.IConnector
{
    private readonly bool _lineSequential;

    private StreamReader? _reader;
    private RecordWriter? _writer;
    // Two questions, two fields. One flag answering both would give a file
    // whose last WRITE carried a BEFORE phrase (whose own advance had already ended the line) one more
    // line terminator at CLOSE, a blank line the program never wrote.
    /// <summary>Has this connector seen a print-control WRITE (an ADVANCING phrase) since the OPEN? Then an
    /// omitted ADVANCING phrase still line-advances (<see cref="Write"/>). Asked by the routing, never by
    /// CLOSE.</summary>
    private bool _printControl;
    /// <summary>Where the device stands against the line a presentation last wrote: one field, so "the open
    /// line" and "the device was returned to its start" cannot disagree.</summary>
    private enum DeviceLine
    {
        /// <summary>No presented line is open: the device stands at the start of a fresh line (OPEN, or every
        /// travel, <see cref="AdvanceLines"/> with a positive count, a form feed, a line sequential record's own
        /// delimiter, clears to here).</summary>
        Fresh,
        /// <summary>A presentation has written a line and no travel has ended it, and the device stands AFTER
        /// that line's text: an AFTER write's record, which §2023:14.9.51.4 GR25f presents AFTER its advance, or a
        /// BEFORE write's whose amount was zero (before its return). CLOSE terminates exactly such a line.</summary>
        Open,
        /// <summary>An open line whose device stands at its START: returned there by a bare carriage return
        /// (<see cref="WriteTravel"/>'s overprint, §2023:14.9.51.4 GR25c)), or presented with no characters at all (a
        /// blank line). The next presentation is at the same vertical position with nothing left to return over.</summary>
        Returned,
    }

    private DeviceLine _device = DeviceLine.Fresh;

    /// <summary>The device stands on a line that has been presented and not yet travelled past
    /// (<see cref="DeviceLine.Open"/> or <see cref="DeviceLine.Returned"/>): the one representation of "the open
    /// line". A report's line asks it (<see cref="WriteReportLine"/>): a report file that is still open after a
    /// TERMINATE stands on that report's last line, so a re-INITIATEd report's first line belongs on the NEXT
    /// one.</summary>
    private bool DeviceOnOpenLine => _device != DeviceLine.Fresh;

    /// <summary>This FILE's RECORD form on the READ channel (<see cref="RecordCodec"/>): a line, a RECORD
    /// VARYING frame or a fixed block, chosen once from the organization and the RECORD VARYING clause. It owns the walk
    /// of one physical record, the read position, the anchors of the record a REWRITE replaces and the record count; this
    /// connector keeps the reader, the coherence check at the head of the walk (<see cref="NextFrame"/>) and every
    /// status.</summary>
    private readonly RecordCodec _codec;

    // ── Record-lock identity (ISO §2023:9.1.16 on sequential organization) ────────────────────────────────────────
    // A sequential record's lock identity is its 1-based ordinal position in the physical file: two connectors
    // reading the same physical file agree on ordinals, and the successor relationship (§2023:14.9.51.4 GR17) makes the
    // ordinal stable. Reads count from OPEN (INPUT/I-O always position at the start).
    // A record this connector adds has an identity only for the lock of a WRITE WITH LOCK, which is taken before the record
    // is there (NextRecordId).
    private long _readOrdinal;        // ordinal of the record most recently made available by Read

    // The physical file's release generation (PhysicalFileTable.State.ReleaseGeneration) this connector's
    // read-ahead is coherent with. Set wherever the reader's buffer is known to agree with the
    // medium, when the handle is created (OpenReader), when it is repositioned (SeekToRecord), and when this
    // connector is the one that released (NoteRelease), and compared before every physical frame.
    private long _coherentAt;

    /// <summary>The ordinal a sequential Read in the given direction would deliver (the §2023:14.9.30.4 GR9 pre-read
    /// conflict target, knowable BEFORE the read because sequential retrieval moves by exactly one record).
    /// GR21's "When the file is a sequential file" rules decide it: rule b), the file position indicator
    /// established by a prior OPEN selects "the first existing record … regardless of whether NEXT or PREVIOUS is
    /// specified", so both directions target ordinal 1; rule c), after a successful READ, the record whose
    /// number is greater than the indicator for NEXT and less than it for PREVIOUS. 0 means no such record exists
    /// (the beginning of the file), which rule e) makes the at-end condition.
    /// <para>Rule b's indicator is established "by a prior successful OPEN <b>or START</b> statement", and
    /// §2023:14.9.41.3 SR2 admits START FIRST/LAST on a sequential-organization file (<see cref="StartFirstLast"/>), so
    /// the indicator has two inclusive sources: an OPEN leaves <c>_readOrdinal == 0</c> (the first record), and a
    /// START leaves <see cref="_startEstablished"/> set with <c>_readOrdinal</c> one below the record it selected.
    /// Either way the next READ delivers the selected record itself in either direction; only a
    /// READ-established indicator moves by one record in the statement's direction.</para></summary>
    internal long TargetReadOrdinal(bool previous) =>
        !MovesBackward(previous) || _readOrdinal == 0 || _startEstablished ? _readOrdinal + 1 : _readOrdinal - 1;

    /// <summary>The file position indicator was established by a successful START (§2023:14.9.30.4 GR21b): set by
    /// <see cref="StartFirstLastRecord"/> after its reposition, cleared by every reposition (<see cref="SeekToRecord"/>),
    /// by every OPEN and by the READ that consumes it, so it describes only the indicator the START itself left.</summary>
    private bool _startEstablished;

    /// <summary>The one conversion of a READ statement's direction phrase into this connector's physical
    /// direction of travel: §2023:14.9.30.4 GR19's read kind XOR the COBOL-85 REVERSED phrase's standing reversal
    /// (<see cref="Reversed"/>). Every direction-sensitive member asks this and nothing else, so the phrase
    /// cannot be honoured by the retrieval and missed by the §2023:14.9.30.4 GR9 pre-read peek.
    /// <para>XOR rather than a special case because REVERSED presents the file in reverse: PREVIOUS on a
    /// REVERSED file means back toward the reversed file's beginning, which is the physical end. The two can
    /// never actually co-occur in conforming source (REVERSED is COBOL-85 only and PREVIOUS is a COBOL-2002
    /// introduction) so the generalization costs nothing and leaves no undefined combination for
    /// <c>--permissive</c> to fall into.</para></summary>
    private bool MovesBackward(bool previous) => previous ^ Reversed;

    /// <summary>The COBOL-85 <c>OPEN INPUT … REVERSED</c> standing reversal: while set, every READ of this
    /// connector travels in the opposite direction to the one its statement names. Established by
    /// <see cref="PositionReversed"/> after a successful OPEN and cleared by every OPEN, so it can never
    /// outlive the opening that wrote the phrase.</summary>
    internal bool Reversed { get; private set; }

    /// <summary>Apply <c>OPEN INPUT … REVERSED</c> (COBOL-85) to a connector
    /// whose OPEN has just succeeded: the file is positioned at its END and retrieval runs backward, so the
    /// first READ makes the LAST record available and the at end condition arises at the first record.
    /// <para>The position is expressed in the same file position indicator §2023:14.9.30.4 GR21 is written over
    /// (one past the last record) so GR21 rule c)'s decreasing arm selects the last record and rule e)'s
    /// "no record is found" is the at-end at ordinal 0. A file with no records leaves the indicator at 0, GR21
    /// rule b)'s own value, and the first READ then takes the ordinary empty-file at-end path.</para>
    /// <para>The count is <see cref="CountRecords"/>: the one measurement of how many records the
    /// physical file holds, shared with the §2023:14.9.51.4 GR19 EXTEND ordinal base, never a second walk. A medium
    /// that cannot be positioned (a non-seekable stream: a FIFO, a pipe) does not apply the phrase at all,
    /// §1985:VII.4.3.4 GR10 ignores it, so the file reads forward (<see cref="_reversedInapplicable"/>), and so does a
    /// line-delimited medium, whose form positions no record by its ordinal (<see cref="RecordCodec.PositionsByOrdinal"/>): a
    /// COBOL-85 sequential file whose RECORD DELIMITER IS LINE-SEQUENTIAL clause chose the line delimiter as its
    /// length-determination method. A file whose ORGANIZATION clause writes LINE SEQUENTIAL is screened by
    /// COBOL2210 at bind time.</para></summary>
    internal void PositionReversed()
    {
        if (_reversedInapplicable) return;   // §1985:VII.4.3.4 GR10: the phrase is ignored; the file reads forward
        Reversed = true;
        _readOrdinal = _reversedRecordCount > 0 ? _reversedRecordCount + 1 : 0;
    }

    /// <summary>Does the OPEN statement about to run on this connector carry the REVERSED phrase? Set by the
    /// registry's one open dispatch (<c>OpenStatement.Execute</c>) before every open of a sequential connector,
    /// so it always describes the current statement and can never leak into the next one.</summary>
    internal bool ReversedRequested { private get; set; }

    /// <summary>The record count <see cref="PositionReversed"/> positions from, measured inside the OPEN body
    /// (<see cref="OpenCore"/>'s INPUT arm) and only for a REVERSED open. Measured after the
    /// OPEN had returned, from <see cref="PositionReversed"/> itself, it would be the one read of the physical file left
    /// outside <c>FileConnector.Open</c>'s try, against <c>OpenStatement.Attempt</c>'s rule that
    /// nothing after a successful open may touch it, so a host failure while counting would escape
    /// the run unit instead of becoming the OPEN's '30'. An absent OPTIONAL
    /// file counts none: the one presence answer per OPEN, never a second probe.</summary>
    private long _reversedRecordCount;

    /// <summary>True when this OPEN carried REVERSED on a medium that cannot deliver its records in reversed order,
    /// the opened stream cannot be positioned (a FIFO, a pipe, a terminal), or the record form positions no record by its
    /// ordinal (a line-delimited file, <see cref="RecordCodec.PositionsByOrdinal"/>). §1985:VII.4.3.4 GR10: "The NO REWIND and
    /// REVERSED phrases will be ignored if they do not apply to the storage medium on which the file resides."
    /// (§1985:p.XVII-94 item 14 makes the phrase dependent on a device "having the capability of making records
    /// available in the reversed order".) Decided inside the OPEN body, from the one handle the OPEN opened, and
    /// cleared by every OPEN; <see cref="PositionReversed"/> then leaves the connector reading forward, and no
    /// record count is taken (counting a stream that cannot be rewound would consume the records it counts).</summary>
    private bool _reversedInapplicable;

    /// <inheritdoc/>
    /// <remarks>The record sequential organization's §2023:14.9.30.4 GR9 pre-read conflict target: the ordinal
    /// <see cref="TargetReadOrdinal"/> names, which is knowable without reading because sequential retrieval
    /// moves by exactly one record. The remaining precondition beyond
    /// <c>SequentialReadReachesRetrieval</c> is a live stream.</remarks>
    public override string PeekSequentialRecordId(bool previous) =>
        SequentialReadReachesRetrieval && _reader is not null && TargetReadOrdinal(previous) is > 0 and var t
            ? (TryStartOfTheNext(previous, out long start) ? View.NextAdded(start) : null) ?? t.ToString(System.Globalization.CultureInfo.InvariantCulture)
            : "";   // ordinal 0 is GR21 rule e)'s beginning-of-file, no record, so nothing to conflict with

    /// <inheritdoc/>
    /// <remarks>A record that the run unit's own transaction added has an identity that is not its number in the file, which another run unit's record may have before the COMMIT.</remarks>
    public override string LastReadRecordId =>
        _readOrdinal > 0 ? _lastReadAdded ?? _readOrdinal.ToString(System.Globalization.CultureInfo.InvariantCulture) : "";

    /// <inheritdoc/>
    /// <remarks>So it is of a record that the transaction added: no other run unit finds it before the COMMIT, which releases the lock.</remarks>
    internal override bool IsOfTheRunUnitAlone(string recordId) => recordId.StartsWith(FileViewStream.AddedMark);

    /// <inheritdoc/>  (a sequential REWRITE replaces the record obtained by the last successful READ, §2023:14.9.35)
    protected override string MutationTargetRecordIdCore(string recordImage, RecordExtents? recordExtents) => SequentialMutationTarget;

    /// <summary>The RELEASE of a logical record to the operating environment (§2023:14.9.51.4 GR12, <i>"The successful execution of a WRITE statement releases a logical record to the
    /// operating environment"</i>), the end of every successful WRITE.
    /// <para>Where another connector may be on the file, a reader or a writer (§2023:9.1.15 GR2, GR3), the record is in the file before the WRITE returns: its READ selects <i>"the first
    /// existing record in the physical file"</i> (§2023:14.9.30.4 GR21). Where none may be, nobody can observe the record, and it waits in the input-output areas with the others until they
    /// are full, the CLOSE, or a point where the run unit waits.</para></summary>
    private void ReleaseRecord()
    {
        if (IsCovered || OtherConnectorsMayShare)   // under commit control the statement ends when the transaction has the record
        {
            _writer!.Flush();
            NoteRelease();
        }
        else _writer!.EndRecord();
        _lineEndedAhead = _lineEndWritten = false;
        if (SharedPhysical is { } shared) shared.ReleasedOrdinal++;
    }

    /// <summary>The records counted so far of the physical file a sharing writer adds to: those that start before <see cref="_countedTo"/>, which is a record boundary
    /// (<see cref="NextRecordId"/>). Reset by every OPEN.</summary>
    private long _countedTo, _recordsBefore;

    /// <summary>The one place a RELEASE that has reached the physical FILE is announced to the connectors
    /// reading it, the read-side half of the release rule, and it is one rule for both verbs
    /// because the standard writes it once for each in the same words: §2023:14.9.51.4 GR12, <i>"The successful
    /// execution of a WRITE statement releases a logical record to the operating environment"</i>, and
    /// §2023:14.9.35.4 GR4, <i>"The successful execution of the REWRITE statement releases a logical record to the
    /// operating environment"</i>. §2023:9.1.15 GR3 makes the concurrency legal, <i>"The sharing with all other mode
    /// allows concurrent access to a physical file through other file connectors specifying input, I-O, or
    /// extend mode"</i>, and §2023:14.9.30.4 GR21c and GR21d say what the sibling's next READ owes: the record selected
    /// is <i>"the first existing record in the physical file whose relative key number is greater than the file
    /// position indicator"</i>, and that record <i>"is made available in the record area"</i>. A reader serving
    /// characters buffered before this release would make available a record the physical file does not hold.
    /// <para>And it sets this connector's own watermark in the same breath. A connector's own release never
    /// invalidates its own read-ahead: a sequential REWRITE targets the record the last READ delivered, whose
    /// bytes are at or before the file position indicator, so nothing this connector will read again was
    /// touched. Advancing <c>_coherentAt</c> here is what keeps a READ/REWRITE loop on one I-O connector from
    /// re-filling its buffer once per record.</para>
    /// <para>It is not called where a release stays in this connector's own writer buffer. That case is the
    /// flush's antecedent (see <see cref="ReleaseRecord"/>), and announcing bytes that have not reached the
    /// file would send a reader to a half-written frame instead of a whole stale one.</para></summary>
    private void NoteRelease()
    {
        if (Physical is { } physical) _coherentAt = ++physical.ReleaseGeneration;
    }

    /// <summary>The READ-SIDE INVALIDATION, at the one point every physical read of this connector passes
    /// through (<see cref="NextFrame"/>): if a sibling connector has released a record to this physical file
    /// since this reader's buffer was filled, the buffer is discarded and the reader re-anchored at the file
    /// position indicator, so the next frame comes off the medium as it stands now (§2023:14.9.30.4 GR21 c/d,
    /// see <see cref="NoteRelease"/> for the derivation).
    /// <para>The anchor is the logical offset, never <c>BaseStream.Position</c>: a <see cref="StreamReader"/>
    /// buffers ahead, so the base position is the buffer-fill boundary. That is the same fact
    /// <see cref="SeekToRecord"/> is built on, and it is why a bare
    /// <c>DiscardBufferedData</c> would be wrong here, it would resume at the fill boundary and skip every
    /// record the buffer had already read ahead of.</para>
    /// <para>An over-length LINE SEQUENTIAL record's unread remainder (§2023:14.9.30.4 GR15 / NOTE 3) is untouched
    /// on purpose: it is part of a record already made available, and the line form's read position is already past
    /// its physical line, so re-anchoring neither loses it nor re-reads it.</para>
    /// <para>No sibling of the run unit truncates this file while this connector holds it open: from COBOL-2002 every cell of
    /// Table 19's two OUTPUT request rows is <i>Unsuccessful open</i> (§2023:14.9.27.4; §2023:9.1.13.9 GR1e), and at COBOL-85 an
    /// OPEN of a physical file another connector holds open answers '41' (§1985:VII.1.3.5).</para>
    /// <para>across run units there is no generation to compare, so a reader that may meet another run unit's
    /// writer re-anchors at every frame. The release generation is one run unit's memory; a
    /// writer in another run unit releases records this run unit never hears of, and its REWRITE of a record
    /// this reader buffered before the release would otherwise be served stale, which is exactly the lost update
    /// record locking exists to prevent (§2023:9.1.16: the lock a READ WITH LOCK takes after the other run unit's
    /// UNLOCK guards the record the file holds now, not a buffered image of it). Whether such a writer can exist
    /// is this connector's own §2023:9.1.15 file lock: only a lock that admits another writer
    /// (<see cref="HostFile.AdmitsAnotherWriter"/>, <c>SHARING WITH ALL OTHER</c>) lets one open the file,
    /// so every other posture keeps the one-refill-per-buffer read.</para></summary>
    private void EnsureReaderCoherent()
    {
        if (Physical is not { } physical) return;
        // At COBOL-85 no other run unit is owed (OtherConnectorsMayShare) and no sibling connector of this run unit can be open
        // on the file beside this one (§1985:VII.1.3.5's '41'), so the generation is all this reader compares.
        if (!AnotherRunUnitMayWrite && physical.ReleaseGeneration == _coherentAt) return;
        _coherentAt = physical.ReleaseGeneration;
        FillAgain();
    }

    /// <summary>The next read begins at the file position indicator, with nothing read ahead.</summary>
    private void FillAgain()
    {
        if (_reader is not { BaseStream.CanSeek: true } reader) return;
        reader.BaseStream.Seek(_codec.ReadPosition, SeekOrigin.Begin);
        reader.DiscardBufferedData();
    }

    /// <summary>Whether a run unit this one never hears of can be appending to the file or rewriting it.</summary>
    private bool AnotherRunUnitMayWrite => SharingFacilityInEffect && HostFile.AdmitsAnotherWriter(HostShare);

    /// <summary>The one spelling of this connector's READ handle: the INPUT and I-O arms of
    /// <see cref="OpenCore"/> are the same stream, and a second
    /// spelling would be a second answer to its encoding, its access and its <see cref="FileOptions"/>. The I-O
    /// arm asks for <see cref="FileAccess.ReadWrite"/> because §2023:14.9.35.4 GR3's REWRITE writes through this
    /// reader's <c>BaseStream</c>, and takes NO <see cref="FileOptions.SequentialScan"/> for the same reason: it
    /// seeks, and the sequential-access hint asks the host to evict what a seek comes back for.
    /// It carries <see cref="FileConnector.HostShare"/>, the posture the registry derived immediately before the
    /// OPEN body ran. The reader's buffer is the connector's input-output areas (ISO §2023:12.4.5.14.3 GR1;
    /// <see cref="IoAreaSizing.InputOutputAreaBuffer"/>): the handle beneath it holds none.
    /// <para>The channel is always LATIN-1, one char per medium byte, and the reader never sniffs a byte-order
    /// mark. A record's bytes are the record (§2023:14.9.30.4 GR13c) makes "the record" available;
    /// §2023:9.1.7.2 leaves a record sequential record's extent to what the implementor adds to the medium, and a
    /// fixed-length file adds nothing), so a first record whose bytes happen to be X'FFFE', X'FEFF' or X'EFBBBF',
    /// a PIC S9(4) COMP holding -2 is X'FFFE', is data, never an encoding switch. Detection would re-decode the whole
    /// file as UTF-16 or UTF-8: framing would count decoded chars, not bytes, and every byte anchor a REWRITE or a
    /// START uses would drift. The one byte-order-mark rule is the LINE SEQUENTIAL file's (DOC-A.1-115 (b)), and it
    /// is applied to the channel by <see cref="NextFrame"/> alone.</para></summary>
    private StreamReader OpenReader(bool creates)
    {
        // Under commit control the reader is built over the handle the connector keeps until the COMMIT or ROLLBACK,
        // from its start, and leaves it open at the CLOSE (HeldStream). An I-O OPEN of an
        // absent OPTIONAL file (GR17) creates it through that handle, which refuses a file made since the probe; every
        // other OPEN found the file present and takes it FileMode.Open, which refuses a file removed since.
        bool mustReplace = creates && Changes is { Changes.Removed: not null };   // the file that the transaction removes is there until the COMMIT
        var stream = CommitControlled
            ? HeldStream(creates && !mustReplace ? FileMode.CreateNew : FileMode.Open)
            : Medium.OpenConnectorStream(HostPath, FileMode.Open, HostAccess(Modes.Mode), HostShare,
                Modes.Mode == FileOpenMode.IO ? FileOptions.None : FileOptions.SequentialScan);
        var view = ViewOf(stream);
        StreamReader r;
        try
        {
            r = new StreamReader(view, Encoding.Latin1, detectEncodingFromByteOrderMarks: false, IoAreaSizing.InputOutputAreaBuffer(InputOutputAreas));
        }
        catch
        {
            view.Dispose();   // the areas could not be allocated: the handle must not outlive the failed OPEN
            throw;
        }
        TakeRegions(stream);
        if (mustReplace) NoteReplacement(view, FileMode.Create);
        // A brand-new handle has read nothing, so it agrees with the medium by construction.
        _coherentAt = Physical?.ReleaseGeneration ?? 0;
        return r;
    }

    /// <summary>The one spelling of this connector's WRITE handle: the OUTPUT arm
    /// (<see cref="FileMode.Create"/>) and the EXTEND arm (<see cref="FileMode.Append"/>), each <see cref="FileMode.CreateNew"/>
    /// instead when the OPEN creates the file from an absent presence probe. The role
    /// decides plain-versus-repositioning from the posture; this decides the newline, the encoding and the
    /// buffer, once. The writer's buffer is the connector's input-output areas (ISO §2023:12.4.5.14.3 GR1;
    /// <see cref="IoAreaSizing.InputOutputAreaBuffer"/>) (the handle beneath it holds none) so a
    /// connector that admits no other connector (<c>SHARING WITH NO OTHER</c>) releases its records to the medium as
    /// each area set fills, and one that may share the file with a reader or a writer at every release
    /// (<see cref="ReleaseRecord"/>).</summary>
    /// <param name="mode">The host mode.</param>
    /// <param name="isThere">The file that <see cref="FileMode.Create"/> replaces was found present: its records go once the handle is known to be on the file that the OPEN has locked.</param>
    private RecordWriter OpenWriter(FileMode mode, bool isThere = false)
    {
        // The file coded character set's strict encoding: every write arm refuses a record holding
        // a character with no byte image before it reaches this writer ('91' / '71'), so the exception fallback is
        // the guard that keeps that refusal the only answer, never Latin-1's silent '?'.
        FileAccess access = HostAccess(Modes.Mode);
        Stream stream;
        if (CommitControlled) stream = HeldWriteView(ref mode);   // over the kept handle
        else try { stream = OpenOnTheFile(access); }
        // A write-only file is not '37' to an OUTPUT open. The read half of a record-locking
        // writer's handle is the lock ANNOUNCEMENT's need (HostAccess), not the open mode's: OUTPUT creates the file,
        // so it has no records to read, and §2023:14.9.27.4 GR3's '37' is "insufficient authority … to open the file" for
        // the mode, the write this open asked for is the one the host grants. The connector then holds a write-only
        // handle: it cannot count records off the medium nor announce a presence the host refuses (EBADF is no
        // conflict, OfdRegionLocks), so NextRecordId numbers its records by the run unit's mint. EXTEND does not
        // take this arm: it numbers the records already in the file, which it cannot do without reading them.
        catch (UnauthorizedAccessException) when (Modes.Mode is FileOpenMode.Output && access != FileLockPosture.AccessOf(Modes.Mode))
        {
            access = FileLockPosture.AccessOf(Modes.Mode);
            stream = OpenOnTheFile(access);
        }
        RecordWriter w;
        try
        {
            w = new RecordWriter(BehindTheLastRecord(stream, mode), FileCharacterSet.Medium, IoAreaSizing.InputOutputAreaBuffer(InputOutputAreas),
                alone: !CommitControlled && !HostFile.AdmitsAnotherWriter(HostShare), join: _lineSequential && !CommitControlled ? JoinTo(HostFile.FileOf(stream)) : null);
        }
        catch
        {
            stream.Dispose();   // the areas could not be allocated: the handle must not outlive the failed OPEN
            throw;
        }
        TakeRegions(HostFile.FileOf(stream));
        if (stream is FileViewStream view) NoteReplacement(view, mode);   // the last step: an OPEN that is refused has changed nothing (§2023:14.9.27.4 GR25)
        return w;

        Stream OpenOnTheFile(FileAccess taken)
        {
            if (!isThere)
            {
                // Only this connector can write the file from here on: what stands at its end is read through its own handle when the look before found it unfinished, or the file has grown since.
                bool looksAgain = mode is FileMode.Append && _endFound is { } found && !HostFile.AdmitsAnotherWriter(HostShare) && found.End != found.Length;
                var opened = Medium.OpenConnectorWriteStream(HostPath, mode, looksAgain ? FileAccess.ReadWrite : taken, HostShare);
                if (looksAgain || mode is not FileMode.Append || _endFound is not { } before || HostFile.AdmitsAnotherWriter(HostShare) || HostFile.FileOf(opened) is { CanRead: true } || opened.Length == before.Length)
                    return opened;
                opened.Dispose();
                return Medium.OpenConnectorWriteStream(HostPath, mode, FileAccess.ReadWrite, HostShare);
            }
            var there = Medium.OpenConnectorWriteStream(HostPath, FileMode.Open, taken, HostShare);
            try
            {
                var file = HostFile.FileOf(there);
                RequireOneFile(file);
                HostFile.Empty(file);
                return there;
            }
            catch
            {
                there.Dispose();
                throw;
            }
        }
    }

    /// <summary><paramref name="stream"/>, whose records go behind the last one of the file. A file of records with a length word can end in one that its writer, which died, did not finish. It is cut off
    /// here, and by every later write that finds one (<see cref="SharedAppendStream.HoldTheEnd"/>).</summary>
    private Stream BehindTheLastRecord(Stream stream, FileMode mode)
    {
        if (stream is SharedAppendStream shared)
        {
            shared.LastRecord = new(Medium, HostPath, () => FormInTheFile, HostFile.IdentityOf(shared.Host.SafeFileHandle), _records);
            if (mode is FileMode.Append && _endFound is { } found && found.End < found.Length) shared.HoldTheEnd().Dispose();
        }
        else if (mode is FileMode.Append && stream is not FileViewStream && FormInTheFile is { Kind: RecordFormKind.Framed } form && HostFile.FileOf(stream) is { CanRead: true, CanSeek: true } file)
        {
            long length = file.Length, end = EndBehind(length);
            file.Position = end < length ? EndOfTheRecords.Cut(file, end, EndBehind, HostPath, () => file.Flush(flushToDisk: true)) : end;

            long EndBehind(long all) => _records.Of(EndOfTheRecords.Places(file), all, form);
        }
        return stream;
    }

    /// <summary>What this connector knows of the end of the records of the file that it adds to.</summary>
    private EndOfTheRecords _records = new();

    /// <summary>Where the OPEN EXTEND of a file of records with a length word found the end of the last whole one, and how long the file was; null when it did not look, or could not.</summary>
    private (long End, long Length)? _endFound;

    /// <summary>The endpoint on the host's region locks for the handle beneath this connector's reader or writer (its
    /// §2023:9.1.15 file lock) through which its §2023:9.1.16 record locks are published to other run units
    /// (<see cref="RecordLocks"/>). Made where the stream is opened, disposed (every byte it holds
    /// given back) where the stream is.</summary>
    private RegionLocks? _regions;

    /// <summary>Make the endpoint for the host stream just opened, <paramref name="host"/> (<see cref="FileLock"/>'s);
    /// an endpoint still held is given up first, belt-and-braces like <c>KeyedConnector.TakeFileLock</c>'s handle (the
    /// CLOSE and an abandoned OPEN already gave it up; no sibling's handle is ever rebuilt). Its
    /// writability is what the host granted the handle, never re-derived from the open mode.</summary>
    private void TakeRegions(FileStream host)
    {
        if (_regions is not null && ReferenceEquals(_regionsOn, host)) return;   // the kept handle's own endpoint, adopted with it
        _regions?.Dispose();
        _regions = HostRegionLocks.Open(host.SafeFileHandle, HostPath, writable: host.CanWrite);
        _regionsOn = host;
        PublishTheKeptRecordLocks();
    }

    /// <summary>The host stream <see cref="_regions"/> was made for.</summary>
    private FileStream? _regionsOn;

    /// <summary>Give the endpoint up with the handle it was made for.</summary>
    private void GiveUpRegions()
    {
        try { _regions?.Dispose(); }
        finally
        {
            _regions = null;
            _regionsOn = null;
        }
    }

    /// <inheritdoc/>
    /// <remarks>The host stream beneath the reader (INPUT, I-O) or the writer (OUTPUT, EXTEND) (the arms never hold
    /// both) read through <see cref="HostFile.FileOf"/>, because the repositioning writer's own
    /// <see cref="Stream.CanRead"/> is false over a read-write handle.</remarks>
    internal override FileStream? FileLock =>
        (_reader?.BaseStream ?? _writer?.BaseStream) is { } stream ? HostFile.FileOf(stream) : null;

    /// <inheritdoc/>
    /// <remarks>The sequential arm of the record-lock rule. §2023:9.1.16, <i>"While locked by a given file
    /// connector, a record is not accessible to another file connector in the same or a different run unit"</i>,
    /// is a rule of every organization, and a sequential record's lock identity is its ordinal, which every run
    /// unit computes alike (<see cref="LastReadRecordId"/>; <see cref="NextRecordId"/> for one a WRITE adds).</remarks>
    internal override RegionLocks? RecordLocks => _regions;

    /// <inheritdoc/>
    /// <remarks>A writer that sets RECORD locks also reads. A connector publishes the fact that
    /// it holds ANY record lock as a shared hold on one byte (<see cref="HostRegionLocks.LockPresenceByte"/>) so that
    /// several run units can announce it at once, and Linux refuses a shared lock through a descriptor that is not
    /// open for reading (<c>EBADF</c>): an OUTPUT or EXTEND writer that took the mode's bare WRITE access would hold
    /// its record locks with no announcement, and every other run unit's hot-path test
    /// (<c>GovernedStatement.NoRecordIsLocked</c>) would read the file as unlocked. Read is the one access the band
    /// admits beyond a mode's floor (<c>FileLockPostureDriftTests</c>), and only a connector that sets record locks
    /// under this open (<see cref="FileConnector.SharedPhysical"/>, <c>ConnectorShare.RecordLocksSetUnder</c>; a SHARING
    /// clause or phrase alone does not) asks for it. For OUTPUT the read is a
    /// PREFERENCE: a host that refuses it still grants the write (<see cref="OpenWriter"/>); for
    /// EXTEND it is a need, because the record ordinals a lock is published under are counted off the medium.</remarks>
    internal override FileAccess HostAccess(FileOpenMode mode) =>
        mode is FileOpenMode.Output or FileOpenMode.Extend && SharedPhysical is not null
            ? FileAccess.ReadWrite
            : base.HostAccess(mode);

    /// <summary>The count of records already in the physical file, in the framing this connector reads, the
    /// write-ordinal base a sharing-active <c>OPEN EXTEND</c> continues from (§2023:14.9.51.4 GR18: <i>"If there are
    /// records in the physical file, the first record written after the execution of the OPEN statement with
    /// the EXTEND phrase is the successor of the last record in the physical file"</i>; GR19 fixes the
    /// measurement point for the shared case: <i>"the added records follow the records present in the physical
    /// file when it was opened"</i>).
    /// <para>It is measured before this OPEN's own writer exists, and that ordering is a requirement,
    /// not an optimization. Measured from <c>OpenStatement.Attempt</c> after
    /// <c>FileConnector.Open</c> returned, it would take a second handle on a path this connector already held for
    /// WRITE: the line-sequential arm's <c>File.ReadLines</c> and the varying arm's three-argument
    /// <c>FileStream</c> both request <see cref="FileShare.Read"/>, which does not admit the outstanding Write
    /// access, so the operating environment would refuse, and, being outside <c>FileConnector.Open</c>'s try, the
    /// refusal would escape the run unit as an unhandled <c>IOException</c> rather than as an I-O status. Both halves
    /// are addressed here: the measurement happens where no second handle exists, and it happens inside the
    /// OPEN body, where §2023:14.9.27.4 GR25's <i>"the file is not affected"</i> and §2023:9.1.13.6 GR1's '30' are the
    /// only outcomes an unreadable file can have. GR19 permits the earlier point because an <c>OPEN EXTEND</c>
    /// writes nothing: the record count at the writer's creation and at the OPEN's completion are the same
    /// number.</para>
    /// <para>The stream is <see cref="HostFile.OpenAuxiliary"/> (the one role for a bookkeeping handle, share
    /// <see cref="FileShare.ReadWrite"/>) so the ordering above is belt and braces: a sibling connector of this
    /// run unit holding the same physical file under §2023:9.1.15 sharing cannot refuse it either.</para>
    /// <para>one count, bounded: the records whose frames START in [<paramref name="from"/>,
    /// <paramref name="to"/>), <paramref name="from"/> being a record boundary. The whole file
    /// (<c>0</c>, <see cref="long.MaxValue"/>) is the OPEN's count above; a sharing writer that locks the record it adds counts only the
    /// bytes added since its previous count (<see cref="NextRecordId"/>), with the same framing, so
    /// the two can never disagree about what a record is.</para>
    /// <para>The framing is the record form's (<see cref="RecordCodec.CountRecords"/>): a line sequential file counts
    /// its lines, a RECORD VARYING file walks its frames, a fixed-length one divides its length. <paramref name="indexWholeFile"/>
    /// takes the whole-file count of a RECORD VARYING file through its frame index, so the one pass both counts and leaves
    /// the backward READ's checkpoints (<see cref="FrameIndex.Extend"/>).</para></summary>
    private long CountRecords(long from, long to, bool indexWholeFile = false) =>
        to <= from ? 0 : _codec.CountRecords(from, to, indexWholeFile);

    // A varying file's records are length-framed on disk (the one RecordFraming 4-byte little-endian length
    // prefix per record, the same framing the keyed connectors' store uses; the physical format is
    // implementor-defined, §2023:13.18.43.4 GR2, and only self-consistency matters since producer and consumer run on
    // this connector). WRITE/REWRITE outside the VaryMin/VaryMax bounds is the GR14 '44'; a record-sequential
    // REWRITE must also match the replaced record's size (§2023:14.9.35.4 GR16).

    // ── The LINAGE logical page (ISO §2023:13.18.34 / §2023:14.9.51.4 GR25g, GR26-28) ────────────────────────────────
    // The page model, LINAGE-COUNTER, the end-of-page condition and the page travel are LinageControl's;
    // the connector keeps the I-O status those rules report through, and the two travel primitives the page moves the
    // device with (LinageControl.IDevice).

    /// <summary>This connector's LINAGE logical page (<see cref="LinageControl"/>): its model, LINAGE-COUNTER and the
    /// end-of-page condition of the most recent WRITE.</summary>
    internal LinageControl Linage { get; }

    void LinageControl.IDevice.AdvanceLines(int lines) => AdvanceLines(lines);

    void LinageControl.IDevice.WriteTravel(int lines) => WriteTravel(lines);

    /// <summary>A WRITE's successful completion: '00', carrying the exception-name of §2023:14.9.51.4 GR27a when the write caused
    /// an end-of-page condition (<see cref="LinageControl.EndOfPageCondition"/>). Every successful return of a WRITE arm that
    /// can travel a logical page goes through here.</summary>
    private string WriteSucceeded() => Linage.EndOfPageCondition is { } ec
        ? SetIoCondition(FileStatusCode.Success, ec)
        : Status = FileStatusCode.Success;

    /// <summary>ISO §2023:13.18.34.4 GR6b 1: establish the logical page model <i>"at the completion of an OPEN
    /// statement with the OUTPUT phrase"</i>, plus GR7 d)'s counter reset (<see cref="LinageControl.Begin"/>). Called by the
    /// registry after a successful OPEN OUTPUT, with the page the executing element's own LINAGE clause evaluates to. Returns
    /// the §2023:9.1.13.11 LINAGE value-rule status when §2023:13.18.34.4 GR6b's value rules are violated at the completion
    /// of the open, and <see langword="null"/> when they hold: <b>null, not '00'</b>, because the OPEN's own successful
    /// status is not always '00' ('05' for an absent OPTIONAL file, '07' for a phrase on a non-reel medium) and
    /// this evaluation has nothing to say about it.
    /// <para>From <see cref="DialectBehavior.LinageViolatingOpenLeavesFileOpen"/>'s edition (2002) a violation here does not un-open the connector: GR6 b) 2 pins the counter at 0 <i>"until the file
    /// is closed"</i> and makes <i>"all subsequent WRITE statements referencing the file"</i> re-raise, both of
    /// which presuppose an open file connector. What the OPEN reports is an unsuccessful I-O status (so the
    /// standard I-O exception processing of §2023:9.1.12 / §2023:14.9.49.4 GR6 sees it); what it leaves behind is an open
    /// connector with a broken page.</para></summary>
    public string? BeginLinagePage(LinagePage page)
    {
        bool conforms = Linage.Begin(page);
        TakePageSnapshot();   // the page a ROLLBACK of a covered file restores
        return conforms ? null : LinageViolationStatus();
    }

    /// <summary>The OPEN AN EDITION BEFORE <see cref="DialectBehavior.LinageViolatingOpenLeavesFileOpen"/>'s refuses.
    /// §1985:VII.4.3.4 GR1: "The successful execution of an OPEN statement determines the availability of the file
    /// and results in the file being in an open mode", and the status '90' this implementation gives a LINAGE value-rule violation
    /// is an implementor-defined condition of §1985:VII.1.3.5 GR5 (an unsuccessful statement) so at <c>--std 85</c> the file
    /// is not in an open mode afterwards: a WRITE is §1985:VII.1.3.5 GRL2.4 g)'s '48', a CLOSE its '42', and the connector is
    /// left exactly as an OPEN refused for any other reason leaves it. The registry asks this BEFORE the connector's OPEN body, so
    /// nothing is opened, created or truncated (§1985:VII.4.3.4 GR1: no availability is determined) and there is nothing to undo.
    /// Returns the OPEN's status ('90', with EC-I-O-LINAGE named) or <see langword="null"/> when the values conform. From 2002
    /// the OPEN succeeds into the broken page <see cref="BeginLinagePage"/> describes and this is not asked.</summary>
    internal string? RefuseOpenForLinage(LinagePage page) =>
        LinageControl.LinageValuesConform(page) ? null : LinageViolationStatus();

    /// <summary>The I-O status of an operation stopped by the §2023:13.18.34.4 GR6b 2 LINAGE value-rule violation:
    /// set with the exception-name that rule names, so §2023:9.1.13.1's status→EC correspondence (which has no entry
    /// for EC-I-O-LINAGE) does not answer in its place. See <see cref="FileStatusCode.LinageValueViolation"/> for
    /// the determination behind the value and <see cref="FileConnector.IoConditionName"/> for why the name
    /// travels beside it.
    /// <para>Every path out of a violation passes through here (the detecting operation's and every later
    /// WRITE's) so the end-of-page condition is cleared here and not in the page's evaluation: the latched
    /// WRITE never re-evaluates anything, and leaving the previous write's flag standing would let a stale
    /// end-of-page condition answer for it. §2023:14.9.51.4 GR27 makes an end-of-page WRITE successful, so an
    /// unsuccessful one has none by construction.</para></summary>
    private string LinageViolationStatus()
    {
        Linage.ClearEndOfPage();
        return SetIoCondition(FileStatusCode.LinageValueViolation, Exceptions.ExceptionCatalog.IoLinage);
    }

    /// <summary>The LINAGE operand values an OPEN OUTPUT reads (§2023:13.18.34.4 GR6b). The operands are program text, so their evaluation can
    /// set an exception condition to exist (a BASED operand with no address, a subscript out of range) and leave the statement; the I-O
    /// status is set "prior to the execution of any applicable exception processing statements" (§2023:9.1.13.1; §2002:9.1.12;
    /// §2014:9.1.12), so it is set here, as the condition passes: the status of a value-rule violation, with the page a violation leaves
    /// (<see cref="LinageControl.Break"/>). An evaluation <paramref name="beforeOpen"/> refuses the OPEN, and the connector is left closed
    /// (<see cref="RefuseOpenForLinage"/>). <see cref="Position"/> is the WRITE's twin.</summary>
    internal LinagePage PageAtOpen(Func<LinagePage> evaluate, bool beforeOpen)
    {
        try { return beforeOpen ? evaluate() : Linage.Evaluated(evaluate); }
        catch
        {
            if (!beforeOpen) TakePageSnapshot();   // as BeginLinagePage
            LinageViolationStatus();
            throw;
        }
    }

    /// <summary>The device travel of one WRITE, whichever kind of file it is: a logical page for a file with an
    /// established LINAGE page model, and the plain print stream (<see cref="Advance"/>, form feed included)
    /// otherwise. <paramref name="page"/> null = the FD has no LINAGE clause; a non-null page with
    /// no <see cref="LinageControl.HasLogicalPage"/> is a LINAGE FD opened in a mode that establishes no page, §2023:13.18.34.4
    /// GR6 b) 1 and GR7 d) name OPEN OUTPUT alone, and it too takes the plain stream.</summary>
    /// <returns><see langword="false"/> when the travel crossed a page boundary whose re-evaluated LINAGE values
    /// violate §2023:13.18.34.4 GR6b, the caller shall then abandon the rest of the WRITE (GR6 b) 2: <i>"it
    /// continues with the statement following the WRITE statement"</i>).</returns>
    private bool Position(int lines, Func<LinagePage>? page)
    {
        if (page is not { } pg || !(Linage.HasLogicalPage || Linage.Broken))
        {
            Advance(lines);
            return true;
        }
        try { return Linage.PositionOnLogicalPage(lines, pg); }
        catch when (Linage.Broken) { LinageViolationStatus(); throw; }   // the operands set an exception condition: the status is set as it passes (PageAtOpen)
    }

    /// <summary>Present one line on the current logical page: the record, preceded by the page's top margin
    /// when this is the first thing written on the page (§2023:13.18.34.4 GR4). Every record that reaches a
    /// LINAGE file's medium goes through here (a line sequential one too: its write is the same
    /// <see cref="WriteAdvancingRecord"/>), so a page's margin cannot be skipped by adding a write arm.
    /// <para>A presentation onto an OPEN line is an overprint. §2023:14.9.51.4 GR25e presents a
    /// BEFORE write's line <i>"before the representation of the printed page is advanced"</i>, so when an earlier
    /// write left its line open (an AFTER write's record, a plain WRITE's, a BEFORE ADVANCING 0's) no advance lies
    /// between the two and the new line is at the same vertical position as the open one, exactly as GR25 c)'s
    /// zero advance puts it. The device representation of "same vertical position" is the bare carriage return
    /// (docs/conformance "ADVANCING 0"), written here so every arm that presents (an AFTER, a BEFORE with any
    /// amount including PAGE, a report file's) gets it by construction; a presentation that follows
    /// <see cref="WriteTravel"/>'s own return finds the device already <see cref="DeviceLine.Returned"/> and writes
    /// no second one. A record with no characters (a print line of spaces, the report writer's page-feed carrier)
    /// overprints nothing and writes no return.</para>
    /// <para>A framed RECORD is presented with its frame: <paramref name="framed"/> is a RECORD
    /// VARYING record sequential print stream (<see cref="IsRecordPrintStream"/>), whose record keeps the
    /// <see cref="RecordFraming"/> head DOC-A.1-151 (a) gives every variable-length record sequential file. The head is
    /// part of the record, so it follows the overprint return and counts as characters on the line (a record of no
    /// characters still has its head).</para></summary>
    private void Present(string text, Func<LinagePage>? page, bool national, bool framed = false, RecordExtents? extents = null)
    {
        if (page is not null && Linage.HasLogicalPage) Linage.EmitTopMarginIfPending();
        // Before 2023 a line-framed record is presented as its own line, and nothing else: the delimiter
        // is the record's frame (LineDelimiterOnlyFrames), so the record and its delimiter are written whole, never an
        // overprint return before it nor an open line a later travel or the CLOSE would end.
        if (LineDelimiterOnlyFrames) { EmitRecordLine(text, national); return; }
        if (text.Length > 0 || framed)
        {
            if (_device == DeviceLine.Open) _writer!.WriteOverprint();   // GR25 e)/c): the same vertical position, from column 1
            if (framed) EmitFrameHead(MediumLength(text, national), extents);
            EmitRecord(text, national, fill: IsRecordPrintStream);
            _device = DeviceLine.Open;   // presented, not yet travelled past
        }
        else
        {
            EmitRecord(text, national);
            // A blank line is still a presented line (CLOSE ends it), but nothing stands after its text: the device is
            // at the line's start, so a following overprint finds nothing to return over (a stray CR would become data).
            if (_device == DeviceLine.Fresh) _device = DeviceLine.Returned;
        }
    }

    /// <summary>A sequential file connector for the physical file at <paramref name="hostPath"/>: line sequential when
    /// <paramref name="lineSequential"/>, record sequential otherwise; <paramref name="recordWidth"/> the record area's width,
    /// <paramref name="varyMin"/>/<paramref name="varyMax"/> the RECORD VARYING bounds (-1 for a fixed-length file), and
    /// <paramref name="recordDescribed"/> false for a report file, whose description has no record (<see cref="_recordDescribed"/>).</summary>
    public SequentialConnector(string hostPath, int recordWidth, bool lineSequential,
        int varyMin = -1, int varyMax = -1, bool recordDescribed = true)
        : base(hostPath, recordWidth, varyMin, varyMax)
    {
        _lineSequential = lineSequential;
        _codec = RecordCodec.For(lineSequential, Area.IsVarying, this);
        _recordDescribed = recordDescribed;
        _lineEnd = SelectLineEnd();
        Linage = new LinageControl(this);
    }

    /// <summary>Does this connector's FILE have a RECORD description that a READ will consume? A
    /// file description entry with record description entries does; a REPORT FILE's does not (§2023:13.4.5.3 SR8 lets
    /// a report file carry none, and §2023:9.1.22 makes its content the report writer's print lines), so the
    /// <see cref="RecordArea.Width"/> such a connector holds is the widest RD's line width, a figure that is not the
    /// length of any record. Every rule that compares the file's bytes with a record length asks this first
    /// (<see cref="NoticeIfLayoutDisagrees"/> is the one such rule today) so the next one cannot treat a
    /// line width as a record length either. Fixed at registration by the emitter's one record-less arm
    /// (<see cref="FileRegistration.RegisterReport"/>); never re-derived from the file's bytes.</summary>
    private readonly bool _recordDescribed;

    /// <summary>The LINE SEQUENTIAL LINE DELIMITER, Annex A.1 item 114, <c>docs/conformance</c>
    /// <c>DOC-A.1-114</c>: the host platform's newline (CR LF on Windows, LF on Linux and macOS). §2023:12.4.5.10.3
    /// GR2: <i>"Each record in a line sequential file is terminated by an implementor-defined line
    /// delimiter"</i>. The standard leaves it open, and this implementation follows GnuCOBOL, which writes a
    /// line sequential file in the C library's text mode, i.e. the host newline. The READ side accepts both
    /// forms on every host, see <c>LineRecordCodec.ReadPhysicalLine</c>.</summary>
    internal static readonly string LineSequentialDelimiter = Environment.NewLine;

    /// <inheritdoc/>
    protected override bool LineSequential => _lineSequential;

    /// <inheritdoc/>
    private protected override bool RecordsAreMediumBytes => Format is { CodeSet: not null };

    /// <summary>The one answer to "DOES THIS LINE-FRAMED FILE FOLLOW THE LINE SEQUENTIAL FILE'S RULES?":
    /// true for a line sequential connector of a COBOL-2023 compilation, where a WRITE drops the record's trailing
    /// spaces (§2023:14.9.51.4 GR21) and a READ pads a short line and continues a long one at the next READ
    /// (§2023:14.9.30.4 GR15); false for one of an earlier edition, whose file the line delimiter only frames
    /// (§1985:VII.2.8.4 GR1, <see cref="DialectBehavior.LineSequentialFileRules"/>). Both line arms ask it.</summary>
    private bool LineSequentialFileRules =>
        _lineSequential && DialectBehaviors.IsActive(DialectBehavior.LineSequentialFileRules, Edition);

    /// <summary>The other side of <see cref="LineSequentialFileRules"/>: a line-framed connector of an edition before
    /// 2023, whose file is a sequential file the line delimiter only frames (§1985:VII.2.8.4 GR1, "Any method used will not
    /// be reflected in the record area or the record size used within the program"). Its records keep their size on every
    /// write arm, its REWRITE is the sequential size rule (§1985:VII.4.5.4 GR10),
    /// and the delimiter is the record boundary alone, so the vertical positioning of an ADVANCING phrase or a LINAGE page
    /// has no image on its medium (<c>docs/conformance/7/DOC-A.1-150.md</c>): every record the WRITE
    /// statements release is one line, in WRITE order (§1985:VII.2.6.3 GR2, §1985:VII.4.7.4 GR12).</summary>
    private bool LineDelimiterOnlyFrames => _lineSequential && !LineSequentialFileRules;

    /// <summary>The line end of a RECORD SEQUENTIAL print stream that has neither a LINAGE clause nor a report
    /// description: a record sequential file written with an ADVANCING phrase. A line feed on every host
    /// (<see cref="SelectLineEnd"/> carries the determination).</summary>
    private const string RecordPrintLineEnd = "\n";

    /// <summary>Does the file description this connector was last opened under carry a LINAGE clause? Told by
    /// every OPEN (<see cref="OpenStatement"/>) from the executing element's LINAGE
    /// operands (the same <c>page</c> argument that carries the operand values) because a LINAGE clause is a
    /// property of the file description and an EXTERNAL file is described by every element that declares it.</summary>
    internal bool HasLinageClause { private get; set; }

    /// <summary>The line END of this connector's medium, selected once per OPEN and written down as the
    /// three-way mapping it is (<c>docs/conformance</c> DOC-A.1-146 (c′), DOC-A.1-159).
    /// <list type="bullet">
    /// <item>A LINE SEQUENTIAL file: <see cref="LineSequentialDelimiter"/> (item 114).</item>
    /// <item>A file with a LINAGE clause, and every REPORT file (a line sequential one included): the host
    /// newline too. ISO leaves a record's on-medium form to the implementor (§2023:9.1.7.2; §2023:13.4.5.4 GR4 for the
    /// report writer's logical record), so the rule for implementor-defined behavior decides, and GnuCOBOL 3.2 reclassifies
    /// both as LINE SEQUENTIAL (<c>parser.y</c>) and writes them in the C library's text mode.</item>
    /// <item>Any other RECORD SEQUENTIAL print stream, a file written with an ADVANCING phrase: a line feed on
    /// every host (<see cref="RecordPrintLineEnd"/>). GnuCOBOL keeps it a binary sequential file and writes
    /// <c>\n</c>. Its bare carriage return for ADVANCING 0 and its form feed for ADVANCING PAGE are controls, not
    /// line ends, so they are written as they are (§2023:14.9.51.4 GR25 c) and h)).</item>
    /// </list>
    /// Every line this connector ends, a record's delimiter, an ADVANCING or LINAGE line, a margin or page-fill
    /// line, the CLOSE of an open line, writes exactly this, so they are the same bytes on one file.</summary>
    private string SelectLineEnd() => IsRecordPrintStream ? RecordPrintLineEnd : LineSequentialDelimiter;

    /// <summary>Is this connector's medium a RECORD sequential print stream, the one predicate of the shape both
    /// <see cref="SelectLineEnd"/> and <see cref="WriteAdvancingRecord"/> ask: a RECORD
    /// SEQUENTIAL file with a record description and no LINAGE clause, written with an ADVANCING phrase. Such a file
    /// is a binary sequential file, so its records keep their §2023:13.18.43.4 GR6 / GR13 size and their
    /// <see cref="RecordFraming"/> frame while the print controls travel between them. A LINE SEQUENTIAL file, a
    /// file with a LINAGE clause and a REPORT file (no record description) are the other arms: GnuCOBOL 3.2
    /// reclassifies the last two LINE SEQUENTIAL (<c>parser.y</c>), so §2023:14.9.51.4 GR21's trailing-space strip applies
    /// to all three, as on a plain line sequential file.</summary>
    private bool IsRecordPrintStream => !_lineSequential && _recordDescribed && !HasLinageClause;

    /// <summary>A RECORD sequential print FILE is not READ back (<c>docs/conformance</c> DOC-A.1-146 (c′)): a
    /// RECORD SEQUENTIAL file whose description has a LINAGE clause, or that a WRITE with the ADVANCING phrase of the program
    /// names (<see cref="AdvancingDeclared"/>, executed or not), carries its print controls between its records
    /// and, under a LINAGE clause, records less their trailing spaces. Nothing on the medium marks where one record ends and a
    /// control begins, so a READ cannot return the records as they were placed (§1985:VII.2.6.3 GR2, "a record is identified by
    /// a predecessor-successor relationship established when the record is placed into the file"). The file therefore does
    /// not support read operations, and OPEN INPUT and OPEN I-O of it are '37' (<see cref="FileConnector.SupportsReadOperations"/>).
    /// A LINE SEQUENTIAL file is not one: each line is a record (§2023:9.1.7.2). Another file description that names the same
    /// physical file with neither is not a print file, and reads its bytes as §2023:9.1.13.2 items 3, 5 and 7 allow.</summary>
    private bool IsRecordSequentialPrintFile => !_lineSequential && (AdvancingDeclared || HasLinageClause);

    /// <inheritdoc/>
    private protected override bool SupportsReadOperations => !IsRecordSequentialPrintFile;

    /// <summary>This connector's one line end for the current open (<see cref="SelectLineEnd"/>).</summary>
    private string _lineEnd;

    /// <inheritdoc/>
    /// <remarks>Both §2023:9.1.7.2 types of sequential file (record sequential and line sequential) record this
    /// one organization, because §2023:9.1.6 names exactly three ("There are three organizations: sequential,
    /// relative, and indexed") and the delimiter that separates the two types is §2023:9.1.6's separately listed
    /// <i>record delimiter</i>, not a fourth organization. Neither sequential format RECORDS this organization
    /// on the medium (a fixed-length record sequential file is plain bytes and a line sequential file is plain
    /// text) so it is never compared either; see <see cref="FixedAttributeConflict"/>.</remarks>
    protected override string DeclaredOrganization => FixedFileAttributes.Sequential;

    /// <inheritdoc/>
    /// <remarks>The sequential ORGANIZATION's whole §2023:14.9.27.4 GR10 answer, and it is one question: does a
    /// RECORD VARYING record-sequential file's own record-length framing PARSE? Nothing else about a sequential
    /// file is recorded on the medium to be contradicted.
    /// <list type="bullet">
    /// <item><b>Fixed-length record sequential: nothing.</b> §2023:9.1.7.2: "In record sequential files the length
    /// of each record is determined by any information the implementor may add to the record on the physical
    /// storage medium (such as record length headers)", and this processor adds none to a fixed-length one. The
    /// file is plain bytes and states no §2023:9.1.6 attribute at all.</item>
    /// <item><b>Line sequential, nothing.</b> §2023:9.1.7.2: "In line sequential files the length of each record is
    /// determined by the number of characters between the preceding line delimiter and the following line
    /// delimiter or the end of file if no line delimiter is present". Delimiters encode no attribute, and the
    /// file being plain text is the interchange property the shape exists for.</item>
    /// <item><b>RECORD VARYING record sequential, the prefix.</b> The 4-byte length prefix IS §2023:9.1.7.2's
    /// "record length header", so a file whose first prefix names more bytes than the file holds is not a framed
    /// file and the declared variable record type contradicts the medium: '39'
    /// (<see cref="RecordFraming.StreamFramingParses"/> carries the rule and its boundaries).</item>
    /// </list>
    /// <para>the RECORD sizes are not compared, ON ANY SEQUENTIAL FILE, and that is a determination rather
    /// than an omission. §2023:9.1.13.2 answers every disagreement a sequential re-read can produce with a successful
    /// completion, item 3's '04' ("A READ statement is successfully executed but the physical record from the
    /// file is shorter than or longer than the minimum or maximum length of records allowed for the fixed file
    /// attributes for that file"), item 5's '06' and item 7's '09', and writing a print, report or extract file
    /// and reading it back under a different record description is exactly the idiom those three exist for, so a
    /// validated record size would refuse conforming programs. <see cref="RecordLayoutNotice"/> is the one
    /// mechanism for the arithmetic case, and it leaves the I-O status alone.</para>
    /// <para>There is one attribute the physical file itself states: its ORGANIZATION, when it is a keyed store.
    /// The questions above ask what this organization's format records; a relative or indexed
    /// store records its own organization in its meta pages (<see cref="IsKeyedStore"/>, the §2023:9.1.6
    /// fixed file attributes), and §2023:12.4.5.10.3 GR1 says what that attribute means, <i>"The file
    /// organization is established at the time a physical file is created and cannot subsequently be
    /// changed."</i> An OPEN that would let this connector WRITE into such a file, <c>I-O</c> (whose REWRITE
    /// would overwrite the meta pages, after which the file opens only with '30' or '39' under its own description) and
    /// <c>EXTEND</c> (whose records would follow the store's pages as bytes no store can parse), is therefore the file
    /// attribute conflict, '39'. <c>INPUT</c> changes nothing and stays unvalidated (in GnuCOBOL's spirit), and <c>OUTPUT</c> never reaches this question: it creates a new physical file, which
    /// establishes an organization afresh (§2023:14.9.27.4 GR18). The meta-page read is the same bounded auxiliary open
    /// <c>KeyedConnector.FixedAttributeConflict</c> takes, paid only by the two writing modes.</para></remarks>
    protected override bool FixedAttributeConflict() =>
        // Content that the run unit's transaction has replaced has the attributes its OPEN gave it, and not those of the bytes that the file still holds.
        Changes is not { Changes.Replaced: not null }
        && ((Area.IsVarying && !_lineSequential && IsSoBetweenWrites(() => !RecordFraming.StreamFramingParses(StoredAt, FormInTheFile, adds: Modes.Mode is FileOpenMode.Extend)))
        || (Modes.Mode is FileOpenMode.IO or FileOpenMode.Extend && IsKeyedStore(StoredAt))
        || (Modes.Mode is FileOpenMode.Extend && !Area.IsVarying && EndsInsideARecord()));

    /// <summary>Whether <paramref name="path"/> holds a paged store of the engine (a RELATIVE or INDEXED file, or the message
    /// control system's store): the paged store of the keyed store engine, whose meta pages say what the file is, damaged or not (<see cref="FileConnector.StoreFormatAt"/>). A file in
    /// any other layout is not a store this build can interpret, so it is bytes like any other file.</summary>
    private static bool IsKeyedStore(string path) =>
        StoreFormatAt(path, out _) is Store.StoreFormat.Described or Store.StoreFormat.Damaged or Store.StoreFormat.Message;

    /// <summary>§2023:14.9.6.4 GR2a: <i>"A file whose input or output medium is such that the concepts of rewind
    /// and units have no meaning."</i> A sequential connector holds one <see cref="FileConnector.HostPath"/> on
    /// mass storage; there is no reel, unit or volume behind it. Forced, not chosen: §2023:9.1.13.2 GR6 defines
    /// the '07' this connector reports for the NO REWIND and REEL/UNIT phrases as the status of a CLOSE that
    /// <i>"references a physical file on a non-reel/unit medium"</i>, and Table 14 prints symbol g only in the
    /// Non-unit column (documented at `docs/conformance` §7, A.1 item 24).</summary>
    public override PhysicalFileCategory Category => PhysicalFileCategory.NonUnit;

    // ── OPEN / CLOSE ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The sequential OPEN body (ISO §2023:14.9.27 / §2023:9.1.13.4): the shared preamble/guards, the one
    /// presence probe behind <paramref name="presence"/>, and §2023:14.9.27.4 GR3's '37' all live on
    /// <see cref="FileConnector.Open"/>.</summary>
    protected override string OpenCore(FileOpenMode mode, FilePresence presence)
    {
        _printControl = false;
        _device = DeviceLine.Fresh;
        _lineEndOwed = _lineEndWritten = _lineEndedAhead = false;
        _lastReadAdded = null;
        _openLineEnd = null;
        _lineEnd = SelectLineEnd();   // the registry told HasLinageClause before this OPEN's body ran
        _codec.Open();   // at the start of this open's physical file, a RECORD VARYING file's frame index new
        _readOrdinal = 0;
        _startEstablished = false;
        // Cleared by every OPEN, so a COBOL-85 REVERSED opening cannot outlive itself: the phrase belongs to
        // the OPEN statement that wrote it, and ReversedPhraseEffect re-establishes it after this body runs.
        // Without this, `OPEN INPUT F REVERSED. CLOSE F. OPEN INPUT F.` would read backward.
        Reversed = false;
        _reversedRecordCount = 0;
        _reversedInapplicable = false;
        // §2023:9.1.16 record-lock identity: this connector has released nothing yet. The mint lives on the shared
        // physical-file state, and only the OUTPUT and EXTEND arms below touch it: INPUT and
        // I-O release no records through this connector and shall not disturb another connector's numbering.
        (_records, _endFound) = (new(), null);
        _countedTo = 0;      // …and a sharing writer has counted nothing of the medium yet
        _recordsBefore = 0;
        // Table 18's "file is available" / "file is unavailable" axis. The base has already answered
        // §2023:14.9.27.4 GR3, so on every mode that consults this an Unauthorized probe has become '37' and can
        // never be read here as "unavailable".
        bool exists = presence is FilePresence.Present;
        // A creation decided on an absent probe takes a handle that refuses a file made since, so it never replaces one that is not this OPEN's; the OPEN is then made again
        // over the file that stands (FileConnector.Open). Not for an OUTPUT whose presence the host could not tell (Unauthorized, an
        // unlistable directory): the file may be there, and OUTPUT replaces it.
        bool absent = presence is FilePresence.Absent;
        {
            switch (mode)
            {
                case FileOpenMode.Input:
                    if (!exists)
                    {
                        if (!IsOptional) return FileStatusCode.FileNotFound;
                        OptionalAbsent = true;                 // positioned at EOF (ISO §2023:9.1.13.2 item 5b)
                        return FileStatusCode.OptionalFileNotFound;
                    }
                    // The §2023:9.1.15 file lock this connector's handle carries is derived (by FileLockPosture,
                    // from the arbitrated sharing mode and the connectors Table 19 has already admitted on this
                    // physical file) and handed down by the registry as HostShare. It is never
                    // decided here: the Table-19 registry is the in-run-unit arbiter and the handle's share mode
                    // is the file lock against other run units, and a boolean cannot be both.
                    _reader = OpenReader(creates: false);
                    NoticeIfLayoutDisagrees();
                    // OPEN INPUT … REVERSED: the count its position needs is taken here, inside the OPEN's try,
                    // so a host failure is this OPEN's '30' (see _reversedRecordCount).
                    if (ReversedRequested)
                    {
                        // §1985:VII.4.3.4 GR10: a medium that cannot be positioned ignores the phrase (see _reversedInapplicable).
                        if (_reader.BaseStream.CanSeek && _codec.PositionsByOrdinal) _reversedRecordCount = CountRecords(0, long.MaxValue, indexWholeFile: true);
                        else _reversedInapplicable = true;
                    }
                    break;

                case FileOpenMode.Output:
                    // Table 19 admits an incoming EXTEND/I-O against a connector already open in the OUTPUT mode
                    // (its existing-side column group is `extend I-O output`), so the OUTPUT writer takes the
                    // same posture-derived role the EXTEND writer does: a second writer is possible here too.
                    _writer = OpenWriter(absent ? FileMode.CreateNew : FileMode.Create, exists);
                    // OPEN OUTPUT truncates, so the physical file holds no records and the shared mint restarts
                    // at 0. §2023:14.9.51.4 GR17 is the sequential-organization rule for it: "The successor
                    // relationship of a sequential file is established by the order of execution of WRITE
                    // statements when the physical file is created", a creation starts the relationship over,
                    // so the first record released is ordinal 1. (§2023:9.1.15 GR3 does not admit output as a
                    // concurrent mode, so no other connector is numbering against this file at the time.)
                    if (SharedPhysical is { } outShared) outShared.ReleasedOrdinal = 0;
                    break;

                case FileOpenMode.Extend:
                    if (!exists && !IsOptional) return FileStatusCode.FileNotFound;
                    // A fixed-length file that is no whole number of records was refused before this body (FixedAttributeConflict). A RECORD
                    // VARYING file whose framing agrees with the description and that is damaged at its end is the permanent error
                    // its READ answers (§2023:9.1.13.6 GR1). An unfinished record there is no damage: it is cut off (BehindTheLastRecord), by the COMMIT where the file is under commit control.
                    if (exists && Area.IsVarying && !_lineSequential && Changes is not { Changes.Replaced: not null } && EndsInsideARecord()) return FileStatusCode.PermanentError;
                    _lineEndOwed = exists && _lineSequential && (_lineEndLacking = WithCountingStream(WhatTheLastLineLacks)).Length > 0;   // before the writer's handle, as the count below
                    // the write-ordinal base is measured here, before the writer handle exists. §2023:14.9.51.4 GR19 ("the added records follow the records present in the physical
                    // file when it was opened") is what makes this point the right one, and an OPEN EXTEND
                    // writes nothing, so the count is the same number the completed OPEN would have seen. See
                    // CountRecords for why the ORDER, not merely the share mode, is the fix.
                    // What it seeds is the PHYSICAL FILE's mint, not a base of this connector's own: a second connector extending the same file measures the same physical file and
                    // writes the same number, and from then on the two share one ascending sequence. A file
                    // that is not there holds no records, so the mint is 0. A connector whose file lock admits
                    // another writer counts its ordinals off the medium instead (NextRecordId), and every writer Table 19 admits beside it does the same, so no
                    // mint is read and none is measured.
                    if (SharedPhysical is { } extShared && !HostFile.AdmitsAnotherWriter(HostShare))
                        extShared.ReleasedOrdinal = exists ? CountRecords(0, long.MaxValue) : 0;
                    // Not FileMode.Append through OpenConnectorStream. .NET's Append seeks
                    // to the end once, at open; under §2023:9.1.15 sharing two connectors then anchor at the same
                    // offset and the later flush lands on top of the earlier record.
                    // HostFile.OpenConnectorWriteStream is the role that knows the difference, and it reads the
                    // difference off the posture (a handle whose file lock admits another writer gets the
                    // repositioning stream) so a clause-less pair the arbiter permits is covered by the same
                    // rule as a SHARING WITH ALL OTHER pair.
                    _writer = OpenWriter(absent ? FileMode.CreateNew : FileMode.Append);   // an absent OPTIONAL file is created (GR17)
                    if (!exists && IsOptional) return FileStatusCode.OptionalFileNotFound;
                    break;

                case FileOpenMode.IO:
                    // I-O permits both READ and REWRITE on the one open connector (ISO §2023:14.9.35.4 GR3, REWRITE
                    // requires open mode I-O; its format-1 contract replaces the record retrieved by the last
                    // successful READ in place), so the underlying stream must open ReadWrite, Rewrite's
                    // seek-and-write path writes through the reader's BaseStream. An absent non-optional file
                    // is 35; an optional one is created (05).
                    // §2023:14.9.27.4 GR17: an absent OPTIONAL file opened I-O is created (as if OPEN OUTPUT then CLOSE),
                    // then opened I-O like an existing file, so it always ends with a ReadWrite _reader and the FPI is
                    // effectively 1 (GR14). A first READ then finds no record → AtEnd '10' (§2023:14.9.30.4 GR21 rule e + GR24),
                    // not '47' (which is only for a connector not open in input/I-O, §2023:9.1.13.7 GR7). OPEN still
                    // returns '05'. No OptionalAbsent needed: the file now physically exists (empty).
                    if (!exists && !IsOptional) return FileStatusCode.FileNotFound;
                    // create empty, then close: an auxiliary handle, not the connector's stream
                    // (under commit control the kept handle OpenReader takes creates it: HeldStream)
                    if (!exists && !CommitControlled) using (Medium.OpenAuxiliary(HostPath, FileMode.CreateNew, FileAccess.Write)) { }
                    // ReadWrite access and no FileOptions.SequentialScan for this mode, both decided once, in
                    // OpenReader, the one spelling of the read handle.
                    _reader = OpenReader(creates: !exists);
                    NoticeIfLayoutDisagrees();
                    if (!exists && IsOptional) return FileStatusCode.OptionalFileNotFound;
                    break;
            }
            // ISO §2023:13.18.34.4 GR6b 1 reads the operand values "at the completion of an OPEN statement with the
            // OUTPUT phrase", so the page model is established by the registry's OPEN dispatch once this body has
            // succeeded (OpenStatement.Attempt → BeginLinagePage), with the page the executing element's
            // LINAGE clause evaluates to, which is why it cannot be read from connector state here.
            TakePageSnapshot();
            return FileStatusCode.Success;
        }
    }

    /// <inheritdoc/>
    /// <remarks>The sibling of <see cref="CloseCore"/>'s stream disposal, for the OPEN that never became one.
    /// §2023:9.1.15 establishes a file lock on <i>"The successful opening of a file"</i>, so a body
    /// that opened its reader or writer and then failed (or threw into <c>FileConnector.Open</c>'s catch, where
    /// the result is '37' or '30') shall not leave the handle behind: <c>Close()</c> answers '42' for a
    /// connector that is not open and would never dispose it. An arm that fails after opening its stream (a host
    /// refusal while a REVERSED open counts the records, say) reaches this.</remarks>
    protected override void AbandonOpen()
    {
        // Both handles go whatever either disposal throws: a writer whose final flush is refused would otherwise
        // leave the reader held, a file lock no COBOL statement can remove (the reason for this
        // member), and FileConnector.Open reports the refusal as nothing more than the OPEN's own status. The region
        // endpoint goes first, while the handle it holds its bytes through is still open (HandleRegionLocks: a byte is
        // never left to the handle's close).
        if (CommitControlled)
        {
            // The reader and writer leave the kept handle open; the handle goes back to the kept state the CLOSE left, or away
            // when this OPEN took it (§2023:14.9.27.4 GR25: "the file is not affected").
            try
            {
                try { _reader?.Dispose(); }
                finally { _writer?.Dispose(); }
            }
            finally
            {
                _reader = null;
                _writer = null;
                AbandonHeld();
            }
            return;
        }
        try { GiveUpRegions(); }
        finally
        {
            try { _reader?.Dispose(); }
            finally
            {
                try { _writer?.Dispose(); }
                finally { _reader = null; _writer = null; }
            }
        }
    }

    /// <summary>Report a fixed-length record-sequential file whose byte length is not a whole multiple of its
    /// record length (<see cref="RecordLayoutNotice"/>): the arithmetic proof that the file's layout and the
    /// record description disagree, raised at OPEN rather than at the trailing '04' a program may never inspect.
    /// Called on every mode that consults an existing file's bytes: INPUT, I-O and EXTEND. OUTPUT is excluded
    /// because it truncates: whatever the file held is discarded, so nothing can disagree.
    /// Excluded, because a differing physical length is NORMAL for them: LINE SEQUENTIAL (records are delimited,
    /// §2023:9.1.13.2) and RECORD IS VARYING (each record carries its own length prefix, so a mismatch is detected
    /// per record, §2023:14.9.30.4 GR14). Excluded too: a REPORT FILE, which has no record description to disagree
    /// with, its <see cref="RecordArea.Width"/> is the widest RD's line width and its bytes are print lines with their
    /// terminators and spacing (<see cref="_recordDescribed"/>). Excluded last: a RECORD sequential print FILE
    /// (<see cref="IsRecordSequentialPrintFile"/>), whose print controls between its records make its length no multiple of the
    /// record by construction; only EXTEND reaches the question for one, INPUT and I-O being '37'.</summary>
    private void NoticeIfLayoutDisagrees()
    {
        if (LayoutDisagrees(out long length)) RecordLayoutNotice.Report(HostPath, length, FixedRecordLength);
    }

    /// <summary>The question <see cref="NoticeIfLayoutDisagrees"/> reports and an OPEN EXTEND is refused for.</summary>
    private bool LayoutDisagrees(out long length)
    {
        length = 0;
        var form = FormInTheFile;
        if (form.Kind is not RecordFormKind.Fixed) return false;
        try
        {
            // No existence test at all, not FileInfo.Exists (which swallows an access error into "no file"
            // exactly as File.Exists does) and not HostFile.Probe (a second syscall for an
            // answer the very next one already gives). HostFile.LengthOf raises FileNotFoundException for an
            // absent file and UnauthorizedAccessException for a refused one, and both catches below mean the
            // same thing here: no notice. A notice is never worth failing an OPEN over.
            length = CommitControlled ? WithCountingStream(static view => view.Length) : HostFile.LengthOf(HostPath);
            return form.LackingBehind(length) > 0;
        }
        catch (IOException) { return false; }              // absent, or unreadable: either way, nothing to report
        catch (UnauthorizedAccessException) { return false; }
    }

    /// <summary>The sequential CLOSE body (ISO §2023:14.9.6). A print stream whose last line is still unterminated,
    /// an AFTER write's record, presented after its advance (§2023:14.9.51.4 GR25f), is ended with one line
    /// terminator; a stream whose last travel already ended the line (a BEFORE write, GR25 e)) gets none
    /// (<see cref="_device"/>). The report writer's lines are AFTER-placed and reach this same
    /// CLOSE. The not-open guard lives on <see cref="FileConnector.Close"/>.</summary>
    protected override string CloseCore()
    {
        try
        {
            // An unterminated line (an AFTER write's record) is ended here; a line some travel already ended
            // gets nothing.
            if (_device != DeviceLine.Fresh)
            {
                if (_writer is { } writer) EndTheOpenLine(writer);
                _device = DeviceLine.Fresh;
            }
            _writer?.Flush();   // the records land before the bytes that guard them are given back; a refusal maps to '30' (§2023:9.1.13.6 GR1)
        }
        finally
        {
            // The region endpoint goes first, every byte it holds unlocked while the handle is still open (HandleRegionLocks:
            // never left to the handle's close, which a fork's copy of the descriptor outlives); §2023:9.1.15, the
            // CLOSE removes the file lock. Whatever the outcome, the streams never survive the CLOSE: a stale disposed
            // _writer after a reopen-for-INPUT would take the WRITE arms. OptionalAbsent (the FPI's "not
            // present" state) does survive: §2023:14.9.6.4 GR6; the next OPEN resets it.
            // Under COMMIT control the CLOSE keeps the handle, its endpoint and its file lock (§2023:14.9.6.4 GR9, §2023:9.1.15,
            // §2023:14.9.7.4 GR4) until the COMMIT or ROLLBACK (ReleaseKept): the reader and the
            // writer leave it open.
            bool keep = CloseKeepsLocks;
            try { if (!keep) GiveUpRegions(); }
            finally
            {
                try
                {
                    _reader?.Dispose();
                    _writer?.Dispose();   // a flush failure here maps to '30' on FileConnector.Close (§2023:9.1.13.6 GR1)
                }
                finally
                {
                    _reader = null;
                    _writer = null;
                    Linage.EndLinagePage();   // …and neither does the logical page, see LinageControl.EndLinagePage
                    if (keep) KeepHeld();
                }
            }
        }
        return FileStatusCode.Success;
    }

    // ── The line sequential character set (ISO Annex A.1 item 115) ───────────────────────────────────────────

    /// <summary>The one line-character-set test of a record area, shared by every direction so READ and WRITE
    /// can never disagree about what a line sequential character is: §2023:14.9.30.4 GR16 answers it
    /// with '09' on a successful READ, §2023:14.9.51.4 GR23 and §2023:14.9.35.4 GR17d with '71' on an unsuccessful
    /// WRITE / REWRITE. False for a record sequential file: all three rules are organization-scoped ("for a
    /// line sequential file"), and a record sequential record is plain bytes that must round-trip byte-exact.
    /// The set and its Annex A.1 item 115 derivation live in <see cref="LineSequentialCharacterSet"/>.
    /// <para>The subject is the record area, which is what all three rules name, not the trimmed image a line
    /// sequential WRITE presents, and not the length-limited prefix a varying record transfers. Trailing area
    /// positions are spaces, which are in the set, so the wider subject cannot manufacture a status; a character
    /// outside the set anywhere in the area is what the rules ask about.</para>
    /// <para>The set's alphanumeric ceiling is the file's coded character set, so the connector's CODE-SET
    /// conversion travels with the question: a character a STANDARD-1 CODE-SET cannot represent
    /// is '71' on the WRITE, exactly as '91' on every other organization, and a medium byte outside that set is
    /// '09' on the READ.</para>
    /// <para>A file whose CODE-SET converts item by item (<see cref="Format"/>, <see cref="NamedItems"/>) asks of the record on the
    /// medium, the bytes of the items no alphabet converts included: the native character of each byte is in the alphabet's set. That is what a
    /// READ of the line asks, so a record is refused exactly when its READ would answer '09'.</para></summary>
    private bool RecordAreaOutsideLineCharacterSet(ReadOnlySpan<char> recordArea, bool national)
    {
        if (!_lineSequential) return false;
        if (Format is { CodeSet: { } converted }) return MediumOutside(recordArea.ToString(), converted);
        if (!national && NamedItems is { } items)
            return RecordDataHasCharacterWithoutByteImage(recordArea, national)
                || MediumOutside(MediumData(recordArea.ToString(), national), items.CodeSet);
        return LineSequentialCharacterSet.HasCharacterOutside(recordArea, national, CodeSet);

        static bool MediumOutside(string medium, CodeSetConversion codeSet) =>
            LineSequentialCharacterSet.HasCharacterOutside(codeSet.ToNative(medium), national: false, codeSet);
    }

    // ── CODE-SET with no record description entry (ISO §2023:13.18.13.4 GR4) ─────────────────────────────────────

    /// <summary>The entries of the WRITE FROM and REWRITE FROM operands whose description is "the record description used for conversion" of a file with a CODE-SET
    /// clause and no record description entry (§2023:13.18.13.4 GR4), or null. A statement whose operand holds only items of usage display names none: every
    /// character of its record is converted, which is what <see cref="FileConnector.CodeSet"/> does with a record.</summary>
    internal RecordFormat? OperandItems { get; set; }

    /// <summary>The entry the WRITE or REWRITE now executing converts its record by, with the file's alphabet; null when the record is converted whole. A READ
    /// names none: its record is that of "one record description entry describing an alphanumeric group item" (§2023:14.9.30.4 GR6).</summary>
    private (RecordPlan Plan, CodeSetConversion CodeSet)? NamedItems => _itemsToConvert is { } plan && CodeSet is { } codeSet ? (plan, codeSet) : null;

    /// <summary>The plan of the record the WRITE or REWRITE now executing sends, by the entry of its FROM operand (<see cref="NamedItems"/>).</summary>
    private RecordPlan? _itemsToConvert;

    /// <summary>Set <see cref="NamedItems"/> for the statement that sends <paramref name="image"/>, the whole record before any length is given it.</summary>
    private void NameItems(string image, RecordExtents? extents) =>
        _itemsToConvert = OperandItems is { } entries && NamedOperandEntry is { } entry && CodeSet is not null
            ? entries.PlanToConvert(entry, image, extents, fixedForm: !Area.IsVarying) : null;

    /// <summary>The storage-medium form of a record's data: <see cref="FileConnector.ToMedium(string, bool, bool)"/>, or the conversion by the statement's named entry.</summary>
    private string MediumData(string data, bool national, bool fill = true) =>
        NamedItems is { } items ? RecordFormat.ItemsToMedium(items.Plan, data, national, items.CodeSet) : ToMedium(data, national, fill);

    /// <summary><see cref="FileConnector.RecordHasCharacterWithoutByteImage"/>, asked of each item in the set it is written in.</summary>
    private bool RecordDataHasCharacterWithoutByteImage(ReadOnlySpan<char> record, bool national) =>
        NamedItems is { } items
            ? RecordFormat.ItemsHoldCharacterWithoutImage(items.Plan, record, national, items.CodeSet)
            : RecordHasCharacterWithoutByteImage(record);

    /// <summary>The alphanumeric space of the record images this connector fills and strips: the medium's for a record already translated
    /// (<see cref="ExternalRecord"/>), else the native one, which <see cref="MediumData"/> converts with the record.</summary>
    private char RecordSpace => Format?.MediumSpace ?? ' ';

    // ── FORMAT and SELECT WHEN (ISO §2023:13.18.24, §2023:13.18.51; ISO/IEC 1989:2002 §2002:13.16.22, §2002:13.16.49) ──────────────────

    /// <summary>The file's record format, the translation of each record between the record area and the medium, item by item
    /// over the selected record description entry (<see cref="RecordFormat"/>), or null for a file with neither a FORMAT clause
    /// nor SELECT WHEN clauses that its CODE-SET clause needs (that file's CODE-SET converts a record whole,
    /// <see cref="FileConnector.CodeSet"/>). Set at registration. The two boundaries: a record is translated to the medium form at
    /// the top of each statement that writes one (<see cref="ExternalRecord"/>), so every rule below it (the bounds of the RECORD
    /// clause, the line character set, the framing) is about the record on the medium, and from it at the one place a record is
    /// read (<see cref="InternalRecord"/>).</summary>
    internal RecordFormat? Format { get; set; }

    /// <summary>A record the <see cref="Format"/> could not translate, carried from <see cref="InternalRecord"/> to the READ that
    /// reports it as its I-O status.</summary>
    private sealed class RecordFormatRefusal(string status) : Exception
    {
        public string Status { get; } = status;
    }

    /// <summary>Translate the record a WRITE is about to put on the medium (ISO §2023:13.18.24.4 GR8; §2023:13.18.51.4 GR3).
    /// The record is the image at <paramref name="length"/>, or at its own length, and becomes the external record; the RECORD clause bounds the length after the FORMAT clause's
    /// changes (§2023:14.9.51.4 GR14). The extent table of a variable-length group goes to the medium beside the external record and still describes the record area: a READ
    /// places the items by it (<see cref="InternalRecord"/>). A record the RECORD clause cuts has the table of the characters it holds, and the characters that fill a longer one are past its last item (<see cref="RecordExtents.Of"/>).
    /// <para>A file with no FORMAT clause, translated by record plan because its CODE-SET clause has SELECT WHEN clauses, changes no
    /// length: its record has the size any other file's has, <paramref name="length"/> or the image's own (§2023:13.18.43.4 GR13), and
    /// the size rules of WRITE and REWRITE measure that size. A size outside the RECORD clause's range is left to them.</para>
    /// Returns the unsuccessful statement's status, or null.</summary>
    private string? ExternalRecord(ref string image, ref int length, ref bool national, ref RecordExtents? extents)
    {
        var format = Format!;
        int sent = image.Length, size = length >= 0 ? length : sent;
        if (format.KeepsSizes && Area.OutsideRange(size)) return null;
        RecordPlan? entry;
        try { entry = format.EntryToWrite(image, NamedRecordEntry, NamedOperandEntry, extents, fixedForm: !Area.IsVarying); }
        catch { Status = FileStatusCode.RecordIdentificationFailure; throw; }   // a condition of the program's text: see SelectedRecordIsNational
        if (entry is null) return RefusalStatus(RecordFormat.Failure.NoRecordSelected);
        // The record has the size the RECORD clause gives it (§2023:13.18.43.4 GR13): the DEPENDING ON item's value (a), else the bytes of the record sent (b, c). An implicit
        // record's own size is the FROM operand's, bounded beside it.
        var failure = format.ToExternal(entry, Sized(image, size, national), out string external);
        if (failure is RecordFormat.Failure.None && ImplicitRecord is not null)
        {
            failure = format.ToExternal(entry, image, out string operand);
            ImplicitRecord = operand;
        }
        if (failure is not RecordFormat.Failure.None) return RefusalStatus(failure);
        // A fixed-length file's record is as long as its records are (§2023:13.18.43.4 GR6) and the fill is the medium's space, so it is made here,
        // while the record is still the one the alphabet converts.
        image = Area.IsVarying ? external : format.PadToWidth(external, Area.Width, national);
        if (!format.KeepsSizes) length = -1;   // §2023:14.9.51.4 GR14: the size "after any changes made to the record length by the FORMAT clause"
        national = false;   // the external image is characters: a national item crosses the medium as its byte pairs
        extents = extents?.Of(size);
        return null;

        static string Sized(string record, int size, bool national) =>
            record.Length == size ? record : record.Length > size ? record[..size] : RecordFill.Fit(record, size, national);
    }

    /// <summary>Whether the record description entry selected for <paramref name="record"/> is described as national
    /// (<see cref="RecordFormat.SelectedIsNational"/>), asked for the as-if WRITE of a SORT or MERGE.
    /// <para>A SELECT WHEN condition is program text, so its evaluation can set an exception condition to exist and leave the statement (a
    /// collating sequence whose locale is missing, a conditional variable whose content is not numeric). No entry is then
    /// selected, and §2023:13.18.51.4 GR4 (§2002:13.16.49.3 GR4; §2014:13.18.51.3 GR4) makes the operation unsuccessful with the record
    /// identification failure, which is set before the condition is processed (§2023:9.1.13.1). Each operation that evaluates the
    /// clauses sets it as the condition passes: this one, the WRITE and REWRITE in <see cref="ExternalRecord"/>, and the READ in
    /// <see cref="InternalRecord"/>, whose unsuccessful end also leaves no valid record position.</para></summary>
    internal bool SelectedRecordIsNational(TransferRecord record)
    {
        if (Format is not { } format) return false;
        try { return format.SelectedIsNational(record); }
        catch { Status = FileStatusCode.RecordIdentificationFailure; throw; }
    }

    /// <summary>The record area's form of a record just read from the medium (ISO §2023:13.18.24.4 GR9; §2023:13.18.51.4 GR3): itself
    /// for a file with no <see cref="Format"/>; a record no entry is selected for, or one this implementation did not write,
    /// is the READ's refusal (<see cref="RecordFormatRefusal"/>).</summary>
    /// <param name="external">The record on the medium.</param>
    /// <param name="maximum">The characters of it the record has (<see cref="RecordFormat.ToInternal"/>).</param>
    /// <param name="extents">The extent table that came with the record, or null.</param>
    private string InternalRecord(string external, int maximum, RecordExtents? extents)
    {
        if (Format is not { } format) return external;
        RecordFormat.Failure failure;
        RecordPlan plan;
        try { failure = format.EntryRead(external, NamedOperandEntry, extents, fixedForm: !Area.IsVarying, out plan); }
        catch { ReadUnsuccessful(FileStatusCode.RecordIdentificationFailure); throw; }   // a condition of the program's SELECT WHEN text: see SelectedRecordIsNational
        if (failure is not RecordFormat.Failure.None) throw new RecordFormatRefusal(RefusalStatus(failure));
        failure = format.ToInternal(plan, external, maximum, _lineSequential, out string image);
        return failure is RecordFormat.Failure.None ? image : throw new RecordFormatRefusal(RefusalStatus(failure));
    }

    /// <summary>The I-O status of a record the <see cref="Format"/> could not translate: 45 when no record description entry is
    /// selected (§2023:9.1.13.7 GR5), the status of a character the file's coded character set has no code for
    /// (§2023:14.9.51.4 GR23 for a line sequential file, §2023:9.1.13.11 for the others, the whole-record CODE-SET's own
    /// answers), 44 for a record to be written that has no size "after any changes made to the record length by the FORMAT clause" (§2023:14.9.51.4 GR14)
    /// because it ends inside an item that has no text for its part (docs/conformance/7/DOC-A.1-84.md), and the permanent error (§2023:9.1.13.6 GR1) for an item whose external text, on a READ, is no
    /// content of the item.</summary>
    private string RefusalStatus(RecordFormat.Failure failure) => failure switch
    {
        RecordFormat.Failure.NoRecordSelected => FileStatusCode.RecordIdentificationFailure,
        RecordFormat.Failure.CharacterWithoutImage => _lineSequential ? FileStatusCode.LineRecordInvalidChar : FileStatusCode.CharacterWithoutByteImage,
        RecordFormat.Failure.PartOfItem => FileStatusCode.RecordSizeViolation,
        _ => FileStatusCode.PermanentError,
    };

    // ── WRITE ────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Plain <c>WRITE record</c> (ISO §2023:14.9.51): line-sequential writes the trimmed image as a line;
    /// record-sequential writes a fixed-width block; a VARYING file writes a length-framed record of
    /// <paramref name="length"/> bytes (the DEPENDING item's content, §2023:13.18.43.4 GR13a) or the image's own length
    /// (GR13b/c), failing with '44' outside the declared bounds (GR14). Valid only when open OUTPUT/EXTEND
    /// (else 48).</summary>
    /// <param name="image">The image of the record area.</param>
    /// <param name="length">The record's length in bytes, or -1 for the image's own.</param>
    /// <param name="page">Reads the element's LINAGE operands; null without the clause.</param>
    /// <param name="extents">The record's extent table when a variable-length group record is written
    /// (determination D-FRA (v)): framed beside a RECORD VARYING record-sequential record, and
    /// carried by no other shape (a line has no frame).</param>
    /// <param name="nationalRecord">Whether the record is of class national.</param>
    public string Write(string image, int length, Func<LinagePage>? page, RecordExtents? extents = null, bool nationalRecord = false)
    {
        _deviceBefore = (_device, _lineEndedAhead);
        try { return RecordProcessed(WriteRecord(image, length, page, extents, nationalRecord)); }
        catch (IOException refused) { return Status = WriteRefused(refused); }   // '34' / '30'
    }

    /// <summary>A WRITE the host refused: the record is withdrawn from the input-output areas, the records before it, whose WRITE was
    /// successful, wait there for the next attempt (<see cref="RecordWriter"/>), and the device stands where it stood.</summary>
    private string WriteRefused(IOException refused)
    {
        string status = StatusOfRefusedWrite(refused);
        if (_writer is null || !_writer.Withdraw()) return status;
        (_device, _lineEndedAhead) = _deviceBefore;
        if (_lineEndWritten) (_lineEndOwed, _lineEndWritten) = (true, false);
        return status;
    }

    /// <summary>The I-O status of a write the host refused with <paramref name="refused"/> (<see cref="HostFaultStatus.WriteStatus(IOException)"/>). The position of a
    /// refused write stays where it began, and the writer says how long it was (<see cref="RecordWriter.RefusedBytes"/>). A REWRITE replaces
    /// bytes inside the file and has no writer: it can reach no size limit.</summary>
    private string StatusOfRefusedWrite(IOException refused)
    {
        if (_writer is null || IsCovered || HostFile.FileOf(_writer.BaseStream) is not { CanSeek: true } file) return HostFaultStatus.WriteStatus(refused);
        return HostFaultStatus.WriteStatus(refused, new RefusedWrite(file.SafeFileHandle, file.Position + _writer.RefusedBytes));
    }

    /// <summary>The WRITE-SIDE medium boundary's one catch shape, written at each of the three
    /// public entry points a record reaches the medium through (<see cref="Write"/>, <see cref="WriteAdvancing"/>
    /// and <see cref="Rewrite"/>) and nowhere below them. A host refusal to store the bytes is the file's
    /// externally-defined boundary when the host says the medium is exhausted (§2023:14.9.51.4 GR20 / §2023:9.1.13.6
    /// item 3's '34', <see cref="HostFaultClassifier.IsMediumBoundary(IOException)"/>; Annex A.1 item 108, DOC-A.1-108) and §2023:9.1.13.6
    /// item 1's '30' otherwise, so the <see cref="IOException"/> never escapes the statement. The writer buffers (a flush per record is paid only when a sibling connector may read the file,
    /// <see cref="ReleaseRecord"/>), so the refusal surfaces on the WRITE whose record fills the buffer: that
    /// WRITE is the one the boundary is reported on, and a CLOSE whose final flush is refused answers '30'
    /// through <see cref="FileConnector.Close"/>'s own catch.</summary>
    private string WriteRecord(string image, int length, Func<LinagePage>? page, RecordExtents? extents, bool national)
    {
        // A WRITE without an ADVANCING phrase on a FILE that supports vertical positioning is an explicit
        // `AFTER ADVANCING 1 LINE`, in every state of the device. §2023:14.9.51.4 GR25: "If the
        // ADVANCING phrase is not used, automatic advancing shall be provided by the implementor to act as if the
        // user has specified AFTER ADVANCING 1 LINE", the placement is AFTER's (GR25 f), the counter step is
        // one (§2023:13.18.34.4 GR7c.3), and no implementor choice exists, so the statement takes the same path the
        // spelled-out phrase takes, admission included (AdmitWrite). Taking BEFORE's placement whenever no
        // line was open (the record first, its line end after) would put the record on the wrong line of a LINAGE
        // page, weld a plain WRITE after a BEFORE write onto no blank line, and travel twice around a line
        // sequential file's AFTER write. A line sequential file takes the same path.
        if (SupportsVerticalPositioning(page))
            return WriteAdvancingRecord(image, length, 1, before: false, page, national, extents);
        if (AdmitWrite(ref image, ref length, ref national, ref extents, out int len, out var recordHeld, advancesPage: false) is { } refused) return refused;
        using var held = recordHeld;
        if (IsCovered) EndTheLineOfTheView();
        // A LINE SEQUENTIAL record goes out as its characters alone: a line is plain text (§2023:12.4.5.10.3 GR2), so
        // `extents` has nowhere to live and is deliberately not consulted by either line arm below, the READ splits
        // the line by the take step (docs/conformance/3 D-FRA (x)).
        if (_lineSequential)
            // §2023:14.9.51.4 GR21 drops a line sequential record's trailing spaces; before 2023 the line delimiter only
            // frames the record, which keeps its size (§1985:VII.2.8.4 GR1; LineSequentialFileRules).
            EmitRecordLine(LineSequentialFileRules
                ? Area.TrimRecordEnd(Area.IsVarying ? RecordArea.FitRecord(image, len, national) : image, national, RecordSpace)
                : RecordArea.FitRecord(image, len, national), national);
        else if (Area.IsVarying)
        {
            // The table describes the image the group composed; a record sent at another length (GR13 a) goes with the table of the characters it holds.
            string record = RecordArea.FitRecord(image, len, national);
            EmitFrameHead(MediumLength(record, national), RecordArea.Framed(record, image, extents).Extents);
            EmitRecord(record, national);
        }
        else EmitRecord(Area.Fit(image), national);
        ReleaseRecord();   // §2023:14.9.51.4 GR12: released to the operating environment, and numbered there
        return WriteSucceeded();
    }

    /// <summary>The one admission of a sequential WRITE, asked by both write arms: the plain record
    /// (<see cref="WriteRecord"/>) and the print-control line (<see cref="WriteAdvancingRecord"/>), which a print or LINAGE
    /// file's plain WRITE is rerouted to before it is admitted. The checks run in one order, which is itself spec-visible:
    /// the statement-level refusals first, then the record's translation and its length, the size rule ahead of the content
    /// rules, and the lock request last. Every refusal has set <see cref="FileConnector.Status"/> and is
    /// returned; <see langword="null"/> admits the record at <paramref name="len"/> bytes, with
    /// <paramref name="recordHeld"/> what the caller holds through the release, or null (<see cref="HoldTheRecord(Func{string}, bool, out IDisposable?)"/>).</summary>
    private string? AdmitWrite(ref string image, ref int length, ref bool national, ref RecordExtents? extents, out int len,
        out IDisposable? recordHeld, bool advancesPage)
    {
        len = 0;
        recordHeld = null;
        Linage.ClearEndOfPage();   // an end-of-page condition is the CURRENT write's or none (§2023:14.9.51.4 GR27)
        if (WriteOpenModeGuard(sequentialAccess: true) is { } notOpen) return Status = notOpen;   // §2023:9.1.13.1, then '48' §2023:9.1.13.7 8) a)
        if (_writer is null) return Status = FileStatusCode.WriteNotOpenForOutput;
        // §2023:13.18.34.4 GR6b 2: "all subsequent WRITE statements referencing the file cause the EC-I-O-LINAGE
        // exception condition to continue to exist until the file is closed". Ahead of every record check, because the
        // statement is not executed at all: nothing reaches the medium, nothing is released (GR12), the counter stays 0.
        // Before 2002 the latch ends at an ADVANCING PAGE: §1985:VII.3.7.4 GR7b uses the values "at the time a WRITE statement with the
        // ADVANCING PAGE phrase is executed" for the next logical page and states no continuation of a violation, so that one WRITE re-reads
        // them (Position → PositionOnLogicalPage) while every other WRITE finds no logical page and answers the '90' of §1985:VII.1.3.5 GR5.
        if (Linage.Broken && !(advancesPage && !DialectBehaviors.IsActive(DialectBehavior.LinageViolationLatchesUntilClose, Edition)))
            return LinageViolationStatus();
        NameItems(image, extents);
        if (Format is not null && ExternalRecord(ref image, ref length, ref national, ref extents) is { } untranslated) return Status = untranslated;
        // The one length decision: what the '91' test asks of, GR14's bound, and the characters presented
        // are all the record at §2023:13.18.43.4 GR13's length. GR14's size rule is stated before GR23, and the record's
        // content ('91') is no general rule at all, so '44' is tested first (DOC-A.1-104): a record both
        // too short and holding a character outside the set is a size violation.
        len = WrittenLength(image, length);
        if (RecordOutsideRange(Area, len)) return Status = FileStatusCode.RecordSizeViolation;   // '44' §2023:14.9.51.4 GR14/GR15
        // §2023:14.9.51.4 GR23: "For a line sequential file, if the record area contains one or more characters that
        // are not in the implementor-defined character set defined for a line sequential file, the execution of
        // the WRITE statement is unsuccessful and the I-O status in the write file connector is set to '71'."
        // A property of the FILE, so it binds every entry point a WRITE reaches, tested on the raw record area ahead
        // of any stream traffic: §2023:9.1.13.10 GR1 requires the record area (and the medium) to be left unchanged.
        if (RecordAreaOutsideLineCharacterSet(image, national)) return Status = FileStatusCode.LineRecordInvalidChar;
        // Annex A.1 item 31: a record holding a character with no byte image in the file
        // coded character set is refused, never written as '?', the record sequential twin of the '71' above. Asked of
        // what the WRITE transfers: a varying record's positions past its length never reach the medium. On the print
        // arm this is also the report writer's line (Annex A.1 item 159): a print line is the file coded character
        // set like any other record, so there is no print-specific character map (DOC-A.1-159 / DOC-A.1-31).
        if (!_lineSequential && RecordDataHasCharacterWithoutByteImage(image.AsSpan(0, Math.Min(image.Length, len)), national))
            return Status = FileStatusCode.CharacterWithoutByteImage;   // '91' §2023:9.1.13.11 (DOC-A.1-110)
        if (RefusedAtCommit() is { } lockRefused) return Status = lockRefused;   // '54' / '53': the lock request is the last check
        return HoldTheRecord(_nextRecordId ??= NextRecordId, isAdded: true, out recordHeld) is { } locked ? Status = locked : null;
    }

    /// <summary>A WRITE's <see cref="NextRecordId"/>, made once.</summary>
    private Func<string>? _nextRecordId;

    /// <summary>The hold on the record that a statement changes (<see cref="FileConnector.RecordHold"/>), the last step before the change, one way for WRITE and REWRITE:
    /// <paramref name="held"/> is given back when the change is in the file. A record that is added (<paramref name="isAdded"/>) has the place at the end of the file, so the end is held with it, and
    /// no other writer takes the place meanwhile. What is held goes back before a RETRY waits. Null, or the status of the conflict (§2023:9.1.13.8 GR1). A statement that holds no record
    /// asks for nothing here.
    /// <para>A record that is not there yet is never locked: a READ asks for the lock of a record only when it is there (<see cref="RecordIsThere"/>).</para></summary>
    private string? HoldTheRecord(Func<string> recordId, bool isAdded, out IDisposable? held)
    {
        held = null;
        return RecordHold is { } hold && !(isAdded && IsCovered) ? HoldTheRecord(hold, recordId, isAdded, out held) : null;
    }

    private string? HoldTheRecord(IRecordHold hold, Func<string> recordId, bool isAdded, out IDisposable? held)
    {
        IDisposable? kept = null;
        string status = RetryDiscipline.RetryLoop(() =>
        {
            IDisposable? end = isAdded && _writer!.BaseStream is SharedAppendStream shared ? shared.HoldTheEnd() : null;
            try
            {
                var answer = hold.Attempt(recordId());
                if (answer.Status == FileStatusCode.Success) (kept, end) = (new HeldRecord(hold, end), null);
                return answer;
            }
            finally { end?.Dispose(); }
        }, StatementRetry.Kind, StatementRetry.Amount, waiter: this);
        held = kept;
        return status == FileStatusCode.Success ? null : status;
    }

    /// <summary>A record held for a change, and the end of the file when the record is added there.</summary>
    private sealed class HeldRecord(IRecordHold hold, IDisposable? end) : IDisposable
    {
        public void Dispose()
        {
            try { hold.ChangeMade(); }
            finally { end?.Dispose(); }
        }
    }

    /// <summary>The §2023:9.1.16 identity of the record that the WRITE in progress adds, asked with the end of the file held: one more than the records that are there. Beside a writer of
    /// another run unit they are counted on the medium, from where the last count ended; a connector that is the only writer has their number from the run unit's count
    /// (<see cref="PhysicalFileTable.State.ReleasedOrdinal"/>), and so has one whose handle the host lets write only.</summary>
    internal string NextRecordId()
    {
        if (SharedPhysical is not { } shared) return "";
        long ordinal = shared.ReleasedOrdinal + 1;
        if (HostFile.AdmitsAnotherWriter(HostShare) && FileLock is { CanRead: true } file)
        {
            long end = file.Length, added = CountRecords(_countedTo, end);
            ordinal = _recordsBefore + added + 1;
            if (!_lineSequential || !WithCountingStream(EndsInAnOpenLine)) (_countedTo, _recordsBefore) = (end, _recordsBefore + added);
        }
        return ordinal.ToString(System.Globalization.CultureInfo.InvariantCulture);
    }

    /// <summary>Where the device stood when the WRITE in execution began (<see cref="WriteRefused"/>).</summary>
    private (DeviceLine Device, bool LineEndedAhead) _deviceBefore;

    /// <summary>The file this OPEN EXTEND found ends in a line with no delimiter: the first WRITE ends it. <see cref="_lineEndWritten"/> while
    /// that WRITE has not released its record.</summary>
    private bool _lineEndOwed, _lineEndWritten;

    /// <summary>What that line lacks: the delimiter, or its last byte.</summary>
    private byte[] _lineEndLacking = [];

    /// <summary>The device stands at the start of a line where the first line of the next advance would have brought it: this WRITE has ended the line that another connector
    /// left open, or another connector's record has ended the line that this one did.</summary>
    private bool _lineEndedAhead;

    /// <summary>What ends the last line of the file before what this connector's writer adds behind it (<see cref="LineJoin"/>). By the first record and not by the OPEN: an OPEN EXTEND and
    /// CLOSE leave the file as it was.</summary>
    private LineJoin JoinTo(FileStream file)
    {
        bool isOwed = _lineEndOwed;
        _lineEndOwed = false;
        return new(Encoding.Latin1.GetBytes(_lineEnd), file, !HostFile.AdmitsAnotherWriter(HostShare), isOwed ? _lineEndLacking : null, () => WithCountingStream(WhatTheLastLineLacks));
    }

    /// <summary>A CLOSE ends the line that this connector left open, unless the connector whose record followed it has ended it already: a line end behind that record would be a line of its
    /// own.</summary>
    private void EndTheOpenLine(RecordWriter writer)
    {
        if (IsCovered)
        {
            TellTheLineEnd(View);
            if (!View.HasAdded || View.AddedLast) writer.Write(_lineEnd);
            return;
        }
        writer.WriteAdvance(_lineEnd);
    }

    /// <summary>Whether the last byte of <paramref name="file"/> is part of a line: neither a delimiter's nor, on a file with print
    /// controls, the form feed an ADVANCING PAGE left the device after.</summary>
    private bool EndsInAnOpenLine(Stream file) => WhatTheLastLineLacks(file).Length > 0;

    private byte[] WhatTheLastLineLacks(Stream file) => EndOfALine.OwedBehind(file, file.Length).ToArray();

    /// <summary>What ends a line of the file.</summary>
    private LineEndRule EndOfALine => new(Encoding.Latin1.GetBytes(_lineEnd), AdvancingDeclared || HasLinageClause);

    /// <summary>Does this file support vertical positioning, the question §2023:14.9.51.4 GR25 asks before it says
    /// what an omitted ADVANCING phrase does: <i>"If the physical file does not support vertical positioning,
    /// the ADVANCING and END-OF-PAGE phrases are ignored"</i>. Whether a physical file supports it is
    /// processor-dependent (Annex A.3 item 37), so this is a determination of the implementor
    /// (the determination in <c>docs/conformance</c> §4 of which files support vertical positioning): a file does
    /// when its description carries a LINAGE clause (<paramref name="page"/> is the executing element's LINAGE
    /// operands, null = none), or when the program names an ADVANCING phrase on any WRITE of it
    /// (<see cref="AdvancingDeclared"/>: a print file from its OPEN), or from the first WRITE that
    /// carries one at run time (<see cref="_printControl"/>, set by <see cref="WriteAdvancingRecord"/>: the EXTERNAL
    /// file another program positions); a report file reaches the medium only through that WRITE. A file
    /// of which none is true has had no positioning asked of it, so its plain WRITE is the record and its line
    /// end (a line sequential record's delimiter, a record sequential file's raw block): the shape GnuCOBOL
    /// writes by default and every ordinary text-file program relies on. It is one predicate so that a write
    /// arm cannot decide the question its own way.</summary>
    private bool SupportsVerticalPositioning(Func<LinagePage>? page) => _printControl || AdvancingDeclared || page is not null;

    /// <summary>The program wrote an ADVANCING phrase on at least one WRITE of this file: known when the
    /// program is compiled and told at registration, so the file is a print file from its OPEN and a plain WRITE before
    /// the first ADVANCING one is the automatic advance too (§1985:VII.4.7.4 GR16; §2023:14.9.51.4 GR25). An EXTERNAL
    /// file is told by every describing program; <see cref="_printControl"/> still carries the run-time case of a program
    /// that did not describe the file's use.</summary>
    internal bool AdvancingDeclared { get; set; }

    /// <summary>The one length decision of a WRITE, asked by both write arms, the plain record
    /// (<see cref="WriteRecord"/>) and the print-control line (<see cref="WriteAdvancingRecord"/>), which a
    /// print or LINAGE file's plain WRITE is rerouted to. §2023:13.18.43.4 GR13: the number of bytes in the record is
    /// data-name-1's content (a), passed as <paramref name="length"/>, else the record's own (b/c), the image's
    /// length on a variable-length file, the record area's width on a fixed one (every record of a fixed file is
    /// integer-1 bytes, GR6).
    /// <para>Because both arms ask it, a RECORD VARYING … DEPENDING file's ADVANCING write (and a plain WRITE
    /// rerouted to the print arm) is bound by §2023:14.9.51.4 GR14 like any other, and presents the record at this
    /// length, not the whole record area.</para></summary>
    private int WrittenLength(string image, int length) =>
        !Area.IsVarying ? Area.Width : length >= 0 ? length : image.Length;

    /// <summary>Print-control <c>WRITE record [BEFORE] [AFTER] ADVANCING {n LINES | PAGE}</c> (ISO §2023:14.9.51.4
    /// GR25): for
    /// AFTER, advance then write the record's form on the medium (<see cref="WriteAdvancingRecord"/>: whole and framed
    /// on a record sequential stream, less trailing spaces on a text one); for BEFORE, write then advance. <paramref name="lines"/> = -1
    /// means ADVANCING PAGE: a form feed on a file with no LINAGE clause (GR25 h), a reposition to the next
    /// logical page on one that has (GR25 g). The logical-page geometry lives in <see cref="Position"/> and
    /// <see cref="Present"/>.
    /// <paramref name="length"/> is the record length exactly as <see cref="Write"/> takes it (the DEPENDING
    /// item's content, −1 = the record's own size, <see cref="WrittenLength"/>).</summary>
    public string WriteAdvancing(string image, int lines, bool before, Func<LinagePage>? page, int length = -1, bool nationalRecord = false,
        RecordExtents? extents = null)
    {
        _deviceBefore = (_device, _lineEndedAhead);
        try { return RecordProcessed(WriteAdvancingRecord(image, length, lines, before, page, nationalRecord, extents)); }
        catch (IOException refused) { return Status = WriteRefused(refused); }   // '34' / '30': see Write
    }

    /// <summary>Write a print line of a report as a record on a line of its own, after <paramref name="blankLines"/> records that
    /// each hold <paramref name="blankLine"/>: the advance to the line passes over them, and a blank line of a report is a
    /// record like every other print line (docs/conformance/7/DOC-A.1-159.md). The advance ends the line the device stands on,
    /// and a device at the start of a line needs none. One write: the records are released, or refused, together.</summary>
    internal string WriteReportLine(string line, int blankLines, string blankLine)
    {
        _deviceBefore = (_device, _lineEndedAhead);
        try
        {
            return RecordProcessed(WriteAdvancingRecord(line, -1, DeviceOnOpenLine ? 1 : 0, before: false, page: null, national: false,
                extents: null, blankLines, blankLine), records: blankLines + 1);
        }
        catch (IOException refused) { return Status = WriteRefused(refused); }   // '34' / '30': see Write
    }

    /// <summary>The body of <see cref="WriteAdvancing"/>, inside its medium-boundary catch, and the one
    /// <see cref="WriteRecord"/> reroutes a print or LINAGE file's plain WRITE to, so the reroute stays inside the
    /// catch that WRITE already opened. A report's blank lines (<see cref="WriteReportLine"/>) stand between the advance and
    /// the line.</summary>
    private string WriteAdvancingRecord(string image, int length, int lines, bool before, Func<LinagePage>? page, bool national,
        RecordExtents? extents, int blankLines = 0, string blankLine = "")
    {
        if (AdmitWrite(ref image, ref length, ref national, ref extents, out int len, out var recordHeld, advancesPage: lines < 0 && page is not null) is { } refused) return refused;
        using var held = recordHeld;
        if (IsCovered) EndTheLineOfTheView();
        _printControl = true;
        // The record's form on the medium, by the stream's shape (docs/conformance DOC-A.1-146 (c′)).
        // A RECORD SEQUENTIAL print stream (IsRecordPrintStream) is a binary sequential file whose records keep their
        // size: a fixed-length record is written at its full §2023:13.18.43.4 GR6 size, trailing spaces included, and a
        // variable-length one at its GR13 length behind its DOC-A.1-151 (a) frame head; §2023:14.9.51.4 GR21's strip is
        // stated for a LINE SEQUENTIAL file alone, and §2023:9.1.7.2 leaves a record sequential record's medium form to the
        // implementor, so the rule for implementor-defined behavior takes GnuCOBOL's. A line sequential, LINAGE or report stream is
        // text (GnuCOBOL reclassifies the last two line sequential): the record less its trailing spaces, unframed.
        bool recordStream = IsRecordPrintStream;
        bool framed = recordStream && Area.IsVarying;
        // A line-framed file of an edition before 2023 keeps the record at its size on this arm too:
        // the line delimiter only frames it (§1985:VII.2.8.4 GR1), so the plain arm's rule (WriteRecord)
        // binds the ADVANCING write of the same file; §2023:14.9.51.4 GR21's strip is the 2023 line sequential rule.
        // The positioning itself has no image on that file's medium (LineDelimiterOnlyFrames): Present writes
        // the record and its delimiter, and Position moves LINAGE-COUNTER and writes nothing.
        bool lineDelimiterOnlyFrames = LineDelimiterOnlyFrames;
        string record = recordStream || lineDelimiterOnlyFrames || Area.IsVarying ? RecordArea.FitRecord(image, len, national) : image;
        string text = recordStream || lineDelimiterOnlyFrames ? record : Area.TrimRecordEnd(record, national, RecordSpace);
        RecordExtents? frameExtents = framed ? RecordArea.Framed(record, image, extents).Extents : null;   // as WriteRecord's frame
        // §2023:14.9.51.4 GR25 e)/f): the one advance, placed before or after the presentation by the statement's
        // own word. On a LINAGE file both halves travel the logical page (GR25 g), GR26 a)); on any other print
        // file they are the plain stream. The pair is written once, and the page-awareness lives inside
        // Present/Position, so a future arm cannot get the placement right and the geometry wrong.
        // A §2023:13.18.34.4 GR6b violation at the PAGE transition abandons the rest of the STATEMENT, GR6 b) 2:
        // "it continues with the statement following the WRITE statement". So an AFTER write never presents its
        // record (the positioning is what failed), and a BEFORE write keeps the line it had already presented on
        // the page whose values were still valid (GR25 e) puts the presentation first) but does not RELEASE it:
        // §2023:14.9.51.4 GR12's release is of a successful write, and this one is not.
        if (before) { Present(text, page, national, framed, frameExtents); if (!Position(lines, page)) return LinageViolationStatus(); }
        else if (!Position(lines, page)) return LinageViolationStatus();
        else
        {
            if (blankLines > 0)
            {
                string blank = Area.TrimRecordEnd(blankLine, national, RecordSpace);
                for (int i = 0; i < blankLines; i++) { Present(blank, page, national); Advance(1); }
            }
            Present(text, page, national, framed, frameExtents);
        }
        // §2023:14.9.51.4 GR12 ("The successful execution of a WRITE statement releases a logical record to the
        // operating environment") is an all-files rule, so a print-control WRITE releases an ordinal-identified
        // record exactly as the plain one does, and GR11's WITH LOCK needs that identity. Released here and not
        // in Write(), which delegates to this method for a print/LINAGE file: the RELEASE (the flush and the
        // shared mint) is made in every write arm.
        ReleaseRecord();
        // The LINAGE counter advanced with the device, inside Position() above (one decision, not two) so an
        // AT END-OF-PAGE branch reads the post-advance counter of the triggering write whichever side of the
        // presentation the advance fell on (§2023:13.18.34.4 GR7c; SQ201M's footing lines print line 45).
        return WriteSucceeded();   // §2023:14.9.51.4 GR27: "the WRITE statement is successful", with GR27 a)'s name
    }


    // There is no write arm with two advance amounts. §2023:14.9.51.2 Format 1 prints one `ADVANCING` operand (the
    // choice indicators enclose only the words BEFORE and AFTER) and §2023:14.9.51.4 GR25a advances the page "the number
    // of lines equal to that value", one advance, whose placement GR25 e)/f) decide. The combined COBOL-2023 form is
    // therefore `WriteAdvancing(…, before: true, …)`, with one advance and one end-of-page condition.
    /// <summary>The write-side medium boundary: record DATA reaches this connector's writer through here
    /// and through <see cref="EmitRecordLine"/>, and through nothing else, so ISO §2023:13.18.13.4 GR6 b's CODE-SET
    /// conversion is applied exactly once per written record however the WRITE was spelled (plain, VARYING,
    /// line sequential, print-control advancing, REWRITE). Everything else this connector writes (the
    /// §2023:9.1.7.2 length prefix, the line delimiter, an ADVANCING newline or form feed) is framing, not data of
    /// the record, and stays in the native encoding (see <see cref="CodeSetConversion"/>).</summary>
    private void EmitRecord(string data, bool national, bool fill = true) => _writer!.Write(MediumData(data, national, fill));

    /// <summary>A RECORD VARYING frame's head (<see cref="RecordFraming.EncodeFrameHead"/>'s bytes, the one
    /// encoder's) written through the Latin-1 channel as one character per byte, so the bytes on the medium are the
    /// store-level head's exactly. It is framing (§2023:9.1.7.2), never converted by a CODE-SET.</summary>
    private void EmitFrameHead(int payloadLength, RecordExtents? extents)
    {
        int size = (int)RecordFraming.FrameHeadBytes(extents, ordinalSlots: 0);
        Span<byte> head = size <= 64 ? stackalloc byte[64] : new byte[size];
        Span<char> chars = size <= 64 ? stackalloc char[64] : new char[size];
        RecordFraming.EncodeFrameHead(head, payloadLength, extents, []);
        Encoding.Latin1.GetChars(head[..size], chars);
        _writer!.Write(chars[..size]);
    }

    /// <summary>The line sequential twin of <see cref="EmitRecord"/>: the record's data converted, its delimiter native.</summary>
    private void EmitRecordLine(string data, bool national)
    {
        _writer!.Write(MediumData(data, national));
        _writer.Write(_lineEnd);
        _device = DeviceLine.Fresh;   // the record's own delimiter ended the line
    }

    /// <summary>The print stream's own advance: <paramref name="lines"/> lines, or a form feed for ADVANCING
    /// PAGE. The form feed is §2023:14.9.51.4 GR25h (<i>"If PAGE is specified and the LINAGE clause is NOT
    /// specified"</i>) so this arm is reached only for a file with no logical page; a LINAGE file's ADVANCING
    /// PAGE is GR25 g) and goes through the logical page's transition (<see cref="LinageControl.PositionOnLogicalPage"/>).</summary>
    private void Advance(int lines)
    {
        // The travel has no image on a line-framed file before 2023 (LineDelimiterOnlyFrames): its delimiter
        // is the record boundary and nothing else, so a line end, a form feed or an overprint return written for the
        // positioning would be read back as a record of its own or inside one (§1985:VII.2.6.3 GR2). ADVANCING positions
        // "on a representation of a printed page" (§1985:VII.4.7.4 GR16), a phrase "dependent upon a device capable of
        // vertical positioning" (§1985:C.3, its item 19), which this file is not; LINAGE-COUNTER and the end-of-page conditions,
        // the logical page's (LinageControl.PositionOnLogicalPage), still follow the travel. AdvanceLines asks the same for every margin
        // and page fill; WriteTravel's overprint return needs no test, since Present never leaves such a file's line open.
        if (LineDelimiterOnlyFrames) return;
        if (lines < 0) { _writer!.Write('\f'); _device = DeviceLine.Fresh; return; }   // ADVANCING PAGE: GR25 h), the no-LINAGE arm
        WriteTravel(lines);
    }

    /// <summary>The travel of one WRITE's ADVANCING amount, <see cref="Advance"/> and
    /// <see cref="LinageControl.PositionOnLogicalPage"/> are the two places a statement's own amount reaches the device (a margin
    /// or a page fill is computed, never stated, and calls <see cref="AdvanceLines"/> directly, where a zero
    /// must stay nothing). §2023:14.9.51.4 GR25c: <i>"If integer-1 or the
    /// value of the data item referenced by identifier-2 is zero, no repositioning of the representation of the
    /// printed page is performed"</i>, the next line is presented at the same vertical position: an overprint.
    /// The standard leaves the device representation to the implementor, and this implementation follows
    /// GnuCOBOL (<c>cob_seq_write_opt</c> / <c>cob_file_write_opt</c>, libcob/fileio.c), which writes a bare carriage
    /// return for AFTER/BEFORE ADVANCING 0: the device goes back to the start of the line it stands on and does not
    /// feed (docs/conformance "ADVANCING 0").
    /// <para>The return is written only when a line is open and the device stands after its text
    /// (<see cref="DeviceLine.Open"/>): with none open the device already stands at the start of a line and there is
    /// nothing to overprint, so a zero is nothing (which is also what the report writer's zero advance on a page it
    /// has printed nothing on asks for) and a device already <see cref="DeviceLine.Returned"/> is at the start of
    /// the open line, so a second zero writes none either. <see cref="Present"/> writes the same return for a
    /// presentation onto an open line; the <see cref="DeviceLine.Returned"/> state is what keeps the
    /// two from writing it twice.</para></summary>
    private void WriteTravel(int lines)
    {
        if (lines > 0) AdvanceLines(lines);
        else if (_device == DeviceLine.Open)   // lines == 0: a negative amount (PAGE) never reaches here
        {
            _writer!.WriteOverprint();
            _device = DeviceLine.Returned;   // the next presentation stands at column 1 already (see Present)
        }
    }

    /// <summary>Move the device down <paramref name="lines"/> lines (never negative): the one place a blank
    /// line reaches the medium, so a margin line, a page-fill line and an ADVANCING line are the same byte.</summary>
    private void AdvanceLines(int lines)
    {
        if (LineDelimiterOnlyFrames) return;   // the travel has no image on this medium (see Advance)
        for (int i = _lineEndedAhead ? 1 : 0; i < lines; i++) _writer!.WriteAdvance(_lineEnd);
        if (lines > 0) _lineEndedAhead = false;
        if (lines > 0) _device = DeviceLine.Fresh;   // the travel ended the line the device stood on
    }

    // ── READ ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Sequential <c>READ … {NEXT | PREVIOUS}</c> (ISO §2023:14.9.30 Format 1). Returns the record image
    /// (padded to the record width) in <paramref name="image"/> and <see langword="true"/> on success;
    /// <see langword="false"/> at end-of-file / beginning-of-file (AT END, status 10) or any unsuccessful read.
    /// Sets the status.
    /// <para><paramref name="previous"/> is §2023:14.9.30.4 GR19's read kind, taken from the statement's PREVIOUS
    /// phrase. It selects the record NUMBER (GR21 rules b/c), and nothing else about the read changes, which is
    /// why the reposition below feeds the same physical read body rather than a second reader.</para></summary>
    public bool Read(bool previous, out string image)
    {
        try { return ReadRecord(previous, out image); }
        catch (IOException) { image = Area.BlankRecordArea(); return ReadFailed(); }   // '30' - see ReadFailed
        catch (RecordFormatRefusal refused) { image = Area.BlankRecordArea(); return ReadUnsuccessful(refused.Status); }   // '45' / '30': see InternalRecord
    }

    /// <summary>The READ-SIDE medium boundary's one catch shape, the twin of the write side's
    /// (<see cref="WriteRecord"/>'s summary), written at each public entry point that reads the
    /// medium, <see cref="Read"/> and <see cref="StartFirstLast"/>, and nowhere below them. A host failure while
    /// the record is being fetched (a region another process has locked, a device error) is §2023:9.1.13.6 GR1's
    /// permanent error: <i>"I-O status = 30. A permanent error exists and no further information is available
    /// concerning the input-output operation."</i> So the <see cref="IOException"/> never escapes the statement,
    /// as with the OPEN, CLOSE, WRITE and REWRITE arms of this connector. The READ is unsuccessful, so §2023:14.9.30.4 GR18 sets the file position
    /// indicator to "no valid record position" (the next sequential READ is then '46', §2023:9.1.13.7 GR6); the
    /// status reaches the §2023:9.1.13.1 exception path (USE procedures, the Annex A.1 item 103 action) like any
    /// other '30'. It is also the terminal of the one '30' a READ decides without an exception, a PREVIOUS
    /// read on a stream that cannot be positioned (§2023:14.9.30.4 GR20), so that arm invalidates the same way.</summary>
    private bool ReadFailed() => ReadUnsuccessful(FileStatusCode.PermanentError);

    /// <summary>A READ's unsuccessful exit in this connector's <see langword="bool"/> shape: the one terminal
    /// <see cref="FileConnector.Unsuccessful"/> (§2023:14.9.30.4 GR18), then <see langword="false"/>.</summary>
    private bool ReadUnsuccessful(string status)
    {
        Unsuccessful(status);
        return false;
    }

    /// <summary>The body of <see cref="Read"/>, inside its medium-boundary catch.</summary>
    private bool ReadRecord(bool previous, out string image)
    {
        image = Area.BlankRecordArea();
        if (SequentialReadGuard() is { } guard) return ReadUnsuccessful(guard);   // '47'/'46'/'10': FileConnector
        if (_reader is null) return ReadUnsuccessful(FileStatusCode.ReadNotOpenForInput);   // '47'
        MetAnUnaskedRecord = false;
        var before = new ReadIndicator(_codec.ReadPosition, _readOrdinal, _startEstablished);

        // §2023:14.9.30.4 GR21, "When the file is a sequential file": the direction selects the record NUMBER, so a
        // backward read is a reposition to that ordinal followed by the ordinary physical read. Rule e), "If no
        // record is found that satisfies the above rules, the at end condition exists", is the target-below-1
        // arm; §2023:14.9.30.4 GR24 then sets '10' and the AT END imperative runs, exactly as it does at EOF.
        // The direction is the statement's phrase through MovesBackward, so COBOL-85's OPEN … REVERSED reaches
        // the same reposition rather than a second backward walk of its own.
        if (MovesBackward(previous))
        {
            long target = TargetReadOrdinal(previous);   // the STATEMENT's phrase: MovesBackward owns the XOR
            if (target < 1) return ReadUnsuccessful(FileStatusCode.AtEnd);   // GR21 e + GR24 b)
            // §2023:14.9.30.4 GR20: "If the PREVIOUS phrase is specified, the physical file associated with the file
            // connector referenced by file-name-1 shall be a single reel/unit mass storage file." A stream that
            // cannot be positioned is not one; report the permanent error rather than silently reading something
            // else (the same posture the non-seekable REWRITE arm below takes).
            if (!SeekToOrdinal(target)) return ReadFailed();   // '30'
        }
        _startEstablished = false;   // this READ consumes a START-established indicator (GR21 b), in either direction

        // §2023:14.9.30.4 GR14 (READ) / §2023:9.1.13.2 GR3: a RECORD-sequential physical record whose length is outside the file's
        // min/max record size is a successful read with status '04' (the record is still delivered). A 2023 line
        // sequential file is excluded (its long line is '06', its short one no conflict) and a line-framed file of an
        // earlier edition is not (LineSequentialFileRules).
        bool shortLong = false;
        bool lineTooLong = false;
        bool lineBadChar = false;
        if (_codec is LineRecordCodec lineForm)
        {
            // §2023:14.9.30.4 GR15: an over-length line-sequential record is truncated on the right to the record width, the
            // READ is successful with I-O status '06', and the file position indicator references the next unread
            // character IN THE RECORD (NOTE 3), a subsequent READ continues the remainder up to the line delimiter.
            // The line form's remainder models that FPI: service a pending remainder before reading a new physical line
            // (a served remainder is only part of its physical line, §2023:14.9.35.4 GR17a).
            string? line;
            string? onMedium = null;   // a FORMAT file's line as it stands on the medium: the line character set is about that text, not the record area's
            if (lineForm.TakeRemainder() is { } remainder) line = remainder;
            else if (NextAskedFrame(ref before, out _) is { } physical) { onMedium = physical; line = InternalRecord(physical, physical.Length, null); }   // FORMAT: the record area's form (§2023:13.18.24.4 GR9)
            else return MetAnUnaskedRecord ? AskFirst(before) : ReadUnsuccessful(FileStatusCode.AtEnd);   // GR24 b)
            // The bound is GR15's "maximum size specified by the record description entries" (MaxRecordSize): the record
            // area's width, except for a variable-length record and for a Format 2 RECORD clause whose
            // integer-3 exceeds every description, which sizes the file's records (RecordArea.RecordMax).
            bool truncated = line.Length > Area.MaxRecordSize;
            if (truncated)
            {
                Area.NoteRecordRead(line[..Area.MaxRecordSize], null, readLength: line.Length);   // a line carries no extent table
                image = Area.Fit(Area.CurrentRecord);
            }
            else { Area.NoteRecordRead(line, null); image = Area.Fit(line); }   // §2023:14.9.30.4 GR15 fill: national-aware
            if (!LineSequentialFileRules)
            {
                // Before 2023 the line is only the record's frame (LineSequentialFileRules): the record read
                // is the line, and §1985:VII.4.4.4 GR13 (§2002:14.8.29.3 GR13, §2014:14.9.29.3 GR14) makes a record shorter
                // than the minimum or longer than the maximum size a record length conflict ("the record is truncated on
                // the right to the maximum size", the READ successful with '04') and the next READ reads the next record,
                // so no remainder is kept. The line sequential character set (GR16's '09') is a 2023 line sequential rule.
                shortLong = Area.RecordLengthConflicts(line.Length);
            }
            else
            {
                if (truncated)
                {
                    lineForm.KeepRemainder(line[Area.MaxRecordSize..]);
                    lineTooLong = true;
                }
                // §2023:14.9.30.4 GR16: "If the execution of the READ statement is successful but the record area
                // contains one or more characters not in the implementor-defined character set for a line
                // sequential file, the I-O status in the read file connector is set to '09'" (§2023:9.1.13.2 GR7).
                // Tested on the delivered record area, which is what GR16 names, so a character in the unread
                // remainder of an over-length line belongs to the READ that delivers it, not to this one. GR16 is
                // stated after GR15 and asks only that the read be successful, so it also lands on a truncated
                // ('06') read; the status arbitration below follows that order.
                // The delivered record area of a variable-length group is the whole contiguous line (D-FRA (x)), not
                // just its RecordWidth fixed run, so the set is asked of the delivered line at its own width: a control
                // character in a dynamic member past the fixed run is '09', as the WRITE's GR23 and the REWRITE's GR17 d)
                // answer '71' for it. For every other record the delivered line is at most
                // RecordWidth wide, so the fitted image holds the same characters.
                string delivered = lineTooLong ? Area.CurrentRecord : line;
                lineBadChar = RecordAreaOutsideLineCharacterSet(Format is not null ? onMedium ?? "" : delivered.Length > Area.Width ? delivered : image, Area.National && Format is null);
            }
        }
        else if (NextAskedFrame(ref before, out RecordExtents? extents) is { } physicalRecord)
        {
            // FORMAT / SELECT WHEN: the record area's form (§2023:13.18.24.4 GR9; §2023:13.18.51.4 GR3). The RECORD clause bounds the record on the medium
            // (§2023:14.9.51.4 GR14), so a longer one is truncated on the right (GR14) before its items are restored.
            int past = Format is not null && Area.IsVarying ? Math.Max(0, physicalRecord.Length - Area.VaryMax) : 0;
            string data = InternalRecord(physicalRecord, physicalRecord.Length - past, extents);
            Area.NoteRecordRead(data, extents, readLength: data.Length + past);
            image = Area.Fit(data);   // §2023:14.9.30.4 GR14/GR15 fill: national-aware
            // A VARYING record outside the file's min/max is §2023:14.9.30.4 GR14's '04' (§2023:9.1.13.2 GR3): its
            // length is the frame's length word. A FIXED-length record sequential file carries no length at all,
            // §2023:9.1.7.2 makes a record sequential record's length "determined by any information the implementor
            // may add to the record on the physical storage medium", and this format adds none (docs/conformance
            // DOC-A.1-146 (a); GnuCOBOL's fixed-length format), so its physical record is the
            // next integer-1 bytes of the reading description. Such a record is never longer
            // than the maximum, by that definition, and is shorter only at the end of the file: that partial
            // final record is the '04'. A file written under another record length is not detected here, no
            // boundary exists on the medium to detect it by; RecordLayoutNotice reports the arithmetic case at
            // OPEN.
            shortLong = Area.RecordLengthConflicts(physicalRecord.Length);
        }
        else return MetAnUnaskedRecord ? AskFirst(before) : ReadUnsuccessful(FileStatusCode.AtEnd);   // GR24 b)
        _readOrdinal++;   // the record just made available is ordinal N+1 (§2023:9.1.16 lock identity)
        ReadSucceeded(lineBadChar ? FileStatusCode.LineRecordInvalidCharRead   // '09' §2023:14.9.30.4 GR16: stated after GR15, so it wins over '06'
            : lineTooLong ? FileStatusCode.LineRecordTooLong
            : shortLong ? FileStatusCode.RecordLengthShortLong : FileStatusCode.Success);
        return true;
    }

    /// <summary>Whether the record a READ would make available is there, asked before its lock is: a record that is not there has none (§2023:9.1.16 locks records), and a READ at the end of
    /// the file that locked one would refuse the WRITE that brings it. A host that does not say leaves the answer to the retrieval.</summary>
    internal bool RecordIsThere(bool previous)
    {
        try
        {
            if (!TryStartOfTheNext(previous, out long start)) return false;
            // In every record form any byte behind the last record is part of one. The unread rest of a line is part of a record that is there, and a device that has no length
            // (a FIFO) is asked by reading it.
            return _codec is LineRecordCodec { Remainder: not null } || _reader?.BaseStream is not { CanSeek: true } data || start < data.Length;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return true; }
    }

    /// <summary>Where the record begins that the next READ would make available, if there is one.</summary>
    private bool TryStartOfTheNext(bool previous, out long start)
    {
        start = _codec.ReadPosition;
        return !MovesBackward(previous) || (TargetReadOrdinal(previous) is > 0 and var ordinal && _reader is { BaseStream: { CanSeek: true } stream }
            && _codec.TryStartOf(stream, ordinal, out start));
    }

    /// <summary>The READ in progress found no record there (<see cref="RecordIsThere"/>) and asked for no lock.</summary>
    internal bool NoRecordWasThere { private get; set; }

    /// <summary>The last READ step met a record that has come since <see cref="NoRecordWasThere"/>, and made it not available: the statement runs again and asks for its lock.</summary>
    internal bool MetAnUnaskedRecord { get; private set; }

    /// <summary>The next physical record as the READ may make it available. <paramref name="before"/>, the file position indicator the READ found, has its place in the content that the file has.</summary>
    private string? NextAskedFrame(ref ReadIndicator before, out RecordExtents? extents)
    {
        string? frame;
        while (true)
        {
            try
            {
                frame = NextFrame(out _, out extents);
                break;
            }
            catch (ContentReplacedException) { before = before with { Position = FindTheRecordNumberAgain() }; }
        }
        if (frame is null || !NoRecordWasThere) return frame;
        MetAnUnaskedRecord = true;
        extents = null;
        return null;
    }

    /// <summary>A COMMIT of another run unit has replaced the content of the file. The file position indicator is the number of a record (§2023:9.1.11) and only CLOSE, OPEN, READ and START
    /// change it, so the READ goes on behind the record of that number in the content there is now (§2023:14.9.30.4 GR21), and finds none where that has no more records.</summary>
    /// <returns>Where the next record begins.</returns>
    private long FindTheRecordNumberAgain()
    {
        long number = _readOrdinal;
        while (true)
        {
            View.TakeTheContentAsItIs();
            _codec.ForgetTheFrames();
            SeekToRecord(0, 0);
            try
            {
                for (long passed = 0; passed < number && NextFrame(out _, out _) is not null; passed++) { }
                _readOrdinal = number;
                return _codec.ReadPosition;
            }
            catch (ContentReplacedException) { }   // and again
        }
    }

    /// <summary>The file position indicator a READ found: the next record's place, the ordinal before it and whether a START set it.</summary>
    private readonly record struct ReadIndicator(long Position, long Ordinal, bool StartEstablished);

    /// <summary>The end of a READ step that met a record without having asked for its lock (<see cref="MetAnUnaskedRecord"/>): the file position indicator is as the READ found it.</summary>
    private bool AskFirst(ReadIndicator before)
    {
        SeekToRecord(before.Position, before.Ordinal);
        _startEstablished = before.StartEstablished;
        Status = FileStatusCode.RecordLocked;
        return false;
    }

    /// <summary>Position the reader at the first character of record <paramref name="ordinal"/> (1-based) so the
    /// ordinary read body delivers it: the one reposition, used by the §2023:14.9.30.4 GR21 backward read.
    /// <para>Returns false when the physical file cannot support it, which §2023:14.9.30.4 GR20 makes the program's
    /// error rather than a behaviour: a stream that cannot seek, or a LINE SEQUENTIAL file, for which
    /// §2023:14.9.30.3 SR7 forbids the PREVIOUS phrase outright, so the binder has already reported COBOL1720 and
    /// this arm is the defensive floor under <c>--permissive</c>.</para>
    /// <para>The record form answers where the record starts (<see cref="RecordCodec.TryStartOf"/>: arithmetic on a
    /// fixed-width record-sequential file, the frame index on a RECORD VARYING one). The codec answers only where the
    /// record starts; the reposition itself is
    /// <see cref="SeekToRecord"/>, the one primitive that also resets every derived read fact:
    /// a second seek-and-discard here would be the same rule written twice.</para></summary>
    private bool SeekToOrdinal(long ordinal)
    {
        while (true)
        {
            try
            {
                if (ordinal < 1 || _reader is not { BaseStream: { CanSeek: true } stream } || !_codec.TryStartOf(stream, ordinal, out long start))
                    return false;
                SeekToRecord(start, ordinal - 1);   // the shared read body's post-increment then lands on `ordinal`
                return true;
            }
            catch (ContentReplacedException) { FindTheRecordNumberAgain(); }   // where the record starts was asked of the content before
        }
    }

    /// <summary>The one physical framing walk for the three on-disk shapes a sequential file has: a
    /// newline-delimited line, a length-framed RECORD VARYING frame, and a fixed-width block, each its record form's
    /// (<see cref="RecordCodec.ReadPhysicalRecord"/>). Advances the reader by exactly one physical
    /// record, returns its raw data (neither padded nor truncated) in the native character set and reports the
    /// record's byte anchor in <paramref name="frameStart"/>; <see langword="null"/> at end-of-data.
    /// <para>It carries no I-O status, no record-area fill and no §2023:14.9.30.4 GR15 remainder chunking: those
    /// are §2023:14.9.30's rules and belong to <see cref="Read"/>. START's record scan (<see cref="StartFirstLast"/>)
    /// walks the file through it too, with the same framing the reader uses instead of a second copy of it: the byte anchors it needs are exactly the ones REWRITE already tracks.</para>
    /// <para>and it is therefore the one place the read-ahead is checked against the medium. Being the only
    /// walk is what makes <see cref="EnsureReaderCoherent"/> a property of this connector rather than a
    /// courtesy at a call site: the record form holds no reader and is handed this connector's here alone, so every
    /// character this connector ever reads is read below this line (<c>SharedReadCoherenceDriftTests</c>
    /// proves the "only" rather than asserting it).</para>
    /// </summary>
    /// <param name="frameStart">The 0-based byte of the file where the record's data begins.</param>
    /// <param name="extents">The extent table a RECORD VARYING frame carried (D-FRA (v)); null for
    /// every other frame.</param>
    private string? NextFrame(out long frameStart, out RecordExtents? extents)
    {
        for (int wait = 1; ; wait *= 2)
        {
            EnsureReaderCoherent();   // a sibling's release since the buffer was filled
            long from = _codec.ReadPosition;
            try
            {
                using var whole = View.HoldForARecord();
                string? record = _codec.ReadPhysicalRecord(_reader!, out frameStart, out extents);
                _lastReadAdded = View.AddedAt(from);
                if (record is null && _codec is VaryingRecordCodec { Unfinished: > 0 and var unfinished })
                {
                    if (!whole.IsHeld && AnotherRunUnitMayWrite && wait <= SharedAppendStream.LongestWaitForAWholeEnd)
                    {
                        Thread.Sleep(wait);   // its writer may be alive: nothing keeps it away
                        continue;
                    }
                    LostRecords.ReportUnfinishedRecord(HostPath, unfinished);
                }
                return record;
            }
            // Beside a writer of another run unit a RECORD may be seen in part while the host completes the one write that brings it
            // (RecordWriter): the frame is read again from its start, for about a second in all, before it is called torn.
            catch (TornRecordException) when (AnotherRunUnitMayWrite && wait <= SharedAppendStream.LongestWaitForAWholeEnd) { Thread.Sleep(wait); }
        }
    }

    /// <summary>Whether an OPEN EXTEND finds the file ending inside a record: a fixed-length file that is no whole number of records, whose
    /// attributes then conflict with the description ('39'; DOC-A.1-129), or a RECORD VARYING file that is damaged there ('30'); one that ends in a record whose writer died does not count, and
    /// <see cref="_endFound"/> has its place. The records it adds are the successors of the last record (§2023:14.9.51.4 GR18);
    /// after a fraction every one of them would be read shifted, or not at all. An append in progress is not such a fraction (<see cref="IsSoBetweenWrites"/>); one of a
    /// program that takes no lock for it is waited for, as <see cref="NextFrame"/> waits.</summary>
    private bool EndsInsideARecord()
    {
        for (int wait = 1; ; wait *= 2)
        {
            bool fraction = IsSoBetweenWrites(() => Area.IsVarying && !_lineSequential
                ? !FindTheEndOfTheRecords()
                : LayoutDisagrees(out _));
            if (!fraction) return false;
            if (!AnotherRunUnitMayWrite || wait > SharedAppendStream.LongestWaitForAWholeEnd) break;
            Thread.Sleep(wait);
        }
        NoticeIfLayoutDisagrees();
        return true;
    }

    /// <summary>False when the file is damaged at its end.</summary>
    private bool FindTheEndOfTheRecords()
    {
        if (RecordFraming.EndOfTheRecords(HostPath, FormInTheFile) is not { } found) return false;
        _endFound = found.Length < 0 ? null : found;
        if (_endFound is not null) _records.Is(found.End, found.Length);
        return true;
    }

    /// <summary>Whether <paramref name="damaged"/> is so of the file itself and not of a write that another connector is in the middle of (§2023:14.9.51.4 GR19 lets it add records beside this
    /// one). Asked with no lock first, so that an OPEN of a sound file pays nothing.</summary>
    private bool IsSoBetweenWrites(Func<bool> damaged)
    {
        if (!damaged()) return false;
        if (!HostFile.AdmitsAnotherWriter(HostShare)) return true;
        using var file = Medium.OpenAuxiliary(HostPath, FileMode.Open, FileAccess.Read);
        return Host.SharedAppendStream.BetweenWrites(file, damaged);
    }

    string RecordCodec.IConnector.FromMedium(string mediumImage) => FromMedium(mediumImage);

    /// <inheritdoc/>
    int RecordCodec.IConnector.FixedRecordLength => FixedRecordLength;

    bool RecordCodec.IConnector.TranslatesByRecordPlan => Format is not null;

    RecordArea RecordCodec.IConnector.Area => Area;

    RecordForm RecordCodec.IConnector.Form => FormInTheFile;

    long RecordCodec.IConnector.CountThrough(Func<Stream, long> count) => WithCountingStream(count);

    long RecordCodec.IConnector.FileLength => CommitControlled ? WithCountingStream(static view => view.Length) : HostFile.LengthOf(HostPath);

    // ── REWRITE ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Sequential <c>REWRITE record</c> (ISO §2023:14.9.35): replace the last-read record in place. Valid only
    /// when open I-O (else 49) and the immediately-previous op was a successful READ (else 43).
    /// <paramref name="length"/> is §2023:13.18.43.4 GR13's number of bytes in the record: the DEPENDING item's
    /// content (a), or the number of bytes in record-name-1 (b/c), which the compiler passes for a fixed-length
    /// file; −1 = the image's own length on a variable-length file, the record area's width on a fixed one.
    /// The size rules then split on the ORGANIZATION, never on fixed-versus-varying: see
    /// <see cref="RewriteRecordSequential"/> and <see cref="RewriteLine"/>.</summary>
    /// <param name="image">The image of the record area.</param>
    /// <param name="length">The record's length in bytes, or -1 as described above.</param>
    /// <param name="extents">The replacing record's extent table (D-FRA (v)). The frame keeps its
    /// size (GR16), so it replaces the table the replaced frame carried only when it has as many components; a
    /// frame whose table cannot take it has that table VOIDED (it would otherwise describe the replaced record),
    /// and a frame that carried none stays without one: the record then reads back by the take step.</param>
    /// <param name="nationalRecord">Whether the record is of class national.</param>
    public string Rewrite(string image, int length = -1, RecordExtents? extents = null, bool nationalRecord = false)
    {
        try { return RecordProcessed(RewriteRecord(image, length, extents, nationalRecord)); }
        catch (IOException refused) { return Status = StatusOfRefusedWrite(refused); }   // '34' / '30': see Write
    }

    /// <summary>The body of <see cref="Rewrite"/>, inside its medium-boundary catch: the all-organization
    /// preconditions, the §2023:13.18.43.4 GR14a bounds of a variable-length file, and then one dispatch on the
    /// organization, because that is the axis §2023:14.9.35.4 states its size rules on, GR16 under "For a record
    /// sequential file", GR17 under "For a line sequential file".
    /// <para>So GR16 binds fixed-length and variable-length record sequential files alike, and never a line
    /// sequential one, whose shorter record GR17 c) pads.</para></summary>
    private string RewriteRecord(string image, int length, RecordExtents? extents, bool national)
    {
        if (MutationOpenModeGuard() is { } notIO) return Status = notIO;   // '49' §2023:14.9.35.4 GR3 / §2023:14.9.10.4 GR1
        if (!PrevOpWasSuccessfulRead) return Status = FileStatusCode.NoSuccessfulReadBeforeDeleteRewrite;
        // A file with a FORMAT clause is never opened I-O (§2023:14.9.27.3 SR9: "The I-O phrase shall not be specified if the FORMAT clause is specified"), but a file whose
        // SELECT WHEN clauses and CODE-SET clause make it translate by record plan is: its record crosses the medium translated here too, as at WRITE
        // (§2023:13.18.13.4 GR4, GR6 b; §2023:13.18.51.4 GR1 names REWRITE).
        // The record area past the program's storage keeps the record the READ delivered (RecordArea.WithAreaTail).
        if (ImplicitRecord is null) image = Area.WithAreaTail(image, length, extents);
        NameItems(image, extents);
        if (Format is not null && ExternalRecord(ref image, ref length, ref national, ref extents) is { } untranslated) return Status = untranslated;
        // §2023:13.18.43.4 GR13: the number of bytes in the record: data-name-1's content (a), else the bytes in the
        // record (b/c), which the compiler passes for a record of a fixed-length file and which the FILE phrase's implicit
        // record has itself. −1 is the image's own length.
        int len = length >= 0 ? length : ImplicitRecord is { } sent ? sent.Length : Area.IsVarying ? image.Length : Area.Width;
        // §2023:13.18.43.4 GR14a / §2023:9.1.13.7 item 4 a): a record outside the RECORD IS VARYING bounds, whatever
        // the organization.
        if (Area.OutsideRange(len)) return Status = FileStatusCode.RecordSizeViolation;
        // Before 2023 a line-framed file is a sequential file (LineDelimiterOnlyFrames): §2023:14.9.35.4 GR17
        // is the line sequential file's rule, and the earlier editions' REWRITE has the sequential size rule alone.
        // The record being replaced is the record form's: the last line a line form read, the last block a block form read.
        return _codec switch
        {
            LineRecordCodec lineForm when LineDelimiterOnlyFrames => RewriteFramedRecord(lineForm, image, len, national),
            LineRecordCodec lineForm => RewriteLine(lineForm, image, len, national),
            BlockRecordCodec blockForm => RewriteRecordSequential(blockForm, image, len, extents, national),
            _ => throw new System.Diagnostics.UnreachableException($"a sequential record form this REWRITE does not know: {_codec.GetType().Name}"),
        };
    }

    /// <summary>The REWRITE of a line-framed file of an edition before 2023 (<see cref="LineDelimiterOnlyFrames"/>), whose
    /// delimiter only frames a sequential file's record (§1985:VII.2.8.4 GR1), so the sequential REWRITE's size rule binds it
    /// with no exception for the delimiter method: §1985:VII.4.5.4 GR10, <i>"If the number of character positions specified in
    /// the record referenced by record-name-1 is not equal to the number of character positions in the record being replaced,
    /// the execution of the REWRITE statement is unsuccessful, the updating operation does not take place"</i>, with the I-O
    /// status '44' (§1985:VII.1.3.5, a boundary violation: "the record is not the same size as the record being replaced").
    /// The record being replaced is the whole line the READ took (<see cref="LineRecordCodec.LastCharacters"/>), so the REWRITE after a
    /// READ that truncated a longer line ('04', §1985:VII.4.4.4 GR13) is '44' by this rule and not by 2023's GR17 a). A
    /// record of the same character positions whose characters take another number of bytes on the medium
    /// (<c>docs/conformance/7/DOC-A.1-115.md</c>) cannot replace the line in place either, and is '44' too: on the medium it
    /// is not the same size. The line character set's refusal stays where the WRITE has it (<see cref="WriteRecord"/>'s
    /// '71', the condition a program of an edition before 2023 is told as its documented 9x '99', <see cref="IoStatus1985"/> and
    /// <see cref="IoStatus2002"/>, <c>docs/conformance/7/DOC-A.1-150.md</c>).</summary>
    private string RewriteFramedRecord(LineRecordCodec replaced, string image, int len, bool national)
    {
        if (InPlaceStream(replaced.LastStart) is not { } stream) return NotRewritableInPlace();
        if (NotSizeOfReplaced(len, replaced.LastCharacters)) return Status = FileStatusCode.RecordSizeViolation;   // '44' §1985:VII.4.5.4 GR10, §2002:14.8.33.3 GR16
        string record = RecordArea.FitRecord(image, len, national);
        if (MediumLength(record, national) != replaced.LastBytes) return Status = FileStatusCode.RecordSizeViolation;   // '44': not the same size on the medium
        if (RecordAreaOutsideLineCharacterSet(image, national)) return Status = FileStatusCode.LineRecordInvalidChar;
        return OverwriteInPlace(stream, replaced.LastStart, record, national);   // '00': the record replaced, its size and its delimiter unchanged
    }

    /// <summary>§2023:14.9.35.4 GR16's comparison: is the record sent, <paramref name="len"/> bytes, or the FILE phrase's operand it is
    /// sent from (<see cref="FileConnector.ImplicitRecord"/>) not of the size <paramref name="replaced"/> of the record being replaced?</summary>
    private bool NotSizeOfReplaced(int len, int replaced) => len != replaced || ImplicitRecord is { } sent && sent.Length != replaced;

    /// <summary>§2023:14.9.35.4 GR16: <i>"For a record sequential file, if the number of bytes in the data item
    /// referenced by identifier-1, the runtime representation of literal-1, or the record referenced by
    /// record-name-1 is not equal to the number of bytes in the record being replaced, the execution of the
    /// REWRITE statement is unsuccessful and the I-O status in the rewrite file connector is set to '44'"</i>
    /// (§2023:9.1.13.7 item 4 b)). Every record sequential file, fixed-length or variable: a fixed file's records are
    /// integer-1 bytes (§2023:13.18.43.4 GR6), so a shorter record description cannot replace one, and GR14 then
    /// leaves the record and the record area as they were. The frame therefore never changes size, which is
    /// what makes the overwrite in place exact.</summary>
    private string RewriteRecordSequential(BlockRecordCodec replaced, string image, int len, RecordExtents? extents, bool national)
    {
        // The bytes of the record being replaced are those of the record that was read (RecordReadLength), not LastReadLength, which a READ of
        // a record longer than the RECORD VARYING maximum caps at the maximum (the delivered length).
        if (NotSizeOfReplaced(len, Area.RecordReadLength)) return Status = FileStatusCode.RecordSizeViolation;   // '44' GR16
        if (InPlaceStream(replaced.LastBlockStart) is not { } stream) return NotRewritableInPlace();
        string record = RecordArea.FitRecord(image, len, national);
        if (RecordDataHasCharacterWithoutByteImage(record, national))
            return Status = FileStatusCode.CharacterWithoutByteImage;   // '91' - the WRITE's rule
        int tableCount = replaced.LastTableCount;
        if (tableCount < 0) return OverwriteInPlace(stream, replaced.LastBlockStart, record, national);
        RecordExtents? replacing = RecordArea.Framed(record, image, extents).Extents;
        RecordExtents kept = replacing is not null && replacing.Count == tableCount
            ? replacing : RecordFraming.VoidExtents(tableCount);
        var table = new byte[RecordFraming.ExtentTableBytes(kept)];
        RecordFraming.EncodeExtentTable(table, kept);
        return OverwriteInPlace(stream, replaced.LastBlockStart - table.Length, table, record, national);
    }

    /// <summary>§2023:14.9.35.4 GR17, the line sequential REWRITE, in its own order: a) a READ that transferred only
    /// part of the record ⇒ '44' (§2023:9.1.13.7 item 4 d)); b) a record of more bytes than the record being replaced
    /// ⇒ '44'; d) a record area holding a character outside the line sequential character set ⇒ '71', the rules'
    /// own order, b) ahead of d), so a too-long record holding such a character is a size violation; c) a record of fewer bytes is space-filled to the replaced record's length and replaces it ⇒ '00'.
    /// <para>b) and c) compare <paramref name="len"/>: the number of bytes in record-name-1 (or data-name-1's
    /// content), untrimmed. The trailing-space rule a line sequential WRITE applies (§2023:14.9.51.4 GR21, "any spaces
    /// to the right of the rightmost non-space character are not transferred") is a WRITE rule; GR17 has none,
    /// and comparing the trimmed content would let a 10-byte record-name-1 replace a 2-byte line whenever its last
    /// eight bytes are spaces. The replacement is the record padded to the replaced line's
    /// length, so the physical byte span and the delimiter's position are unchanged.</para></summary>
    private string RewriteLine(LineRecordCodec replaced, string image, int len, bool national)
    {
        if (InPlaceStream(replaced.LastStart) is not { } stream) return NotRewritableInPlace();
        if (replaced.LastPartial) return Status = FileStatusCode.RecordSizeViolation;   // '44' GR17 a)
        // b) and c) compare BYTES, the record's bytes on the medium against the bytes of the record it replaces in
        // place (DOC-A.1-115): under a one-byte encoding that is its length; a UTF-8 character may take two to four.
        // b) is stated before d) and is tested before it (the line sequential sibling of the WRITE reorder): MediumLength is total, so it measures a record whose character has no byte image too.
        string record = RecordArea.FitRecord(image, len, national);
        int bytes = MediumLength(record, national);
        // GR17 b) names the FILE phrase's operand as well as the record: the operand a DEPENDING ON item would cut is measured whole.
        if (bytes > replaced.LastBytes || ImplicitRecord is { } sent && MediumLength(sent, national) > replaced.LastBytes)
            return Status = FileStatusCode.RecordSizeViolation;   // '44'
        // GR17 d) routes through the shared set: a REWRITE and a WRITE of the identical record
        // area reach the identical verdict (Annex A.1 item 115).
        if (RecordAreaOutsideLineCharacterSet(image, national)) return Status = FileStatusCode.LineRecordInvalidChar;   // '71' GR17 d)
        // c) space-fills to the replaced record's byte length: one space per missing byte, the space is one byte in
        // every encoding, and a NATIONAL area's space is a two-char pair in the image but one UTF-8 byte on the medium.
        int perByte = MediumEncoding is MediumEncoding.Utf8 && national ? NationalImage.BytesPerNational : 1;
        int filled = len + ((replaced.LastBytes - bytes) * perByte);
        return OverwriteInPlace(stream, replaced.LastStart, national || Format is null ? RecordArea.FitRecord(record, filled, national) : record.PadRight(filled, RecordSpace), national);   // '00' GR17 c)
    }

    /// <summary>A REWRITE whose record cannot be overwritten in place (a stream that cannot seek or write, or no
    /// record anchor) reports §2023:9.1.13.6 GR1's permanent error, so the program's FILE STATUS and declarative
    /// path observe it (never a silent no-op).</summary>
    private string NotRewritableInPlace() => Status = FileStatusCode.PermanentError;

    /// <summary>The I-O reader's base stream when the record at <paramref name="anchor"/> can be overwritten in place (a
    /// record anchor exists and the stream can seek and write) else <see langword="null"/>, which every REWRITE arm answers
    /// with <see cref="NotRewritableInPlace"/> (the one guard the three arms ask, each at its own point in
    /// its rule's order).</summary>
    private FileViewStream? InPlaceStream(long anchor) =>
        anchor >= 0 && _reader is { BaseStream: FileViewStream { CanSeek: true, CanWrite: true } stream } ? stream : null;

    /// <summary>The one in-place overwrite: the record-sequential and the line-sequential REWRITE arms
    /// differ in the rules that VALIDATE the replacement (§2023:14.9.35.4 GR16/GR20 versus GR17 a)-d)) and not at
    /// all in what they then do to the physical file, so the release itself is written once.
    /// <para>The write goes through the I-O reader's own base stream (§2023:14.9.35.4 GR3, a REWRITE replaces the
    /// record the last READ retrieved, through the one connector) and is flushed, because §2023:14.9.35.4 GR4 says
    /// <i>"The successful execution of the REWRITE statement releases a logical record to the operating
    /// environment"</i>: the '00' this returns is a promise that the record is IN the physical file, not that
    /// it is queued. <see cref="NoteRelease"/> then tells the physical file's other connectors, whose
    /// read-ahead would otherwise keep serving the image this call just superseded.</para>
    /// <para>The view's position stays where it was. It is the buffer-fill boundary of the
    /// <see cref="StreamReader"/> above it, not the file position indicator, so this connector's own buffered characters stay valid across its own REWRITE.</para></summary>
    private string OverwriteInPlace(FileViewStream stream, long anchor, string content, bool national) =>
        OverwriteInPlace(stream, anchor, [], content, national);

    /// <summary><see cref="OverwriteInPlace(FileViewStream, long, string, bool)"/> with a frame part ahead of the record: the
    /// replacing record's extent table (D-FRA (v)), which is framing, not data of the record, so it
    /// goes to the medium as the one encoder's bytes (<see cref="RecordFraming.EncodeExtentTable"/>) and is never
    /// converted to the file's coded character set.</summary>
    private string OverwriteInPlace(FileViewStream stream, long anchor, ReadOnlySpan<byte> framing, string content, bool national)
    {
        // Every REWRITE arm's validation has run; the lock request is the last check, asked here once.
        if (RefusedAtCommit() is { } lockRefused) return Status = lockRefused;   // '54' / '53'
        // The REWRITE arm's §2023:13.18.13.4 GR6 b boundary, for the same reason EmitRecord is the WRITE arm's:
        // `content` is the record's data in the NATIVE character set, and what goes on the medium is the file's
        // coded character set. Being the one in-place overwrite makes this the one place either arm converts.
        byte[] bytes = FileCharacterSet.Medium.GetBytes(MediumData(content, national));
        if (HoldTheRecord(() => LastReadRecordId, isAdded: false, out var recordHeld) is { } locked) return Status = locked;   // '51': another connector locked it after the statement's own test
        using var held = recordHeld;
        byte[] whole = framing.Length == 0 ? bytes : [.. framing, .. bytes];   // one write: a reader beside this connector never meets a part of it
        // The record that the last READ made available (§2023:14.9.35.4 GR5) went with the old content when a COMMIT of another run unit replaced it, and so did every REWRITE that came before
        // that COMMIT. This one is as if it had come before it too: successful, and nothing is written, for what stands at the place now is another record.
        if (!stream.Rewrite(anchor, _readOrdinal, whole)) return Status = FileStatusCode.Success;
        NoteRelease();                  // …and announced, so no sibling reader serves the superseded image
        return Status = FileStatusCode.Success;
    }

    // ── START (ISO §2023:14.9.41, SEQUENTIAL FILES, General rules 1-7 and 20/21) ─────────────────────────────────

    /// <inheritdoc/>
    internal override string WriteOperation(string image, int length, Func<LinagePage>? page, WriteAdvance advance,
        RecordExtents? extents, bool nationalRecord) => advance.Kind is WriteAdvanceKind.None
        ? Write(image, length, page, extents, nationalRecord)
        // §2023:14.9.51.4 GR25 e)/f): one advance, placed by the statement's words; the combined COBOL-2023
        // BEFORE AFTER form arrives as Before, because GR25 f) puts its advance after the presentation
        // exactly as GR25 e) does (there is no third, two-amount arm). The record length rides
        // this arm too: §2023:14.9.51.4 GR14's bound is an all-files rule, not a plain-WRITE one.
        : WriteAdvancing(image, advance.Lines, advance.Kind == WriteAdvanceKind.Before, page, length, nationalRecord, extents);

    /// <inheritdoc/>
    internal override string RewriteOperation(string image, int length, RecordExtents? extents, bool nationalRecord) =>
        Rewrite(image, length, extents, nationalRecord);

    /// <inheritdoc/>
    internal override string ReadStep(bool previous, out string image)
    {
        Read(previous, out image);
        return Status;
    }

    /// <summary>§2023:14.9.30.2 has no Format 2 for a sequential file, and the binder screens one: a compiler defect, never a status.</summary>
    internal override string ReadRandomOperation(int keyIndex, string keyedRecordImage, out string image,
        RecordExtents? areaExtents) => throw FileRegistry.MisroutedVerb("keyed READ", SelectName, this);

    /// <summary>§2023:14.9.10.3 SR2 restricts DELETE RECORD to relative and indexed files, and the binder screens it: a compiler
    /// defect, never a status.</summary>
    internal override string DeleteOperation(string keyedRecordImage, RecordExtents? areaExtents) =>
        throw FileRegistry.MisroutedVerb("DELETE RECORD", SelectName, this);

    /// <summary>START FIRST / LAST on a sequential-organization file. §2023:14.9.41.3 SR2 makes these the ONLY two
    /// forms the statement has on this organization, and §2023:14.9.41.4 GR20/GR21 state their outcome:
    /// <list type="bullet">
    /// <item>GR20, <i>"If FIRST is specified, the file position indicator is set to 1 if records exist in the
    /// physical file. If no records exist in the file, or the physical file does not support the ability to
    /// position at the first record, the I-O status value … is set to '23', the invalid key condition exists,
    /// and the execution of the START statement is unsuccessful."</i></item>
    /// <item>GR21, the LAST twin, positioning at <i>"the record number of the last existing logical
    /// record"</i>.</item>
    /// </list>
    /// GR1's open mode is §2023:9.1.13.7 GR7's '47' (<i>"a READ or START statement … not open in the input or I-O
    /// mode"</i>); GR5's absent OPTIONAL file and both GR20/GR21 failure arms are §2023:9.1.13.5 GR3's '23', whose
    /// clause d), <i>"a START statement is attempted on a sequential file that has no records or that does not
    /// support the ability to position at the specified record"</i>, is written for exactly this connector.
    /// <para>An implementation that cannot seek still owes an answer, never an abort: that is the shape of
    /// GR20/GR21's second arm, and it is why this member exists at all. Positioning is inclusive, matching the keyed
    /// connectors: the next sequential READ delivers the record START selected.</para></summary>
    public override string StartFirstLast(bool last)
    {
        // The read-side medium boundary (ReadFailed): the scan below reads the medium. An unsuccessful START
        // invalidates the file position indicator (§2023:14.9.41.4 GR7), exactly as ReadFailed does for a READ.
        while (true)
        {
            try { return StartFirstLastRecord(last); }
            catch (ContentReplacedException) { FindTheRecordNumberAgain(); }   // the scan begins anew in the content there is now
            catch (IOException) { return Unsuccessful(FileStatusCode.PermanentError); }   // '30' §2023:9.1.13.6 GR1
        }
    }

    /// <summary>The body of <see cref="StartFirstLast"/>, inside its medium-boundary catch.</summary>
    private string StartFirstLastRecord(bool last)
    {
        if (StartOpenModeGuard() is { } notOpen) return Unsuccessful(notOpen);   // '47' §2023:14.9.41.4 GR1 + GR7
        if (OptionalAbsent) return StartFail();                        // GR5 / §2023:9.1.13.5 item 3 b)
        // "or the physical file does not support the ability to position at the first/last record": a stream
        // that cannot be repositioned (a pipe or a FIFO) answers '23' here rather than mis-positioning.
        if (_reader is not { BaseStream.CanSeek: true }) return StartFail();

        // The scan is the one framing walk (NextFrame), so the record boundaries START positions on are exactly
        // the ones READ would deliver, including a short final block ('04') and a line-sequential file's
        // physical lines. FIRST stops at the first frame; LAST walks to end-of-data remembering the last one.
        SeekToRecord(0, 0);
        long foundStart = -1, foundOrdinal = 0, seen = 0;
        while (NextFrame(out long frameStart, out _) is not null)
        {
            seen++;
            foundStart = frameStart;
            foundOrdinal = seen;
            if (!last) break;
        }
        if (foundStart < 0) { SeekToRecord(0, 0); return StartFail(); }   // no records exist: GR20/GR21
        SeekToRecord(foundStart, foundOrdinal - 1);
        _startEstablished = true;   // §2023:14.9.30.4 GR21 b: the next READ, NEXT or PREVIOUS, delivers record foundOrdinal
        return StartPositioned();   // a successful START is a reposition: §2023:14.9.30.4 GR21's '46' poison clears
    }

    /// <summary>An unsuccessful START: §2023:14.9.41.4 GR7, <i>"the file position indicator is set to indicate that
    /// no valid record position has been established"</i>, which on this connector is precisely the state
    /// §2023:9.1.13.7 item 6 a) reads back as '46' on the next sequential READ, and the '23' GR20/GR21 name.</summary>
    private string StartFail() => Unsuccessful(FileStatusCode.RecordNotFound);

    /// <summary>Reposition the reader at <paramref name="byteOffset"/>, which shall be the start of a record,
    /// and reset every piece of derived read state so the next <see cref="Read"/> behaves as if the file had
    /// been read up to that point: the logical offsets (both framings), the §2023:14.9.30.4 GR15 unread remainder, the
    /// REWRITE byte anchors (a START is not a READ, so §2023:14.9.35's "record being replaced" does not exist),
    /// the §2023:9.1.16 record ordinal, which becomes <paramref name="ordinalBefore"/> so the next record read is
    /// numbered correctly, and the physical file's release generation the emptied buffer now agrees with.
    /// <see cref="StreamReader.DiscardBufferedData"/> is required: the reader buffers ahead
    /// of the base stream, so seeking the stream alone would keep serving stale characters.</summary>
    private void SeekToRecord(long byteOffset, long ordinalBefore)
    {
        _reader!.BaseStream.Seek(byteOffset, SeekOrigin.Begin);
        _reader.DiscardBufferedData();
        _coherentAt = Physical?.ReleaseGeneration ?? 0;
        _codec.Reposition(byteOffset);
        _readOrdinal = ordinalBefore;
        _startEstablished = false;
    }
}
