// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The <c>USAGE NATIONAL</c> storage-image codec: a national item's characters as the bytes its storage holds, and back
/// (the USAGE BIT codec is <see cref="CobolBits"/>). WiseOwl COBOL represents a
/// national character position as one UTF-16 code unit in <see cref="BytesPerNational"/> bytes, high-order byte first
/// (determinations D-N1/D-N3; ISO §2023:13.18.60.4 GR8 leaves the size and representation to the implementor). A byte
/// image is a string of one character per byte under the storage-byte law (<see cref="StorageByte"/>), the convention
/// every byte-form codec of the runtime shares.
/// </summary>
[GeneratedCodeCallable]
public static class NationalImage
{
    /// <summary>The UTF-16BE byte serialization of a NATIONAL string — one char per BYTE, two bytes (high-order
    /// first) per national position (D-N1: national is UTF-16, one code unit per character position). ⛔ THE ONE
    /// national→bytes reduction: <c>CobolIntrinsics.Convert</c>'s NAT source arm and the compiler-emitted CONVERT
    /// ANY raw-storage channel (a national leaf's storage bits, §2023:15.19.3 AR7) both ride it — never a second
    /// serializer. The char==byte string convention is <see cref="CobolBits.Pack"/>'s, and every byte
    /// becomes a character through <see cref="StorageByte"/>'s law.</summary>
    [GeneratedCodeCallable]
    public static string Bytes(string s)
    {
        var image = new char[s.Length * BytesPerNational];
        for (int i = 0; i < s.Length; i++) Put(image, BytesPerNational * i, s[i]);
        return new string(image);
    }

    /// <summary>⛔ THE ONE national byte-order law, write side: the high-order byte of a national character
    /// position occupies the LOWER-addressed byte (UTF-16 <b>BE</b>, D-N1). Shared by <see cref="Bytes"/> (into
    /// a fresh image) and <see cref="WriteWindow"/> (into a copy of an existing one), exactly as
    /// the USAGE BIT codec's one bit-order law is shared by <see cref="CobolBits.Pack"/> and <see cref="CobolBits.WriteWindow"/>, so the two cannot
    /// disagree about which byte comes first.</summary>
    private static void Put(Span<char> buf, int at, char c)
    {
        buf[at] = StorageByte.ToChar((byte)(c >> 8));
        buf[at + 1] = StorageByte.ToChar((byte)c);
    }

    /// <summary>Bytes per national character position — ISO §2023:13.18.60.4 GR8 leaves the size to the implementor
    /// ("National characters shall be represented in the storage of the computer as characters of a uniform size
    /// equal to or a multiple of the size of characters in the computer's alphanumeric character set. Each
    /// implementor shall specify the size and representation of characters stored for usage NATIONAL") and
    /// WiseOwl COBOL pins <b>2</b> — determination D-N1/D-N3, and the answer <c>FUNCTION BYTE-LENGTH</c>, CONVERT's
    /// raw-storage channel and CONFORMANCE.md items 33/188 already give.</summary>
    public const int BytesPerNational = 2;

    /// <summary>⛔ THE INVERSE OF <see cref="Bytes"/>: decode <paramref name="positions"/> national character
    /// positions from the UTF-16BE byte pairs at <paramref name="startByte"/> of a byte image (char==byte). A
    /// pair that runs past the end of the image decodes as the national SPACE — the same benign short-window
    /// decode <see cref="CobolBits.ReadWindow"/> gives a bit run, never a throw (a shared storage area may legitimately be
    /// shorter than a view over it, §2023:13.18.44.4 GR1's larger-of-the-two allocation notwithstanding, and a BASED
    /// window over a hand-sized ALLOCATE is the reachable case).
    /// <para>⛔ A position holding a character with no byte image (an alphanumeric item may hold any UTF-16 code unit,
    /// DOC-A.1-31) reads through <see cref="StorageByte.ImageByte"/>: the byte is <c>?</c> and EC-DATA-CONVERSION is
    /// set (§2023:8.1.2 1: every character of the alphanumeric coded character set occupies the same number of bytes, so
    /// the storage image of one that cannot is decided once, DOC-A.1-33) — never the code unit's truncated low-order
    /// byte, which would turn U+20AC into U+00AC through a national REDEFINES view.</para></summary>
    [GeneratedCodeCallable]
    public static string ReadWindow(string? image, int startByte, int positions) => image is null ? "" : ReadWindow(image.AsSpan(), startByte, positions);

    /// <summary>The read rule of <see cref="ReadWindow(string?, int, int)"/> over the characters <paramref name="image"/>, whatever holds them.</summary>
    internal static string ReadWindow(ReadOnlySpan<char> image, int startByte, int positions)
    {
        if (startByte < 0) return "";   // no storage (CobolString.Window)
        var chars = new char[positions];
        for (int i = 0; i < positions; i++)
        {
            int hi = startByte + BytesPerNational * i;
            chars[i] = hi + 1 < image.Length
                ? (char)((StorageByte.ImageByte(image[hi]) << 8) | StorageByte.ImageByte(image[hi + 1]))
                : ' ';
        }
        return new string(chars);
    }

    /// <summary>⛔ THE CHARACTER POSITIONS A FIXED WINDOW OF A RECORD IMAGE HOLDS: the read a caller that knows an item only as
    /// bytes at a place (a SORT or MERGE key, the data item an OCCURS DEPENDING ON table of a translated record depends on)
    /// takes before the item's own profile or comparison sees it. <paramref name="unit"/> is the bytes one character position
    /// of the item's usage occupies: <see cref="BytesPerNational"/> decodes the UTF-16BE pairs through
    /// <see cref="ReadWindow"/>, and 1 is the bytes themselves. A window past the end of the image is completed with spaces.</summary>
    internal static string Characters(string image, int startByte, int byteLength, int unit)
    {
        if (unit == BytesPerNational) return ReadWindow(image, startByte, byteLength / unit);
        int needed = startByte + byteLength;
        return (image.Length < needed ? image.PadRight(needed) : image).Substring(startByte, byteLength);
    }

    /// <summary>The receiving twin of <see cref="ReadWindow"/>: splice <paramref name="value"/>, fitted to
    /// exactly <paramref name="positions"/> national positions, into <paramref name="image"/> as UTF-16BE byte
    /// pairs starting at <paramref name="startByte"/>, leaving every other byte of the image untouched (ISO
    /// §2023:13.18.44.4 GR1 — the shared area is one storage area and a write through one view must not disturb the
    /// bytes of another). Fitting happens in POSITIONS, before serialization: padding the BYTES with 0x20 would
    /// manufacture U+2020 national characters instead of national spaces.</summary>
    [GeneratedCodeCallable]
    public static string WriteWindow(string? image, int startByte, int positions, string value)
    {
        if (image is null || startByte < 0) return image ?? "";   // a store into no storage is lost (CobolString.Window)
        var edit = new ImageEdit(image);   // the one copy-on-write edit
        StoreWindow(edit.Chars, startByte, positions, value);
        return edit.ToImage();
    }

    /// <summary>The store rule of <see cref="WriteWindow"/>, made in place in the characters <paramref name="image"/>.</summary>
    internal static void StoreWindow(Span<char> image, int startByte, int positions, string value)
    {
        if (startByte < 0) return;   // a store into no storage is lost (CobolString.Window)
        for (int i = 0; i < positions; i++)
        {
            int hi = startByte + BytesPerNational * i;
            if (hi + 1 >= image.Length) break;
            Put(image, hi, i < value.Length ? value[i] : ' ');
        }
    }

    /// <summary>The national CONTENT a whole storage image becomes in a receiver whose length is the content's — a
    /// dynamic-length national item (ISO §2023:8.5.1.10.4: "The new length of the dynamic-length elementary item is
    /// determined by the length of new content"). The image's UTF-16BE pairs decode as <see cref="ReadWindow"/>
    /// decodes them; an ODD byte count cannot be whole national content, so its last position is completed with the
    /// alphanumeric space, the fill §2023:14.9.25.4 GR4's elementary-move rules supply and the fixed national receiver
    /// already takes (design D-N8): the three bytes "ABC" become two positions, U+4142 and U+4320.</summary>
    [GeneratedCodeCallable]
    public static string FromStorage(string image)
    {
        var chars = new char[(image.Length + BytesPerNational - 1) / BytesPerNational];
        for (int i = 0; i < chars.Length; i++)
        {
            int hi = BytesPerNational * i;
            byte lo = hi + 1 < image.Length ? StorageByte.ImageByte(image[hi + 1]) : StorageByte.ToByte(' ');
            chars[i] = (char)((StorageByte.ImageByte(image[hi]) << 8) | lo);
        }
        return new string(chars);
    }

    /// <summary>⛔ THE SPACE OF A FIXED-FORM FIELD, in the unit of the item's data: <paramref name="chars"/>
    /// image characters of padding for a component whose character positions occupy <paramref name="unit"/> image
    /// characters each. A national position's space is the national space, the UTF-16BE pair (00, 20), never the byte 0x20
    /// twice (that pair is U+2020), so a national member is padded and trimmed in WHOLE POSITIONS exactly as an
    /// alphanumeric one is in characters.</summary>
    internal static string SpacesFor(long chars, int unit) =>
        unit == BytesPerNational
            ? Bytes(new string(' ', (int)Math.Min(int.MaxValue / unit, chars / unit)))
            : new string(' ', (int)Math.Min(int.MaxValue, chars));

    /// <summary>The inverse of <see cref="SpacesFor"/>: <paramref name="data"/> without the trailing spaces of its own
    /// unit, whole positions at a time (a national position is a space only as the whole pair).</summary>
    internal static string TrimTrailingSpaces(string data, int unit)
    {
        if (unit != BytesPerNational) return data.TrimEnd(' ');
        if (data.Length % unit != 0) return data;   // not whole positions: no position of it is padding
        string space = Bytes(" ");
        int end = data.Length;
        while (end >= unit && string.CompareOrdinal(data, end - unit, space, 0, unit) == 0) end -= unit;
        return data[..end];
    }
}
