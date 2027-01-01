// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The physical form of a SEQUENTIAL file's records on the READ channel, one implementation per record form: a
/// delimited LINE (<see cref="LineRecordCodec"/>), a length-framed RECORD VARYING frame (<see cref="VaryingRecordCodec"/>)
/// and a FIXED-width block (<see cref="FixedRecordCodec"/>). The form is chosen once, when the connector is made, because
/// the organization and the RECORD VARYING clause that decide it are the file's and hold for every OPEN; each OPEN then
/// starts the codec afresh (<see cref="Open"/>).
/// <para>A codec owns the walk of one physical record (<see cref="ReadPhysicalRecord"/>), the read position that walk advances
/// (<see cref="ReadPosition"/>), the byte anchors of the record it last delivered (what an in-place REWRITE replaces,
/// §2023:14.9.35.4 GR16 and GR17), where a record of a given ordinal starts (<see cref="TryStartOf"/>, the backward READ
/// of §2023:14.9.30.4 GR21) and how the records of a byte range are counted (<see cref="CountRecords"/>). It sets no I-O
/// status and decides no statement's rule: the connector keeps every status, the file position indicator's statement
/// facts, the host handles, and the coherence check at the head of the walk.</para>
/// <para>A codec holds no reader. The connector hands its reader to <see cref="ReadPhysicalRecord"/> alone, from its one walk
/// (<c>SequentialConnector.NextFrame</c>), whose first statement is the coherence check, so every character this file is
/// ever read by passes that check (tested by <c>SharedReadCoherenceDriftTests</c>).</para>
/// <para>And <see cref="ReadPhysicalRecord"/> is the READ side's one CODE-SET conversion (§2023:13.18.13.4 GR6a):
/// the frame comes off the medium in the file's coded character set and leaves the codec in the native one.</para></summary>
internal abstract class RecordCodec
{
    /// <summary>What a codec asks of the connector that owns it: the record area's measures, the medium's conversion and
    /// the counting handle, so the codec reaches neither the host nor a status.</summary>
    internal interface IConnector
    {
        /// <summary>The record's data in the native character set (<see cref="FileConnector"/>'s one read conversion).</summary>
        string FromMedium(string mediumImage);

        /// <summary>The file's encoding on the medium (<see cref="FileConnector.MediumEncoding"/>).</summary>
        MediumEncoding MediumEncoding { get; }

        /// <summary>The file translates each record by a record plan (a FORMAT clause, or SELECT WHEN with CODE-SET), so a
        /// record's length on the medium is not the record area's.</summary>
        bool TranslatesByRecordPlan { get; }

        /// <summary>The connector's record area: its width (a fixed block's size) and the maximum size the record
        /// descriptions specify (§2023:14.9.30.4 GR15's bound).</summary>
        RecordArea Area { get; }

        /// <summary>The bytes one record of a fixed-length file occupies on the medium: the record area's width, unless the file's
        /// CODE-SET clause gives a record another size there (§2023:13.18.43.4 GR2).</summary>
        int FixedRecordLength { get; }

        /// <summary>How the records lie in the file.</summary>
        Sharing.RecordForm Form { get; }

        /// <summary>Run <paramref name="count"/> over a handle of the physical file the connector chooses.</summary>
        long CountThrough(Func<Stream, long> count);

        /// <summary>The physical file's length in bytes, read without a handle.</summary>
        long FileLength { get; }
    }

    /// <summary>The connector this codec serves.</summary>
    protected IConnector Connector { get; }

    private protected RecordCodec(IConnector connector) => Connector = connector;

    /// <summary>The codec of a connector's record form: a line sequential file's line, else a RECORD VARYING file's frame,
    /// else a fixed block.</summary>
    internal static RecordCodec For(bool lineSequential, bool varying, IConnector connector) =>
        lineSequential ? new LineRecordCodec(connector)
        : varying ? new VaryingRecordCodec(connector)
        : new FixedRecordCodec(connector);

    /// <summary>The logical byte offset of the next physical record: where a reader whose buffer does not agree with the
    /// medium is put back (<c>SequentialConnector.EnsureReaderCoherent</c>), and the record a lock test asks about.</summary>
    internal abstract long ReadPosition { get; }

    /// <summary>Advance <paramref name="reader"/> by exactly one physical record and return its raw data in the native
    /// character set (neither padded nor truncated), reporting the record's byte anchor in <paramref name="frameStart"/>;
    /// <see langword="null"/> at end-of-data. No I-O status, no record-area fill, no remainder: those are §2023:14.9.30's
    /// rules and the connector's.</summary>
    /// <param name="reader">The connector's reader, at the start of a record.</param>
    /// <param name="frameStart">The 0-based byte of the file where the record's data begins.</param>
    /// <param name="extents">The extent table a RECORD VARYING frame carried (D-FRA (v)); null for every
    /// other frame.</param>
    internal abstract string? ReadPhysicalRecord(StreamReader reader, out long frameStart, out RecordExtents? extents);

    /// <summary>Stand at <paramref name="byteOffset"/>, which shall be the start of a record, with every derived read fact
    /// reset: no record was just read, so §2023:14.9.35's "record being replaced" does not exist.</summary>
    internal abstract void Reposition(long byteOffset);

    /// <summary>The records from <paramref name="first"/> on have moved by <paramref name="by"/> bytes, the read position with them: the COMMIT put them behind records that others had added
    /// (<c>SequentialConnector.AfterCommit</c>). A record that begins before <paramref name="first"/> and did not move whole is no longer the one a REWRITE replaces.</summary>
    internal abstract void Shift(long first, long by);

    /// <summary>What was learned of where the records start is no longer so.</summary>
    internal virtual void ForgetTheFrames() { }

    /// <summary>An OPEN: the codec stands at the start of a physical file it knows nothing of yet.</summary>
    internal virtual void Open() => Reposition(0);

    /// <summary>Where record <paramref name="ordinal"/> (1-based) of <paramref name="stream"/> starts; false when the
    /// form cannot be positioned by ordinal.</summary>
    internal abstract bool TryStartOf(Stream stream, long ordinal, out long start);

    /// <summary>Whether the form positions a record by its ordinal (<see cref="TryStartOf"/>), which a backward retrieval needs: a
    /// medium in a form that does not cannot deliver its records in reversed order, so COBOL-85's OPEN ... REVERSED is ignored
    /// there (§1985:VII.4.3.4 GR10).</summary>
    internal virtual bool PositionsByOrdinal => true;

    /// <summary>The records that start in [<paramref name="from"/>, <paramref name="to"/>) of the physical file, under the
    /// same framing <see cref="ReadPhysicalRecord"/> reads, so a count and a READ can never disagree about what a record is.
    /// <paramref name="indexWholeFile"/> takes a whole-file count (<c>from</c> 0, <c>to</c> <see cref="long.MaxValue"/>)
    /// through a RECORD VARYING file's frame index, so the one pass both counts and leaves the backward READ's
    /// checkpoints (<see cref="FrameIndex.Extend"/>).</summary>
    internal abstract long CountRecords(long from, long to, bool indexWholeFile);

    /// <summary>Fill <paramref name="buf"/> exactly (or to end-of-stream), returning the characters read:
    /// StreamReader.Read may return fewer than requested at an internal buffer boundary, which is not
    /// end-of-data.</summary>
    private protected static int FillChars(StreamReader reader, Span<char> buf)
    {
        int total = 0;
        while (total < buf.Length)
        {
            int n = reader.Read(buf[total..]);
            if (n == 0) break;
            total += n;
        }
        return total;
    }

    /// <summary>The codec's one reused frame buffer, at least <paramref name="length"/> characters: a
    /// fixed-width block and a varying frame's payload are read into it and leave it as the one string the record image
    /// needs, so a READ allocates no record-sized scratch array. Every use copies out before it returns, so no caller
    /// holds it across another.</summary>
    private protected char[] FrameChars(int length)
    {
        if (_frameChars is null || _frameChars.Length < length) _frameChars = new char[Math.Max(length, Connector.Area.Width)];
        return _frameChars;
    }

    /// <summary>The storage <see cref="FrameChars"/> reuses.</summary>
    private char[]? _frameChars;
}

/// <summary>A LINE SEQUENTIAL file's record form: a line, ended by its delimiter (§2023:12.4.5.10.3 GR2; DOC-A.1-114).
/// Besides the read position it owns the §2023:14.9.30.4 GR15 unread remainder of an over-length line and the anchors of
/// the last line read, which §2023:14.9.35.4 GR17's in-place REWRITE replaces.</summary>
internal sealed class LineRecordCodec(RecordCodec.IConnector connector) : RecordCodec(connector)
{
    // Under the Latin-1 channel one char == one byte, so this tracks the physical byte position exactly (the same logical
    // offset discipline as a block's read offset).
    private long _byteOffset;

    // §2023:14.9.30.4 GR15 / NOTE 3: the unread tail of an over-length line, the file position indicator's "next unread
    // character in the record". The next READ returns this (chunked to the record width) before reading a new physical
    // line, so a program using the GR15 multi-read pattern sees the whole logical line, not silent loss.
    private string? _remainder;

    /// <summary>The rest of the line the next READ delivers first, not taken (<see cref="TakeRemainder"/>).</summary>
    internal string? Remainder => _remainder;

    /// <summary>The byte anchor of the last line read, -1 when none: the record a §2023:14.9.35.4 GR17 REWRITE replaces.</summary>
    internal long LastStart { get; private set; } = -1;

    /// <summary>The bytes the last line's record occupies on the medium.</summary>
    internal int LastBytes { get; private set; }

    /// <summary>The character positions of the last line's record, the whole line however much of it the READ delivered:
    /// the size §1985:VII.4.5.4 GR10 compares a REWRITE against on a line-framed file before 2023.</summary>
    internal int LastCharacters { get; private set; }

    /// <summary>The last READ transferred only part of its record (an over-length '06' read, or a served remainder):
    /// §2023:14.9.35.4 GR17a then makes a REWRITE '44'.</summary>
    internal bool LastPartial { get; private set; }

    /// <summary>The last line read ended at the end of the file, with no delimiter. One that has come behind it since, with a record that another connector added, ends that line and is no
    /// record of its own.</summary>
    private bool _isUndelimited;

    /// <summary>The read position is <paramref name="byteOffset"/>, behind the last character of a line whose delimiter was not read (<see cref="_isUndelimited"/>). The line stays the one a REWRITE
    /// replaces.</summary>
    internal void StandBehindAnUndelimitedLine(long byteOffset) => (_byteOffset, _isUndelimited) = (byteOffset, true);

    /// <summary>The one line builder <see cref="ReadPhysicalLine"/> reuses: each line leaves it as its own
    /// string before the next is read.</summary>
    private StringBuilder? _lineBuilder;

    internal override long ReadPosition => _byteOffset;

    /// <summary>The pending §2023:14.9.30.4 GR15 remainder, taken: the READ delivers it instead of a new physical line,
    /// and it is only part of its line (§2023:14.9.35.4 GR17a). Null when none is pending.</summary>
    internal string? TakeRemainder()
    {
        string? remainder = _remainder;
        if (remainder is null) return null;
        _remainder = null;
        LastPartial = true;
        return remainder;
    }

    /// <summary>Keep the unread tail of the line the READ just truncated (§2023:14.9.30.4 GR15).</summary>
    internal void KeepRemainder(string tail) => _remainder = tail;

    internal override string? ReadPhysicalRecord(StreamReader reader, out long frameStart, out RecordExtents? extents)
    {
        extents = null;
        if (_isUndelimited) SkipTheDelimiter(reader);
        frameStart = _byteOffset;
        string? line = ReadPhysicalLine(reader, out int delimBytes);
        if (line is null) return null;
        // A UTF-8 byte-order mark opening the file is not record data (LineSequentialEncoding; DOC-A.1-115).
        int bom = frameStart == 0 && Connector.MediumEncoding is MediumEncoding.Utf8
                  && line.StartsWith(LineSequentialEncoding.Bom, StringComparison.Ordinal)
            ? LineSequentialEncoding.Bom.Length : 0;
        _isUndelimited = delimBytes == 0;
        LastStart = frameStart + bom;                   // byte anchor of the record (§2023:14.9.35.4 GR17 REWRITE)
        _byteOffset += line.Length + delimBytes;        // the channel is one char per BYTE (past data + delimiter)
        LastBytes = line.Length - bom;                  // the BYTES the record being replaced occupies
        string record = Connector.FromMedium(bom == 0 ? line : line[bom..]);
        LastCharacters = record.Length;                 // the record being replaced, in character positions (GR10 before 2023)
        // An over-length read transfers only part (GR17a), measured in the record area's units, as the READ's own
        // truncation is (§2023:14.9.30.4 GR15; a UTF-8 line's characters, not its bytes), and against the same bound: "the
        // maximum size specified by the record description entries" (RecordArea.MaxRecordSize), which is wider than the character
        // window for a variable-length group, whose dynamic members lie outside it (D-FRA; RecordArea.Width
        // would call a whole 9-character line of a 3-character fixed run "partial", and the REWRITE of a record the READ
        // delivered in full would be '44'). A record-plan record is translated whole (RecordFormat); its length on the medium
        // is not the record area's.
        LastPartial = !Connector.TranslatesByRecordPlan && record.Length > Connector.Area.MaxRecordSize;
        return record;
    }

    internal override void Reposition(long byteOffset)
    {
        _byteOffset = byteOffset;
        _isUndelimited = false;
        _remainder = null;
        LastStart = -1;
        LastBytes = 0;
        LastCharacters = 0;
        LastPartial = false;
    }

    private void SkipTheDelimiter(StreamReader reader)
    {
        int next = reader.Peek();
        if (next < 0) return;
        _isUndelimited = false;
        int width = 0;
        if (next == '\n') width = 1;
        else if (next == '\r')
        {
            reader.Read();
            if (reader.Peek() == '\n') width = 2;
            else
            {
                reader.BaseStream.Seek(_byteOffset, SeekOrigin.Begin);   // a carriage return alone is data (DOC-A.1-114)
                reader.DiscardBufferedData();
            }
        }
        if (width == 0) return;
        reader.Read();
        _byteOffset += width;
    }

    internal override void Shift(long first, long by)
    {
        _byteOffset += by;
        if (LastStart >= first) LastStart += by;
        else if (by != 0) LastStart = -1;
    }

    /// <summary>A line sequential file has no ordinal positioning: §2023:14.9.30.3 SR7 forbids the PREVIOUS phrase on one,
    /// so the binder has already reported COBOL1720 and this is the defensive floor under <c>--permissive</c>.</summary>
    internal override bool TryStartOf(Stream stream, long ordinal, out long start)
    {
        start = 0;
        return false;
    }

    /// <inheritdoc/>
    internal override bool PositionsByOrdinal => false;

    /// <summary>Counted under the same delimiter rule <see cref="ReadPhysicalLine"/> applies (DOC-A.1-114): a record ends
    /// at an LF (a CR LF pair ends at its LF) and a lone CR is data, so the count is the LF bytes plus a final record with
    /// no delimiter. StreamReader.ReadLine would also end a record at a lone CR (a rule the reader does not apply) and decode and allocate a string per line besides.</summary>
    internal override long CountRecords(long from, long to, bool indexWholeFile) =>
        Connector.CountThrough(fs => CountLines(fs, from, to));

    /// <summary>The records whose lines start in [<paramref name="from"/>, <paramref name="to"/>) of <paramref name="fs"/>.</summary>
    private static long CountLines(Stream fs, long from, long to)
    {
        fs.Seek(from, SeekOrigin.Begin);
        Span<byte> buffer = stackalloc byte[4096];
        long n = 0, left = to - from;
        bool open = false;   // bytes seen since the last delimiter: a final, undelimited record
        for (int got; left > 0 && (got = fs.Read(buffer[..(int)Math.Min(buffer.Length, left)])) > 0; left -= got)
        {
            ReadOnlySpan<byte> chunk = buffer[..got];
            n += chunk.Count((byte)'\n');
            open = chunk[^1] != (byte)'\n';
        }
        return open ? n + 1 : n;
    }

    /// <summary>Read one physical line's DATA, up to and consuming its line delimiter, and report the delimiter's
    /// byte width (0 at a final line with no delimiter) so the byte anchor of a line-sequential REWRITE
    /// (§2023:14.9.35.4 GR17) can be tracked. Returns null only at end-of-file with no characters read.
    /// <para>The delimiter read is DOC-A.1-114's (Annex A.1 item 114): an LF, or a CR LF pair, on every host,
    /// so a file written on either platform reads back on the other, and nothing else. A lone CR (one not
    /// followed by LF) is record DATA, as GnuCOBOL reads it; CR is
    /// outside the line sequential character set (item 115), so the READ that delivers it answers '09'
    /// (§2023:14.9.30.4 GR16). Ending a record at a lone CR is <see cref="StreamReader.ReadLine"/>'s
    /// rule, not this determination's.</para>
    /// <para>Char-by-char rather than ReadLine because ReadLine hides the delimiter width, which the byte anchor
    /// needs (under Latin1 one char == one byte).</para></summary>
    private string? ReadPhysicalLine(StreamReader reader, out int delimBytes)
    {
        delimBytes = 0;
        int ci = reader.Read();
        if (ci < 0) return null;                                    // EOF, no data
        var sb = _lineBuilder ??= new StringBuilder();
        sb.Clear();
        while (true)
        {
            char c = (char)ci;
            if (c == '\n') { delimBytes = 1; break; }
            if (c == '\r' && reader.Peek() == '\n') { reader.Read(); delimBytes = 2; break; }
            sb.Append(c);
            ci = reader.Read();
            if (ci < 0) break;                                      // final line with no terminator
        }
        return sb.ToString();
    }
}

/// <summary>The two RECORD SEQUENTIAL record forms, a fixed block and a RECORD VARYING frame: both are blocks read through
/// the Latin-1 channel at a logical read offset, and both anchor the last block for §2023:14.9.35.4 GR16's in-place
/// REWRITE.</summary>
internal abstract class BlockRecordCodec(RecordCodec.IConnector connector) : RecordCodec(connector)
{
    // The logical read offset: characters consumed from the reader (Latin1, one byte per character). The StreamReader
    // buffers, so BaseStream.Position is the buffer-fill boundary, never the read position: deriving the block start from
    // it would corrupt the rewrite target.
    private protected long ReadOffset;

    /// <summary>The byte offset of the last-read record's data, -1 when none or when the stream cannot seek: the record
    /// a §2023:14.9.35.4 GR16 REWRITE overwrites in place.</summary>
    internal long LastBlockStart { get; private protected set; } = -1;

    /// <summary>The component count of the extent table the last-read frame carried (determination D-FRA (v)),
    /// -1 when it carried none. The table sits immediately before <see cref="LastBlockStart"/>, so an in-place
    /// REWRITE can replace it with the record's new table, or void it, without changing the frame's size.</summary>
    internal virtual int LastTableCount => -1;

    internal override long ReadPosition => ReadOffset;

    internal override void Reposition(long byteOffset)
    {
        ReadOffset = byteOffset;
        LastBlockStart = -1;
    }

    internal override void Shift(long first, long by)
    {
        ReadOffset += by;
        if (LastBlockStart >= first) LastBlockStart += by;
        else if (by != 0) LastBlockStart = -1;
        if (by != 0) ForgetTheFrames();
    }
}

/// <summary>A fixed-length record sequential file's record form: a block of the record area's width, or of the size the CODE-SET clause gives such
/// a record (<see cref="RecordCodec.IConnector.FixedRecordLength"/>). The format adds
/// nothing to the medium (§2023:9.1.7.2; DOC-A.1-146 (a)), so a record's offset and the records' count are arithmetic.</summary>
internal sealed class FixedRecordCodec(RecordCodec.IConnector connector) : BlockRecordCodec(connector)
{
    internal override string? ReadPhysicalRecord(StreamReader reader, out long frameStart, out RecordExtents? extents)
    {
        extents = null;
        frameStart = ReadOffset;
        int width = Connector.FixedRecordLength;
        char[] buf = FrameChars(width);
        int n = FillChars(reader, buf.AsSpan(0, width));
        if (n == 0) return null;
        LastBlockStart = reader.BaseStream.CanSeek ? ReadOffset : -1;
        ReadOffset += n;
        return Connector.FromMedium(new string(buf, 0, n));
    }

    /// <summary>Seeking past the end yields a zero-character read, which is the ordinary at-end.</summary>
    internal override bool TryStartOf(Stream stream, long ordinal, out long start)
    {
        int width = Connector.FixedRecordLength;
        start = width > 0 ? (ordinal - 1) * width : 0;
        return width > 0;
    }

    /// <summary>Arithmetic over the file's length: no handle at all
    /// (a file's length is metadata).</summary>
    internal override long CountRecords(long from, long to, bool indexWholeFile)
    {
        int width = Connector.FixedRecordLength;
        return width > 0 ? (Math.Min(to, Connector.FileLength) - from) / width : 0;
    }
}

/// <summary>A RECORD VARYING record sequential file's record form: a length-framed record, read by the one frame decoder
/// (<see cref="RecordFraming.ReadStreamFrame"/>), and the index of where its frames start (<see cref="FrameIndex"/>).</summary>
internal sealed class VaryingRecordCodec(RecordCodec.IConnector connector) : BlockRecordCodec(connector)
{
    // Where the frames start: a checkpoint per 4096 frames plus a window of the exact starts of the span being read
    // backward, never one offset per record. The forward walk (ReadPhysicalRecord) feeds the checkpoints for free and a backward
    // READ's target beyond the walked frames extends them, so a forward READ pays nothing for a facility it never uses.
    // The physical frame layout cannot change while a connector is open (§2023:14.9.35.4 GR16 makes a record-sequential
    // REWRITE size-preserving) so one index per OPEN is enough; Open replaces it.
    private FrameIndex? _indexed;

    private FrameIndex Index => _indexed ??= new(form: Connector.Form);

    private int _lastTableCount = -1;

    /// <summary>How many bytes of an unfinished record the last read found at the end of the file; 0 when it found none.</summary>
    internal long Unfinished { get; private set; }

    internal override int LastTableCount => _lastTableCount;

    internal override void Open()
    {
        ForgetTheFrames();   // the index is of this open's physical file
        base.Open();
    }

    internal override void ForgetTheFrames() => _indexed = null;

    internal override void Reposition(long byteOffset)
    {
        base.Reposition(byteOffset);
        _lastTableCount = -1;
    }

    /// <summary>A damaged frame is a <see cref="TornRecordException"/> here exactly where it is one for the record count and the
    /// backward-READ index (CountFrames, FrameIndex), so a forward READ and a backward READ see
    /// the same records. The read offset stays at the frame's start, so a re-anchoring reader reads the frame whole once
    /// another run unit's WRITE has completed it.</summary>
    internal override string? ReadPhysicalRecord(StreamReader reader, out long frameStart, out RecordExtents? extents)
    {
        frameStart = ReadOffset;
        _lastTableCount = -1;
        Unfinished = 0;
        var channel = new ChannelMedium(this, reader, ReadOffset);
        if (!RecordFraming.ReadStreamFrame(ref channel, out FrameHead frame))
        {
            extents = null;
            return null;
        }
        extents = frame.Extents;
        _lastTableCount = frame.Extents?.Count ?? -1;
        long head = frame.HeadBytes;
        LastBlockStart = reader.BaseStream.CanSeek ? ReadOffset + head : -1;
        ReadOffset += head + frame.PayloadLength;
        Index.Observe(frameStart, ReadOffset);   // the backward-READ index grows with the forward walk, free
        return Connector.FromMedium(channel.Payload!);
    }

    /// <summary>A target past the last frame is not a positioning failure: it is §2023:14.9.30.4 GR21e, "no record is
    /// found that satisfies the above rules", and the read body reports it as the ordinary at-end once positioned at the
    /// end of data. (Reachable: a PREVIOUS on a freshly opened empty varying file targets ordinal 1 by rule b and there is
    /// no ordinal 1.)</summary>
    internal override bool TryStartOf(Stream stream, long ordinal, out long start)
    {
        if (!Index.TryStartOf(stream, ordinal, out start)) start = ordinal < 1 ? stream.Length : Index.End;
        return true;
    }

    /// <summary>The frame walk, not a read of the store: CountFrames seeks over every payload instead of materializing it
    /// and stores no offset at all, so counting an existing file costs one pass and O(1) memory. The
    /// whole-file count made through the index leaves every checkpoint the first backward READ needs.</summary>
    internal override long CountRecords(long from, long to, bool indexWholeFile) =>
        Connector.CountThrough(fs => indexWholeFile ? Index.Extend(fs) : RecordFraming.CountFrames(fs, from, to, Connector.Form));

    /// <summary>The Latin-1 read channel as a frame medium for the one frame decoder
    /// (<see cref="RecordFraming.ReadStreamFrame"/>): one character per medium byte, so a head's characters are
    /// converted to its bytes once, here, and the decoder never sees a character.</summary>
    private struct ChannelMedium(VaryingRecordCodec codec, StreamReader reader, long readOffset) : IFramedFile
    {
        /// <summary>Up to this many bytes a count read from the medium is admitted without asking the file's length:
        /// a corrupt one then costs at most this allocation before the short read ends the data, and the common READ
        /// pays no length query.</summary>
        private const int UncheckedBytes = 64 * 1024;

        /// <summary>The bytes this frame has consumed past the read offset.</summary>
        private long _taken;

        /// <summary>The payload <see cref="TakePayload"/> took, in the medium's characters.</summary>
        public string? Payload { get; private set; }

        public bool Fill(Span<byte> into)
        {
            Span<char> chars = into.Length <= 16 ? stackalloc char[16] : codec.FrameChars(into.Length);
            chars = chars[..into.Length];
            if (FillChars(reader, chars) < chars.Length) return false;
            Encoding.Latin1.GetBytes(chars, into);
            _taken += into.Length;
            return true;
        }

        public readonly bool AtEnd => reader.Peek() < 0;

        public readonly long At => readOffset + _taken;

        public readonly bool EndsUnfinishedAt(long at)
        {
            if (reader.BaseStream is not { CanSeek: true } stream) return false;
            long position = stream.Position, length = stream.Length;
            try
            {
                if (!RecordFraming.EndsInAnUnfinishedRecord(Places, at, length, codec.Connector.Form)) return false;
                codec.Unfinished = length - at;
                return true;
            }
            finally { stream.Position = position; }

            int Places(long from, Span<byte> into)
            {
                stream.Position = from;
                return stream.ReadAtLeast(into, into.Length, throwOnEndOfStream: false);
            }
        }

        public bool TakePayload(int length)
        {
            char[] buf = codec.FrameChars(length);
            if (FillChars(reader, buf.AsSpan(0, length)) < length) return false;
            Payload = new string(buf, 0, length);
            _taken += length;
            return true;
        }

        public readonly bool Holds(long bytes) =>
            bytes <= UncheckedBytes || reader.BaseStream is not { CanSeek: true } stream
            || bytes <= stream.Length - (readOffset + _taken);
    }
}
