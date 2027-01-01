// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>One record as it travels with its extent table (determination D-FRA (v)), between a
/// keyed store and its connector, and through the sort store: the record's characters and, when the
/// variable-length group that sent it had them, where each variable-length component ended. The table is framing
/// information, never part of the record (§2023:12.4.5.11.4 GR1).
/// <para><paramref name="Ordinals"/> is an INDEXED record's release-ordinal vector (the prime key's slot first, then
/// one per alternate key, as the prime tree of <c>IndexedStore</c> holds it): the §2023:14.9.30.4 GR26 order of its duplicates
/// under every key, carried with the record. Null for every other frame.</para>
/// <para><paramref name="Carried"/> is a SORT/MERGE record's TICKET for its managed slots (a message tag, an object
/// reference or a pointer in a strongly-typed record has no byte form, the managed slots of D-SLOT, DOC-A.1-210): the
/// index into <c>SortWork</c>'s carried list, which holds the slot values for the statement's life while the frame,
/// which may spill to a run file, holds only the integer. <see cref="NotCarried"/> for every other frame.</para></summary>
internal readonly record struct StoredFrame(string Image, RecordExtents? Extents, long[]? Ordinals = null,
    int Carried = StoredFrame.NotCarried)
{
    /// <summary><see cref="Carried"/> of a record that holds no managed slot.</summary>
    public const int NotCarried = -1;
}

/// <summary>A decoded frame head: the payload's length in bytes, the extent table the frame carried (null when it
/// carried none) and an indexed store frame's release ordinals (null for every other frame), see
/// <see cref="RecordFraming"/>'s class summary for the layout.</summary>
internal readonly record struct FrameHead(int PayloadLength, RecordExtents? Extents, long[]? Ordinals)
{
    /// <summary>The bytes the head occupies ahead of the payload: the one head-size formula
    /// (<see cref="RecordFraming.FrameHeadBytes"/>).</summary>
    public long HeadBytes => RecordFraming.FrameHeadBytes(Extents, Ordinals?.Length ?? 0);
}

/// <summary>Where <see cref="RecordFraming.ReadFrame"/> takes a frame's bytes from, the one frame decoder reads every
/// medium through this, so the media differ only in how they hold bytes and never in what a frame is:
/// a keyed store engine's leaf value, a stream-level file walked by its prefixes, and the sequential
/// connector's Latin-1 read channel.</summary>
internal interface IFrameMedium
{
    /// <summary>Fill <paramref name="into"/> from the current position and advance past it; false when the data ends
    /// first.</summary>
    bool Fill(Span<byte> into);

    /// <summary>Take the <paramref name="length"/>-byte payload that follows the head and advance past it (a medium
    /// that needs no payload seeks over it); false when the data ends first. The decoder calls it only after
    /// <see cref="Holds"/>(<paramref name="length"/>) answered true, so a medium that can answer Holds does not ask
    /// it again here: on a stream every ask is a file-length query.</summary>
    bool TakePayload(int length);

    /// <summary>Does the data end at the current position? Asked at a frame boundary: data that ends anywhere else ends inside a
    /// frame.</summary>
    bool AtEnd { get; }

    /// <summary>Can <paramref name="bytes"/> more bytes still follow the current position? Asked before storage sized
    /// by a count read from the medium is allocated, so a corrupt length word or table count ends the data instead of
    /// allocating what no file holds. A medium that cannot say answers true and relies on the short read.
    /// </summary>
    bool Holds(long bytes);
}

/// <summary>A sequential file of length-framed records does not hold the whole of a record it says it holds: the bytes after the last
/// whole record are not the end of the file, so no reader answers the at end condition for them (§2023:9.1.13.4 GR1: '10' only when
/// <i>"no next or prior logical record exists in the physical file"</i>). An <see cref="IOException"/>, so every statement that reads the
/// medium answers it as the permanent error it is (§2023:9.1.13.6 GR1, '30').</summary>
internal sealed class TornRecordException()
    : IOException("a record of the file is damaged or incomplete: the file ends before the record does");

/// <summary>
/// The one record frame shared by every organization: a 4-byte little-endian length word
/// followed by that many Latin-1 payload bytes. Explicit length framing carries a record soundly (a fixed-format
/// heuristic that treats an all-0x00 or all-0xFF block as no record would lose a legitimate all-zero binary record) and the physical format is
/// implementor-defined by the spec, so only self-consistency matters: producer and consumer both run on this framing.
/// <para>The licence is §2023:9.1.7.2, NOT §2023:9.1.13.6. §2023:9.1.13.6's "externally-defined boundaries" answers a
/// different question: it is the I-O status 34 rule for writing past a physical FILE's boundary, not a statement
/// about record framing. The clause that grants this is
/// §2023:9.1.7.2: "In record sequential files the length of each record is determined by any information the
/// implementor may add to the record on the physical storage medium (such as record length headers)", this
/// prefix is that header. §2023:12.4.5.11.4 GR5 makes the same grant for the variable-length case where no RECORD
/// DELIMITER clause governs, which for Wise Owl COBOL is every case (the clause is declined whole, COBOL1778,
/// docs/conformance DOC-A.3-26), and the determination is filed as Annex A.1 item 151 in
/// docs/conformance §7. §2023:12.4.5.11.4 GR1 is what this framing must not violate, "Any method used shall not
/// be reflected in the record area or the record size used within the function, method, or program", so the
/// prefix is stripped before the record area is filled and never enters a record size a program can read.</para>
/// The frame travels on two media, with one head encoder and one head decoder for both:
/// <list type="bullet">
/// <item><b>A keyed store engine's leaf value</b> (<see cref="EncodeFrame"/>/<see cref="DecodeFrame"/>), one record's
/// frame is the value a RELATIVE record-number tree or an INDEXED prime tree holds under the record's key,
/// with an indexed record's release ordinals in its head. The
/// store's own fixed file attributes, roots and coherence stamp live in its meta pages (<c>Store.MetaPage</c>), never in a
/// header of frames.</item>
/// <item><b>A stream-level file</b> (<see cref="ReadStreamFrame"/>/<see cref="CountFrames"/>/<see cref="StreamFramingParses"/>),
/// the incremental prefix-per-record shape the sequential connector streams through its Latin-1 reader/writer
/// (chars 0-255 map 1:1 to bytes under Latin-1, so the head it writes and reads is the value's head bytes, converted once
/// at the channel). It has no header, deliberately: a header would stop a record sequential file being plain bytes and
/// a line sequential file being plain text, which is the interchange property those shapes exist for.</item>
/// </list>
/// <para>One encoder and one decoder of a frame head, for both media: <see cref="EncodeFrameHead"/>
/// writes it and <see cref="ReadFrame"/> reads it, through an <see cref="IFrameMedium"/>. The decoder alone says where the
/// data ends and that a frame is torn, so the record count, the backward-READ index, the forward READ and the OPEN's framing check
/// cannot disagree about which records a file holds (<c>FrameDecoderDriftTests</c>).</para>
/// <para>A frame may carry its RECORD's extent table (determination D-FRA (v)), on both media and
/// in the same way. A variable-length group record is sent as its contiguous image (§2023:8.5.1.11.2), and with two or
/// more variable-length components the characters alone cannot say where each ended, so the frame carries that
/// beside the payload: the same §2023:9.1.7.2 licence as the length itself. Bit 31 of the length word says a table
/// follows it (a payload of 2^31 characters is not representable), and the table precedes the payload:</para>
/// <code>
///   word    4  payload length | 0x80000000
///   count   4  component count n | 0x80000000 when the spaces at the end of each component are padding
///   n × 8      per component: fixed-run offset(4) length in characters(4)
///   ordinals   an indexed store value's release ordinals, 8 each (none on a stream)
///   payload    the record, exactly as before
/// </code>
/// <para>Like the prefix, the table is stripped before the record area is filled and never counts in a record size
/// (§2023:12.4.5.11.4 GR1): it reaches the program only in <c>RecordArea.Current</c>, which the
/// generated decomposition of a CORRESPONDING variable-length group reads (<c>CobolContiguousLayout.Decompose</c>).
/// A line sequential line and a fixed-length block have no frame and therefore carry no table.</para>
/// <para>An INDEXED value carries its RECORD's RELEASE ordinals: key count × 8 bytes, the prime
/// key's slot first, after the length word and the extent table and before the payload. §2023:14.9.30.4 GR26 orders an
/// alternate key's duplicates by release, and §2023:14.9.35.4 GR24b moves a rewritten record last under each key it
/// changed, independently per key, so the order is one number per record per key, which no single physical order of
/// the records can carry.</para>
/// </summary>
internal static class RecordFraming
{
    /// <summary>Bit 31 of a frame's length word: an extent table follows the word (see the class summary).</summary>
    private const uint ExtentFlag = 0x80000000;

    /// <summary>Bit 31 of an extent table's count word: the record is in the fixed form of a file of fixed-length records, from which a SORT or MERGE moved it
    /// (<see cref="RecordExtents.Padded"/>).</summary>
    private const uint PaddedFlag = 0x80000000;

    /// <summary>The bytes one release ordinal occupies in an indexed frame.</summary>
    private const int OrdinalBytes = 8;

    /// <summary>The bytes a frame's head occupies ahead of its payload: its length word, its extent table and its
    /// release ordinals. The one head-size formula: the encoder sizes the head with it, and the sequential connector
    /// sizes a record's frame on its channel with it.</summary>
    public static long FrameHeadBytes(RecordExtents? extents, int ordinalSlots) =>
        4L + ExtentTableBytes(extents) + (long)OrdinalBytes * ordinalSlots;

    // ── A keyed store engine's leaf value ─────────────────────────────────────────────────────────────────────

    /// <summary>One RECORD's frame as bytes, its head (<see cref="EncodeFrameHead"/>) and its payload in the file's
    /// channel character set, the value a keyed store engine's leaf entry holds.
    /// The payload is converted by the
    /// file's §2023:13.18.13 CODE-SET (<paramref name="codeSet"/>, null for the native character set); the head is the §2023:9.1.7.2
    /// information this processor adds and is never converted.
    /// <para>The file coded character set's strict encoding: the keyed WRITE/REWRITE refused any record
    /// holding a character with no byte image ('91'), so an exception here is a missed refusal (loud, raised before the
    /// file is touched) never a silent '?'.</para></summary>
    /// <exception cref="InvalidOperationException">The frame carries a number of release ordinals other than
    /// <paramref name="ordinalSlots"/>.</exception>
    public static byte[] EncodeFrame(StoredFrame frame, int ordinalSlots, CodeSetConversion? codeSet)
    {
        if ((frame.Ordinals?.Length ?? 0) != ordinalSlots)
            throw new InvalidOperationException($"a frame carries {frame.Ordinals?.Length ?? 0} release ordinals where "
                + $"its store's key count makes it {ordinalSlots}");
        byte[] payload = FileCharacterSet.Medium.GetBytes(FileCharacterSet.ToChannel(frame.Image, codeSet));
        int headBytes = (int)FrameHeadBytes(frame.Extents, ordinalSlots);
        var value = new byte[headBytes + payload.Length];
        EncodeFrameHead(value, payload.Length, frame.Extents, frame.Ordinals);
        payload.CopyTo(value, headBytes);
        return value;
    }

    /// <summary>The record a keyed store engine's leaf value holds (<see cref="EncodeFrame"/>'s inverse), decoded by the
    /// one frame decoder (<see cref="ReadFrame"/>) and returned in the NATIVE character set (§2023:13.18.13.4 GR6a); null
    /// when the value is not exactly one record's frame: a value this writer cannot have produced, which its reader
    /// answers as the torn page it is ('30', §2023:9.1.13.6 GR1).</summary>
    public static StoredFrame? DecodeFrame(byte[] value, int ordinalSlots, CodeSetConversion? codeSet)
    {
        var medium = new ValueMedium(value);
        return ReadFrame(ref medium, ordinalSlots, out FrameHead head) && medium.At == value.Length
            ? new StoredFrame(FileCharacterSet.FromChannel(medium.Payload!, codeSet), head.Extents, head.Ordinals)
            : null;
    }

    /// <summary>A leaf value in memory as a frame medium, read from <see cref="At"/>. The payload is taken as its Latin-1
    /// characters (one per byte), the channel shape the record is converted from.</summary>
    private struct ValueMedium(byte[] value) : IFrameMedium
    {
        /// <summary>The next byte to read.</summary>
        public int At;

        /// <summary>The payload the last <see cref="TakePayload"/> took.</summary>
        public string? Payload;

        public bool Fill(Span<byte> into)
        {
            if (!Holds(into.Length)) return false;
            value.AsSpan(At, into.Length).CopyTo(into);
            At += into.Length;
            return true;
        }

        public bool TakePayload(int length)
        {
            Payload = Encoding.Latin1.GetString(value, At, length);   // ReadFrame asked Holds(length) first
            At += length;
            return true;
        }

        public readonly bool Holds(long bytes) => bytes <= value.Length - At;

        public readonly bool AtEnd => At >= value.Length;
    }

    // ── A stream-level file ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>The number of frames that START in [<paramref name="from"/>, <paramref name="to"/>) of a STREAM-LEVEL
    /// framed physical file: a RECORD VARYING record-sequential file, which carries no header. A walk that stores
    /// nothing: only the frame heads are read, each payload is SEEKED over, never materialized, and no offset is kept
    /// (the count does not build a list of every
    /// frame's start only to take its length). Where the frames end is the one decoder's answer
    /// (<see cref="ReadStreamFrame"/>), so the count is exactly the records a forward READ delivers. Where a frame
    /// starts, for the backward READ, is <see cref="FrameIndex"/>'s answer, from the same walk.
    /// <para>It walks the stream it is given, not a path. Re-opening by path would be a second answer to the presence
    /// question (<see cref="HostFile.Probe"/> is the one place the runtime asks the operating environment about a physical
    /// file, once per OPEN by <c>FileConnector.Open</c>, never by an organization body), and could take a second handle on a file the connector holds under a deny-share mode. The walk
    /// moves the stream position and leaves it where it stops. <see cref="VaryingRecordCodec.CountRecords"/> hands it an
    /// auxiliary stream, because it runs where the connector's own handle is a writer.</para>
    /// <para><paramref name="from"/> and <paramref name="to"/> bound the walk to the frames that START in
    /// [<paramref name="from"/>, <paramref name="to"/>): <paramref name="from"/> shall be a frame boundary (the count of only the frames another run unit
    /// appended since the last count starts at such a boundary). A torn frame has no count: <see cref="TornRecordException"/>.</para></summary>
    public static long CountFrames(Stream fs, long from = 0, long to = long.MaxValue)
    {
        fs.Seek(from, SeekOrigin.Begin);
        var medium = new StreamMedium(fs);
        long frames = 0;
        for (long at = from; at < to && ReadStreamFrame(ref medium, out _); at = fs.Position)
            frames++;
        return frames;
    }

    /// <summary>Does the STREAM-LEVEL record-length framing at <paramref name="path"/> PARSE: the whole of
    /// §2023:14.9.27.4 GR10 for a RECORD VARYING record-sequential file, and the only §2023:9.1.6 attribute such a file's
    /// format encodes.
    /// <para>§2023:9.1.7.2 makes the prefix the file's own statement of its record type: "In record sequential files
    /// the length of each record is determined by any information the implementor may add to the record on the
    /// physical storage medium (such as record length headers)". A first frame that the one decoder cannot read
    /// (<see cref="ReadStreamFrame"/>: a head naming more bytes than the file holds, a table this writer cannot have
    /// produced) is not a framed file at all, so a connector declaring the variable record type contradicts the medium
    /// and the OPEN is unsuccessful with '39' (§2023:9.1.13.6 GR7). The bound is the file, not the RECORD clause: a
    /// prefix that parses but falls outside the connector's VaryMin/VaryMax is exactly §2023:9.1.13.2 GR3's '04' ("A READ
    /// statement is successfully executed but the physical record from the file is shorter than or longer than the
    /// minimum or maximum length of records allowed for the fixed file attributes for that file") a successful
    /// completion that a '39' at the OPEN would make unreachable.</para>
    /// <para>Only the first frame is tested of a file that is read: a torn frame further on is the permanent error of the READ
    /// that meets it ('30', <see cref="TornRecordException"/>), and a full walk would cost every OPEN a pass over the file. It is
    /// also what the surveyed implementation does. A file shorter than one length word states nothing and is not a conflict.
    /// What an OPEN EXTEND asks besides is <see cref="EndsInsideAFrame"/>. An I/O failure likewise answers "no conflict": the authority
    /// statuses are the connector's own stream's to raise.</para></summary>
    public static bool StreamFramingParses(string path) => Answered(path, whenRefused: true, static fs =>
    {
        var first = new StreamMedium(fs);
        return !first.Holds(4) || ReadStreamFrame(ref first, out _);   // fewer than a length word: nothing is claimed
    });

    /// <summary>Does the framed file at <paramref name="path"/> end inside a RECORD? An OPEN EXTEND asks: the records it adds are the
    /// successors of the last record (§2023:14.9.51.4 GR18), and appended after a fraction they would be read as part of it, unreachable.
    /// <para>The cost is the tail's where the tail says it (<see cref="TailEndsAtAFrame"/>), whatever the size of the file; the format
    /// holds no frame's end, so where the tail can be read in more than one way the whole file is walked, through one buffer. A head damaged
    /// further forward is not this question's: the READ that meets it is the permanent error (<see cref="TornRecordException"/>).</para></summary>
    /// <param name="path">The physical file.</param>
    /// <param name="largestRecord">The largest record the connector describes.</param>
    public static bool EndsInsideAFrame(string path, int largestRecord) => !Answered(path, whenRefused: true, fs =>
    {
        long largestFrame = largestRecord + (long)HeadAllowance;
        long window = Math.Max(FramingWalkBuffer, 4 * largestFrame);
        if (fs.Length > window && window <= LargestTailWindow)
        {
            var tail = new byte[window];
            fs.Seek(-window, SeekOrigin.End);
            if (FillExactly(fs, tail) && TailEndsAtAFrame(tail, (int)largestFrame)) return true;
            fs.Seek(0, SeekOrigin.Begin);
        }
        using var walked = new BufferedStream(fs, FramingWalkBuffer);
        var medium = new StreamMedium(walked);
        while (ReadStreamFrame(ref medium, out _)) { }
        return true;
    });

    /// <summary>Whether the last bytes of a framed file, <paramref name="tail"/>, show that it ends at a frame's end. A frame of at most
    /// <paramref name="largestFrame"/> bytes starts somewhere in the first that many of them, and which offset it is, the bytes do not say; so
    /// the frames are followed from every offset. The answer is yes when some offset leads exactly to the end and none leads into a frame of
    /// a possible size that the file ends inside: in a file cut short the true offset is such a one, because the tail is longer than
    /// two frames. Text and most numbers read as a length word are larger than any frame, so an offset inside a record
    /// leads nowhere. Anything else is no answer (false).</summary>
    private static bool TailEndsAtAFrame(byte[] tail, int largestFrame)
    {
        const byte nowhere = 0, whole = 1, cut = 2;
        var leadsTo = new byte[tail.Length + 1];
        leadsTo[tail.Length] = whole;
        for (int at = tail.Length - 1; at >= 0; at--)
        {
            var medium = new TailMedium(tail, at);
            leadsTo[at] = ReadFrame(ref medium, ordinalSlots: 0, out _) ? leadsTo[medium.At] : medium.Asked <= largestFrame ? cut : nowhere;
        }
        var starts = leadsTo.AsSpan(0, largestFrame + 1);
        return starts.Contains(whole) && !starts.Contains(cut);
    }

    /// <summary>The tail of a framed file as a frame medium: a payload is passed over, and <see cref="Asked"/> is the size last asked for, which of a
    /// frame that is none is what the data did not hold.</summary>
    private struct TailMedium(byte[] tail, int at) : IFrameMedium
    {
        public int At = at;

        public long Asked;

        public bool Fill(Span<byte> into)
        {
            if (!Holds(into.Length)) return false;
            tail.AsSpan(At, into.Length).CopyTo(into);
            At += into.Length;
            return true;
        }

        public bool TakePayload(int length)
        {
            At += length;
            return true;
        }

        public bool Holds(long bytes)
        {
            Asked = bytes;
            return bytes <= tail.Length - At;
        }

        public readonly bool AtEnd => At >= tail.Length;
    }

    /// <summary>What <paramref name="question"/> answers about the framed file at <paramref name="path"/>: false when it meets a torn frame,
    /// <paramref name="whenRefused"/> when the host refuses the file.</summary>
    private static bool Answered(string path, bool whenRefused, Func<Stream, bool> question)
    {
        try
        {
            using var fs = HostFile.OpenAuxiliary(path, FileMode.Open, FileAccess.Read);
            return question(fs);
        }
        catch (TornRecordException) { return false; }
        catch (IOException) { return whenRefused; }
        catch (UnauthorizedAccessException) { return whenRefused; }
        catch (ArgumentException) { return whenRefused; }
        catch (NotSupportedException) { return whenRefused; }
    }

    /// <summary>The largest frame head the tail's reading allows for: a length word and the extent table of 127 components.</summary>
    private const int HeadAllowance = 1024;

    /// <summary>The largest tail read at once; a description of larger records has the whole file walked.</summary>
    private const int LargestTailWindow = 16 * 1024 * 1024;

    /// <summary>The bytes the walk of a whole file reads at a time.</summary>
    private const int FramingWalkBuffer = 64 * 1024;

    /// <summary>A stream-level framed file walked from its current position as a frame medium: the heads are read
    /// and each payload is SEEKED over, never materialized.
    /// <para>The walk reads the FILE as it stood when the medium was made: the stream's length is asked once, here,
    /// and every <see cref="Holds"/> and <see cref="Fill"/> is bounded by that snapshot. A stream's length is an
    /// uncached operating-environment query whenever the handle admits other writers, and every bookkeeping handle
    /// does (<c>HostFile.OpenAuxiliary</c> shares <see cref="FileShare.ReadWrite"/>), so asking it per frame would make it
    /// the dominant cost of an O(file) walk. Bytes another run unit appends during the
    /// walk lie past the snapshot and end the data there, as an append that has not completed does; the frame
    /// index and the record count this walk produces are point-in-time answers already.</para></summary>
    internal readonly struct StreamMedium(Stream fs) : IFrameMedium
    {
        /// <summary>The stream's length when the walk began: the end of the data this medium reads.</summary>
        private readonly long _end = fs.Length;

        public bool Fill(Span<byte> into) => Holds(into.Length) && FillExactly(fs, into);

        public bool TakePayload(int length)
        {
            fs.Seek(length, SeekOrigin.Current);   // ReadFrame asked Holds(length) first
            return true;
        }

        public bool Holds(long bytes) => bytes <= _end - fs.Position;

        public bool AtEnd => fs.Position >= _end;
    }

    private static bool FillExactly(Stream s, Span<byte> buf) =>
        s.ReadAtLeast(buf, buf.Length, throwOnEndOfStream: false) == buf.Length;

    // ── The frame head: one encoder, one decoder, for both media ────────────────────────────

    /// <summary>Where the frame that begins at <paramref name="at"/> of <paramref name="data"/> ends as its head has it, which can be behind the end of the data; null when there is no whole
    /// head.</summary>
    internal static long? EndOfFrame(Sharing.RecordForm.ReadAt data, long at)
    {
        var medium = new PlacedMedium(data) { At = at };
        return ReadFrame(ref medium, 0, out _) ? medium.At : null;
    }

    /// <summary>Data that is read by place, for whoever asks only where a frame ends.</summary>
    private struct PlacedMedium(Sharing.RecordForm.ReadAt data) : IFrameMedium
    {
        internal long At;

        public bool Fill(Span<byte> into)
        {
            if (data(At, into) < into.Length) return false;
            At += into.Length;
            return true;
        }

        public bool TakePayload(int length)
        {
            At += length;
            return true;
        }

        public readonly bool Holds(long bytes) => true;

        public readonly bool AtEnd => false;
    }

    /// <summary>The one frame decoder. Reads the frame at <paramref name="medium"/>'s position (its length word,
    /// its extent table when bit 31 says one follows, <paramref name="ordinalSlots"/> release ordinals, and its
    /// payload) and answers true for a record's frame. It alone decides what a damaged file means, so no reader can
    /// answer it differently: a frame the data ends inside, or whose head this writer cannot have
    /// produced (a table component of negative length), is no frame, false. A
    /// count or a length is checked against what the medium still holds (<see cref="IFrameMedium.Holds"/>) before
    /// anything is sized by it. The framed data is judged here, for every reader of every medium: the record count, the
    /// backward-READ index, the forward READ and the OPEN's framing check all meet the same torn frame.
    /// The framing is the §2023:9.1.7.2 information "the implementor may add to the record on the physical storage medium";
    /// none of it reaches the record area (§2023:12.4.5.11.4 GR1).</summary>
    public static bool ReadFrame<TMedium>(ref TMedium medium, int ordinalSlots, out FrameHead head)
        where TMedium : struct, IFrameMedium
    {
        head = default;
        Span<byte> word = stackalloc byte[OrdinalBytes];
        if (!medium.Fill(word[..4])) return false;
        uint lengthWord = BinaryPrimitives.ReadUInt32LittleEndian(word);
        RecordExtents? extents = null;
        if ((lengthWord & ExtentFlag) != 0 && (extents = ReadExtentTable(ref medium)) is null) return false;
        long[]? ordinals = null;
        if (ordinalSlots > 0)
        {
            ordinals = new long[ordinalSlots];
            for (int k = 0; k < ordinalSlots; k++)
            {
                if (!medium.Fill(word)) return false;
                ordinals[k] = BinaryPrimitives.ReadInt64LittleEndian(word);
            }
        }
        int payloadLength = (int)(lengthWord & ~ExtentFlag);
        if (!medium.Holds(payloadLength) || !medium.TakePayload(payloadLength)) return false;
        head = new FrameHead(payloadLength, extents, ordinals);
        return true;
    }

    /// <summary><see cref="ReadFrame"/> over a STREAM-LEVEL file, whose frames carry no release ordinals: true for a
    /// record's frame, false at the end of the data, and <see cref="TornRecordException"/> for bytes that are neither. The one answer for the forward READ (<see cref="VaryingRecordCodec.ReadPhysicalRecord"/>), the record count and
    /// the backward-READ index (<see cref="FrameIndex"/>) and the OPEN's framing check (<see cref="StreamFramingParses"/>).</summary>
    public static bool ReadStreamFrame<TMedium>(ref TMedium medium, out FrameHead head)
        where TMedium : struct, IFrameMedium
    {
        if (medium.AtEnd)
        {
            head = default;
            return false;
        }
        return ReadFrame(ref medium, ordinalSlots: 0, out head) ? true : throw new TornRecordException();
    }

    /// <summary>The extent table that follows a length word: its count, then (fixed-run offset, length) per
    /// component. Null when the data ends inside it or a length is negative (a table this writer cannot have
    /// produced): <see cref="ReadFrame"/> then answers the end of the data.</summary>
    private static RecordExtents? ReadExtentTable<TMedium>(ref TMedium medium) where TMedium : struct, IFrameMedium
    {
        Span<byte> component = stackalloc byte[8];
        if (!medium.Fill(component[..4])) return null;
        uint word = BinaryPrimitives.ReadUInt32LittleEndian(component);
        uint count = word & ~PaddedFlag;
        if (!medium.Holds(8L * count)) return null;
        var fixedAt = new int[count];
        var lengths = new int[count];
        for (int k = 0; k < count; k++)
        {
            if (!medium.Fill(component)) return null;
            fixedAt[k] = BinaryPrimitives.ReadInt32LittleEndian(component);
            lengths[k] = BinaryPrimitives.ReadInt32LittleEndian(component[4..]);
            if (lengths[k] < 0) return null;
        }
        return new RecordExtents(fixedAt, lengths) { Padded = (word & PaddedFlag) != 0 };
    }

    /// <summary>The one frame-head encoder, for both media: into the first <see cref="FrameHeadBytes"/> bytes of
    /// <paramref name="into"/>, the length word (<paramref name="payloadLength"/>, with bit 31 when
    /// <paramref name="extents"/> is given), the extent table and the release ordinals. The payload follows it.
    /// The sequential connector writes these bytes through its Latin-1 channel, one character per byte.</summary>
    public static void EncodeFrameHead(Span<byte> into, int payloadLength, RecordExtents? extents, ReadOnlySpan<long> ordinals)
    {
        BinaryPrimitives.WriteUInt32LittleEndian(into, (uint)payloadLength | (extents is null ? 0u : ExtentFlag));
        int at = 4;
        if (extents is not null) at += EncodeExtentTable(into[at..], extents);
        foreach (long o in ordinals)
        {
            BinaryPrimitives.WriteInt64LittleEndian(into[at..], o);
            at += OrdinalBytes;
        }
    }

    /// <summary>A void table of <paramref name="count"/> components: every fixed-run offset is -1, which no record
    /// layout has, so it corresponds to no receiving record (<see cref="RecordExtents.Describes"/>) and the record it
    /// frames reads back by the take step. What an in-place REWRITE leaves in a frame whose table cannot hold the
    /// replacing record's: the frame's size is fixed (§2023:14.9.35.4 GR16), and keeping the replaced record's table
    /// would describe characters the frame does not hold.</summary>
    public static RecordExtents VoidExtents(int count)
    {
        var fixedAt = new int[count];
        Array.Fill(fixedAt, -1);
        return new RecordExtents(fixedAt, new int[count]);
    }

    /// <summary>The bytes an extent table occupies on the medium (0 when there is none).</summary>
    public static int ExtentTableBytes(RecordExtents? extents) => extents is null ? 0 : 4 + (8 * extents.Count);

    /// <summary>The one encoder of an extent table, its count, then (fixed-run offset, length) per component, into
    /// the first <see cref="ExtentTableBytes"/> bytes of <paramref name="into"/>; returns that count of bytes. The
    /// sequential connector's in-place REWRITE replaces a frame's table with these bytes.</summary>
    public static int EncodeExtentTable(Span<byte> into, RecordExtents extents)
    {
        BinaryPrimitives.WriteUInt32LittleEndian(into, (uint)extents.Count | (extents.Padded ? PaddedFlag : 0u));
        for (int k = 0; k < extents.Count; k++)
        {
            BinaryPrimitives.WriteInt32LittleEndian(into[(4 + (8 * k))..], extents.FixedAt[k]);
            BinaryPrimitives.WriteInt32LittleEndian(into[(8 + (8 * k))..], extents.Lengths[k]);
        }
        return ExtentTableBytes(extents);
    }
}
