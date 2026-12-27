// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values.Text;

/// <summary>
/// The <c>USAGE BIT</c> record-image codec (ISO §2023:13.18.60.4 GR5 "bits shall be used"; §2023:8.5.1.6.3 alignment).
///
/// <para><b>Two representations, one value.</b> A boolean item's value carrier is a <c>'0'</c>/<c>'1'</c> string
/// (one character per boolean position) for both usages, because every MOVE / compare / ref-mod / fill path is
/// character-shaped and §2023:13.18.40.4 GR14 lets a boolean character be represented as an alphanumeric character. What
/// differs is what the item occupies in a record image:</para>
/// <list type="bullet">
///   <item><b>USAGE DISPLAY</b> (implied when no USAGE clause is written, §2023:13.18.60.3 SR13(b)), the carrier is the
///         image, one character per position, per §2023:13.18.60.4 GR7's "alphanumeric coded character set". These
///         helpers are never called for it.</item>
///   <item><b>USAGE BIT</b>: the image is the packed bits, <c>ceil(n / 8)</c> characters. That is what these
///         helpers do.</item>
/// </list>
///
/// <para><b>The bit order is high-order-first, and it is not arbitrary.</b> §2023:8.5.1.6.3 speaks throughout of
/// "the first bit position of the first available byte" and lays successive items at "the next bit position", so
/// boolean position 1 is the most significant bit of the first byte and the run fills toward the low-order end.
/// A trailing partial byte is zero-filled, those are §2023:8.5.1.6.3's implicit filler bits, which §2023:15.50.4 RV5
/// requires be counted in the length (and they are: the width is the ceiling).</para>
///
/// <para><b>A run may span several items.</b> Two bit items of the same level share a byte (§2023:8.5.1.6.3's
/// next-bit-position rule), so the emitter concatenates their carriers and packs once, which is why these take a
/// whole run's bits rather than one item's.</para>
/// </summary>
[GeneratedCodeCallable]
public static class CobolBits
{
    internal const int BitsPerByte = 8;

    /// <summary>Pack every boolean position the carrier holds: the count is <paramref name="bits"/>.Length.
    /// The shape a reference-modified usage-bit operand needs: ISO/IEC 1989:2023 §2023:8.4.3.3.4 GR5c gives the slice
    /// its own position count, which may be a runtime expression, so the caller never has to re-derive it (and
    /// a second evaluation of the slice expression is exactly what this overload avoids).</summary>
    /// <param name="bits">The boolean positions, one '0' or '1' for each.</param>
    [GeneratedCodeCallable]
    public static string Pack(string bits) => Pack(bits, bits.Length);

    /// <summary>Pack a run's <c>'0'</c>/<c>'1'</c> carrier into its record image: <c>ceil(count / 8)</c>
    /// characters, high-order bit first, trailing filler bits zero. Any character other than <c>'1'</c> reads as
    /// zero, which makes a space-padded or uninitialized carrier decode as the all-zero boolean value §2023:13.18.63
    /// gives it rather than throwing. A carrier with no position is a bit item of an occurrence out of range, which has no
    /// character (<see cref="ReadWindow(string?, int, int)"/>).</summary>
    /// <param name="bits">The boolean positions, one '0' or '1' for each.</param>
    /// <param name="count">The number of boolean positions.</param>
    [GeneratedCodeCallable]
    public static string Pack(string bits, int count)
    {
        if (bits.Length == 0) return "";
        // One bit-order law, and no extra allocation to get it: the fresh image is all-zero, so blitting only
        // the '1' positions reproduces Pack's contract exactly ("any character other than '1' reads as zero",
        // trailing filler zero) while sharing the high-order-first arithmetic with WriteWindow. Going through
        // WriteWindow itself would have cost a throwaway zero STRING plus its ToCharArray on a path every
        // whole-group image of a bit run takes.
        var image = new char[(count + BitsPerByte - 1) / BitsPerByte];
        Blit(image, 0, bits, System.Math.Min(count, bits.Length));
        return new string(image);
    }

    /// <summary>Unpack <paramref name="count"/> boolean positions from a record image back into the
    /// <c>'0'</c>/<c>'1'</c> carrier: the exact inverse of <see cref="Pack(string, int)"/>. A short image (the pad a short
    /// record legitimately deposits) yields <c>'0'</c> for the missing positions.</summary>
    /// <param name="image">The storage, one character for each byte.</param>
    /// <param name="count">The number of boolean positions.</param>
    [GeneratedCodeCallable]
    public static string Unpack(string image, int count) => ReadWindow(image, 0, count);

    /// <summary>
    /// Read <paramref name="count"/> boolean positions starting at absolute bit position
    /// <paramref name="startBit"/> of a byte image: the §2023:13.18.44.4 GR1 storage association read for a bit
    /// item that shares its storage area with other data descriptions ("Storage association for the subject of
    /// the entry starts at the first BIT of the data item referenced by data-name-2 and continues over an area
    /// sufficient to contain the number of BITS required"). <see cref="Unpack"/> is the
    /// <paramref name="startBit"/> = 0 case.
    /// <para>A position past the end of the image yields <c>'0'</c>, the same benign decode a short record's
    /// pad gets: §2023:13.18.63's all-zero boolean initial state rather than a throw. No storage
    /// (<see cref="CobolString.Window(string?, int, int)"/>: a position below zero, a null image) is the empty value.</para>
    /// </summary>
    /// <param name="image">The storage, one character for each byte, or null for none.</param>
    /// <param name="startBit">The 0-based bit where the positions start; below zero is no storage.</param>
    /// <param name="count">The number of boolean positions.</param>
    [GeneratedCodeCallable]
    public static string ReadWindow(string? image, int startBit, int count) => image is null ? "" : ReadWindow(image.AsSpan(), startBit, count);

    /// <summary>The read rule of <see cref="ReadWindow(string?, int, int)"/> over the characters <paramref name="image"/>, whatever holds them.</summary>
    internal static string ReadWindow(ReadOnlySpan<char> image, int startBit, int count)
    {
        if (startBit < 0) return "";
        return string.Create(count, new BitSource(image, startBit), static (bits, from) =>
        {
            // one byte of the image at a time: an item of many positions is read whole as often as by parts
            int at = 0;
            for (int p = from.StartBit; at < bits.Length && p / BitsPerByte < from.Image.Length; p = from.StartBit + at)
            {
                int bite = StorageByte.ImageByte(from.Image[p / BitsPerByte]);
                if (p % BitsPerByte == 0 && bits.Length - at >= BitsPerByte)
                {
                    PositionsOfByte.AsSpan(bite * BitsPerByte, BitsPerByte).CopyTo(bits[at..]);
                    at += BitsPerByte;
                }
                else
                    for (int shift = BitsPerByte - 1 - p % BitsPerByte; shift >= 0 && at < bits.Length; shift--)
                        bits[at++] = (char)('0' + ((bite >> shift) & 1));
            }
            bits[at..].Fill('0');
        });
    }

    /// <summary>The boolean positions of each value of a byte, eight for each, the high-order bit first.</summary>
    private static readonly string PositionsOfByte = string.Create((byte.MaxValue + 1) * BitsPerByte, 0, static (positions, _) =>
    {
        for (int i = 0; i < positions.Length; i++) positions[i] = (char)('0' + ((i / BitsPerByte >> (BitsPerByte - 1 - i % BitsPerByte)) & 1));
    });

    /// <summary>What <see cref="ReadWindow(ReadOnlySpan{char}, int, int)"/> reads: the image and the first bit in it.</summary>
    private readonly ref struct BitSource(ReadOnlySpan<char> image, int startBit)
    {
        public readonly ReadOnlySpan<char> Image = image;
        public readonly int StartBit = startBit;
    }

    /// <summary>
    /// Splice <paramref name="bits"/> into <paramref name="image"/> starting at absolute bit position
    /// <paramref name="startBit"/>, returning the new image and leaving every other bit of it untouched, the
    /// receiving twin of <see cref="ReadWindow(string?, int, int)"/>, and the reason a sub-byte bit item can share a byte with its
    /// siblings (§2023:8.5.1.6.3: "an elementary bit data item immediately following an elementary bit data item or
    /// bit group item of the same level" is placed "at the next bit position in storage"). A write that would
    /// run past the image stops at its end (the same truncation a short window gets everywhere else) and one into no
    /// storage (<see cref="ReadWindow(string?, int, int)"/>) is lost.
    /// </summary>
    /// <param name="image">The storage, one character for each byte, or null for none.</param>
    /// <param name="startBit">The 0-based bit where the positions start; below zero is no storage.</param>
    /// <param name="bits">The boolean positions, one '0' or '1' for each.</param>
    [GeneratedCodeCallable]
    public static string WriteWindow(string? image, int startBit, string bits)
    {
        if (image is null || startBit < 0) return image ?? "";
        var edit = new ImageEdit(image);   // the one copy-on-write edit
        StoreWindow(edit.Chars, startBit, bits);
        return edit.ToImage();
    }

    /// <summary>The store rule of <see cref="WriteWindow"/>, made in place in the characters <paramref name="image"/>.</summary>
    internal static void StoreWindow(Span<char> image, int startBit, ReadOnlySpan<char> bits)
    {
        if (startBit >= 0) Blit(image, startBit, bits, bits.Length);
    }

    /// <summary>
    /// <see cref="WriteWindow"/> into a record image held in a mutable <paramref name="buffer"/>: splice
    /// <paramref name="bits"/> at absolute bit position <paramref name="startBit"/>, leaving every other bit untouched
    /// (§2023:8.5.1.6.3's shared byte). A .NET host entry's published record composes its image member by member in one
    /// buffer, so a bit member is written in place rather than through a new string
    /// per member; the bit-order law is the same <see cref="Blit"/>.
    /// </summary>
    /// <param name="buffer">The storage, one character for each byte, changed in place.</param>
    /// <param name="startBit">The 0-based bit where the positions start; bit 0 is the high-order bit of the first
    /// byte.</param>
    /// <param name="bits">The boolean positions, one '0' or '1' for each.</param>
    [GeneratedCodeCallable]
    public static void WriteWindowInto(char[] buffer, int startBit, string bits) => Blit(buffer, startBit, bits, bits.Length);

    /// <summary>The one write-side bit-order law: set/clear <paramref name="count"/> boolean positions of
    /// <paramref name="buf"/> starting at bit <paramref name="startBit"/>, high-order bit of each byte first.
    /// Shared by <see cref="Pack(string, int)"/> (into a fresh all-zero image) and <see cref="WriteWindow"/> (into a copy of
    /// an existing one) so the two cannot disagree about which bit is position 1. A position past the end of the
    /// buffer is dropped: the same truncation a short window gets everywhere else.</summary>
    private static void Blit(Span<char> buf, int startBit, ReadOnlySpan<char> bits, int count)
    {
        for (int i = 0; i < count; i++)
        {
            int p = startBit + i, b = p / BitsPerByte;
            if (b >= buf.Length) break;
            int mask = 1 << (BitsPerByte - 1 - p % BitsPerByte);
            int bite = StorageByte.ImageByte(buf[b]);
            buf[b] = StorageByte.ToChar((byte)(bits[i] == '1' ? bite | mask : bite & ~mask));
        }
    }

    /// <summary>The slice of a run's unpacked carrier belonging to one item: the emitter distributes a shared
    /// byte back to the several fields that occupy it.</summary>
    /// <param name="carrier">The boolean positions of the whole run, one '0' or '1' for each.</param>
    /// <param name="offset">The 0-based position in the run where the item starts.</param>
    /// <param name="count">The number of boolean positions.</param>
    [GeneratedCodeCallable]
    public static string Slice(string carrier, int offset, int count) =>
        offset >= carrier.Length ? new string('0', count)
        : carrier.Substring(offset, System.Math.Min(count, carrier.Length - offset)).PadRight(count, '0');

    /// <summary>The carrier of a TABLE of bit occurrences whose occurrences sit <paramref name="stride"/> bits apart:
    /// each occurrence's own carrier, padded with zero filler bits to <paramref name="stride"/> except the last,
    /// §2023:13.18.1.4 GR2 ("An ALIGNED clause specified for a multiple-occurrence data item applies to each occurrence of
    /// that item") puts the subject, or an ALIGNED member, of every occurrence at the first bit of a byte, so the
    /// occurrences are a whole number of bytes apart (<c>BitLayout.StrideBits</c>), and §2023:8.5.1.6.3
    /// generates filler only "as needed to advance alignment to a required natural boundary for the next item", so the
    /// last occurrence has none after it (<c>BitLayout.TableBits</c>). With every occurrence exactly
    /// <paramref name="stride"/> bits wide (a table packed bit by bit) it is the plain concatenation.
    /// <para>The padding is the table's stored implicit filler (§2023:8.5.1.6.3 "implicitly described as a filler elementary bit
    /// data item"): <paramref name="pads"/> holds the <c>stride − width</c> positions that follow each
    /// occurrence but the last, one gap after another, as <see cref="StridePads"/> reads them back, so what a group move
    /// wrote there is what the next read of the group gives. A pad string shorter than a gap reads zero beyond its end.</para></summary>
    /// <param name="occurrences">The boolean positions of each occurrence.</param>
    /// <param name="stride">The number of bits from the start of one occurrence to the start of the next.</param>
    /// <param name="pads">The filler positions between the occurrences, one gap after another.</param>
    [GeneratedCodeCallable]
    public static string Strided(string[] occurrences, int stride, string pads)
    {
        var sb = new System.Text.StringBuilder();
        int pad = occurrences.Length > 0 ? System.Math.Max(0, stride - occurrences[0].Length) : 0;
        for (int i = 0; i < occurrences.Length; i++)
        {
            sb.Append(occurrences[i]);
            if (i < occurrences.Length - 1 && pad > 0) sb.Append(Slice(pads, i * pad, pad));
        }
        return sb.ToString();
    }

    /// <summary>The inverse of <see cref="Strided"/>'s padding: the filler positions between the <paramref name="count"/>
    /// occurrences of a <paramref name="width"/>-bit table laid <paramref name="stride"/> bits apart, read from the table's
    /// unpacked <paramref name="carrier"/> starting at <paramref name="at"/>, one gap after another, the occurrences'
    /// own positions are <see cref="Slice"/>d out by the caller; this is what lies between them.</summary>
    /// <param name="carrier">The boolean positions of the whole run, one '0' or '1' for each.</param>
    /// <param name="at">The 0-based position in the run where the table starts.</param>
    /// <param name="width">The size of one occurrence in bits.</param>
    /// <param name="stride">The number of bits from the start of one occurrence to the start of the next.</param>
    /// <param name="count">The number of occurrences.</param>
    [GeneratedCodeCallable]
    public static string StridePads(string carrier, int at, int width, int stride, int count)
    {
        int pad = stride - width;
        if (pad <= 0 || count < 2) return "";
        var sb = new System.Text.StringBuilder((count - 1) * pad);
        for (int i = 0; i < count - 1; i++) sb.Append(Slice(carrier, at + i * stride + width, pad));
        return sb.ToString();
    }
}
