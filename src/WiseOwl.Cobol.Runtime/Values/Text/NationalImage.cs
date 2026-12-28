// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

namespace WiseOwl.Cobol.Runtime.Values.Text;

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
    /// <summary>The UTF-16BE byte serialization of a NATIONAL string, one char per BYTE, two bytes (high-order
    /// first) per national position (D-N1: national is UTF-16, one code unit per character position). The one
    /// national→bytes reduction: <c>ConversionFunctions.Convert</c>'s NAT source arm and the compiler-emitted CONVERT
    /// ANY raw-storage channel (a national leaf's storage bits, §2023:15.19.3 AR7) both ride it, never a second
    /// serializer. The char==byte string convention is <see cref="CobolBits.Pack(string, int)"/>'s, and every byte
    /// becomes a character through <see cref="StorageByte"/>'s law.</summary>
    /// <param name="s">The national characters.</param>
    [GeneratedCodeCallable]
    public static string Bytes(string s)
    {
        var image = new char[s.Length * BytesPerNational];
        PutAll(image, s);
        return new string(image);
    }

    /// <summary>The one national byte-order law, write side: the high-order byte of a national character
    /// position occupies the LOWER-addressed byte (UTF-16 <b>be</b>, D-N1). Shared by <see cref="Bytes"/> (into
    /// a fresh image) and <see cref="StoreWindow"/> (into an existing one), exactly as
    /// the USAGE BIT codec's one bit-order law is shared by <see cref="CobolBits.Pack(string, int)"/> and <see cref="CobolBits.WriteWindow"/>, so the two cannot
    /// disagree about which byte comes first.</summary>
    private static void Put(Span<char> buf, int at, char c)
    {
        buf[at] = StorageByte.ToChar((byte)(c >> 8));
        buf[at + 1] = StorageByte.ToChar((byte)c);
    }

    /// <summary><see cref="Put"/> of every character of <paramref name="value"/>, from the start of <paramref name="image"/>, which holds them. Eight positions at a time while no
    /// byte of them is <c>0xFF</c>, the one byte whose character is not its own code (<see cref="StorageByte.ToChar"/>).</summary>
    private static void PutAll(Span<char> image, ReadOnlySpan<char> value)
    {
        int i = 0;
        ref ushort from = ref MemoryMarshal.GetReference(MemoryMarshal.Cast<char, ushort>(value));
        ref ushort to = ref MemoryMarshal.GetReference(MemoryMarshal.Cast<char, ushort>(image[..(value.Length * BytesPerNational)]));
        for (; i <= value.Length - Vector128<ushort>.Count; i += Vector128<ushort>.Count)
        {
            var characters = Vector128.LoadUnsafe(ref from, (nuint)i);
            if (Vector128.EqualsAny(characters.AsByte(), Vector128<byte>.AllBitsSet))
            {
                for (int k = i; k < i + Vector128<ushort>.Count; k++) Put(image, BytesPerNational * k, value[k]);
                continue;
            }
            var (first, second) = Vector128.Widen(characters);
            Pair(first).StoreUnsafe(ref to, (nuint)(BytesPerNational * i));
            Pair(second).StoreUnsafe(ref to, (nuint)(BytesPerNational * i + Vector128<ushort>.Count));
        }
        for (; i < value.Length; i++) Put(image, BytesPerNational * i, value[i]);

        // the high-order byte's character at the lower address
        static Vector128<ushort> Pair(Vector128<uint> character)
        {
            var (high, low) = (character >> 8, character & Vector128.Create(0xFFu));
            return (BitConverter.IsLittleEndian ? high | (low << 16) : low | (high << 16)).AsUInt16();
        }
    }

    /// <summary>Bytes per national character position, ISO §2023:13.18.60.4 GR8 leaves the size to the implementor
    /// ("National characters shall be represented in the storage of the computer as characters of a uniform size
    /// equal to or a multiple of the size of characters in the computer's alphanumeric character set. Each
    /// implementor shall specify the size and representation of characters stored for usage NATIONAL") and
    /// WiseOwl COBOL pins <b>2</b>, determination D-N1/D-N3, and the answer <c>FUNCTION BYTE-LENGTH</c>, CONVERT's
    /// raw-storage channel and docs/conformance items 33/188 already give.</summary>
    public const int BytesPerNational = 2;

    /// <summary>The inverse of <see cref="Bytes"/>: decode <paramref name="positions"/> national character
    /// positions from the UTF-16BE byte pairs at <paramref name="startByte"/> of a byte image (char==byte). A
    /// pair that runs past the end of the image decodes as the national SPACE: the same benign short-window
    /// decode <see cref="CobolBits.ReadWindow(string?, int, int)"/> gives a bit run, never a throw (a shared storage area may legitimately be
    /// shorter than a view over it, §2023:13.18.44.4 GR1's larger-of-the-two allocation notwithstanding, and a BASED
    /// window over a hand-sized ALLOCATE is the reachable case).
    /// <para>A position holding a character with no byte image (an alphanumeric item may hold any UTF-16 code unit,
    /// DOC-A.1-31) reads through <see cref="StorageByte.ImageByte"/>: the byte is <c>?</c> and EC-DATA-CONVERSION is
    /// set (§2023:8.1.2 1: every character of the alphanumeric coded character set occupies the same number of bytes, so
    /// the storage image of one that cannot is decided once, DOC-A.1-33), never the code unit's truncated low-order
    /// byte, which would turn U+20AC into U+00AC through a national REDEFINES view.</para></summary>
    /// <param name="image">The storage, one character for each byte, or null for none.</param>
    /// <param name="startByte">The 0-based byte where the positions start; below zero is no storage.</param>
    /// <param name="positions">The number of national character positions.</param>
    [GeneratedCodeCallable]
    public static string ReadWindow(string? image, int startByte, int positions) => image is null ? "" : ReadWindow(image.AsSpan(), startByte, positions);

    /// <summary>The read rule of <see cref="ReadWindow(string?, int, int)"/> over the characters <paramref name="image"/>, whatever holds them.</summary>
    internal static string ReadWindow(ReadOnlySpan<char> image, int startByte, int positions)
    {
        if (startByte < 0) return "";   // no storage (CobolString.Window)
        var chars = new char[positions];
        int held = Math.Min(positions, Math.Max(0, image.Length - startByte) / BytesPerNational);
        if (held > 0) TakeAll(image.Slice(startByte, held * BytesPerNational), chars, referenced: true);
        chars.AsSpan(held).Fill(' ');
        return new string(chars);
    }

    /// <summary>The characters of the byte pairs of <paramref name="image"/>, the inverse of <see cref="PutAll"/>. Eight positions at a time while every character is below U+0100,
    /// so that it is its own byte. The content is <paramref name="referenced"/> when a statement takes these characters, and one with no byte image then sets EC-DATA-CONVERSION
    /// (<see cref="StorageByte.ImageByte"/>); it is not when they are only sought through (<see cref="Examine"/>).</summary>
    private static void TakeAll(ReadOnlySpan<char> image, Span<char> characters, bool referenced)
    {
        int i = 0, count = image.Length / BytesPerNational;
        ref ushort from = ref MemoryMarshal.GetReference(MemoryMarshal.Cast<char, ushort>(image));
        ref ushort to = ref MemoryMarshal.GetReference(MemoryMarshal.Cast<char, ushort>(characters));
        for (; i <= count - Vector128<ushort>.Count; i += Vector128<ushort>.Count)
        {
            var first = Vector128.LoadUnsafe(ref from, (nuint)(BytesPerNational * i));
            var second = Vector128.LoadUnsafe(ref from, (nuint)(BytesPerNational * i + Vector128<ushort>.Count));
            if (((first | second) & Vector128.Create((ushort)0xFF00)) != Vector128<ushort>.Zero)
            {
                for (int k = i; k < i + Vector128<ushort>.Count; k++) characters[k] = referenced ? Take(image, k) : Examined(image, k);
                continue;
            }
            Vector128.Narrow(Character(first.AsUInt32()), Character(second.AsUInt32())).StoreUnsafe(ref to, (nuint)i);
        }
        for (; i < count; i++) characters[i] = referenced ? Take(image, i) : Examined(image, i);

        static char Take(ReadOnlySpan<char> image, int position) =>
            (char)((StorageByte.ImageByte(image[BytesPerNational * position]) << 8) | StorageByte.ImageByte(image[BytesPerNational * position + 1]));

        static Vector128<uint> Character(Vector128<uint> pair) =>
            BitConverter.IsLittleEndian ? ((pair & Vector128.Create(0xFFu)) << 8) | (pair >> 16) : ((pair >> 16) << 8) | (pair & Vector128.Create(0xFFu));
    }

    /// <summary>The characters of the byte pairs of <paramref name="image"/>, for a search that may look past what its statement references: no exception condition is set.</summary>
    internal static void Examine(ReadOnlySpan<char> image, Span<char> characters) => TakeAll(image, characters, referenced: false);

    /// <summary>The character of the byte pair at zero-based <paramref name="position"/> of <paramref name="image"/>, as <see cref="Examine"/> takes it.</summary>
    internal static char Examined(ReadOnlySpan<char> image, int position) =>
        (char)((StorageByte.ToByte(image[BytesPerNational * position]) << 8) | StorageByte.ToByte(image[BytesPerNational * position + 1]));

    /// <summary>The character positions a fixed window of a record image holds: the read a caller that knows an item only as
    /// bytes at a place (a SORT or MERGE key, the data item an OCCURS DEPENDING ON table of a translated record depends on)
    /// takes before the item's own profile or comparison sees it. <paramref name="unit"/> is the bytes one character position
    /// of the item's usage occupies: <see cref="BytesPerNational"/> decodes the UTF-16BE pairs through
    /// <see cref="ReadWindow(string?, int, int)"/>, and 1 is the bytes themselves. A window past the end of the image is completed with spaces.</summary>
    internal static string Characters(string image, int startByte, int byteLength, int unit)
    {
        if (unit == BytesPerNational) return ReadWindow(image, startByte, byteLength / unit);
        int needed = startByte + byteLength;
        return (image.Length < needed ? image.PadRight(needed) : image).Substring(startByte, byteLength);
    }

    /// <summary>The receiving twin of <see cref="ReadWindow(string?, int, int)"/>, made in place in the characters <paramref name="image"/>: splice
    /// <paramref name="value"/>, fitted to exactly <paramref name="positions"/> national positions, as UTF-16BE byte pairs starting at
    /// <paramref name="startByte"/>, leaving every other byte untouched (ISO §2023:13.18.44.4 GR1, the shared area is one storage
    /// area and a write through one view must not disturb the bytes of another). Fitting happens in positions, before
    /// serialization: padding the BYTES with 0x20 would manufacture U+2020 national characters instead of national spaces.</summary>
    internal static void StoreWindow(Span<char> image, int startByte, int positions, string value)
    {
        if (startByte < 0) return;   // a store into no storage is lost (CobolString.Window)
        int held = Math.Min(positions, Math.Max(0, image.Length - startByte) / BytesPerNational);
        if (held <= 0) return;
        var stored = image.Slice(startByte, held * BytesPerNational);
        int taken = Math.Min(held, value.Length);
        PutAll(stored, value.AsSpan(0, taken));
        for (int i = taken; i < held; i++) Put(stored, BytesPerNational * i, ' ');
    }

    /// <summary>Store <paramref name="characters"/> in place from <paramref name="startByte"/> on; a position whose two bytes the area does not hold is not storage.</summary>
    internal static void StoreCharacters(Span<char> image, int startByte, ReadOnlySpan<char> characters)
    {
        int held = Math.Min(characters.Length, Math.Max(0, image.Length - startByte) / BytesPerNational);
        if (held > 0) PutAll(image.Slice(startByte, held * BytesPerNational), characters[..held]);
    }

    /// <summary>Fill <paramref name="image"/>, whole positions, with national spaces.</summary>
    internal static void StoreSpaces(Span<char> image)
    {
        for (int i = 0; i < image.Length; i += BytesPerNational) Put(image, i, ' ');
    }

    /// <summary>The national CONTENT a whole storage image becomes in a receiver whose length is the content's, a
    /// dynamic-length national item (ISO §2023:8.5.1.10.4: "The new length of the dynamic-length elementary item is
    /// determined by the length of new content"). The image's UTF-16BE pairs decode as <see cref="ReadWindow(string?, int, int)"/>
    /// decodes them; an odd byte count cannot be whole national content, so its last position is completed with the
    /// alphanumeric space, the fill §2023:14.9.25.4 GR4's elementary-move rules supply and the fixed national receiver
    /// already takes (determination D-N8): the three bytes "ABC" become two positions, U+4142 and U+4320.</summary>
    /// <param name="image">The storage, one character for each byte.</param>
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

    /// <summary>The SPACE of a fixed-form field, in the unit of the item's data: <paramref name="chars"/>
    /// image characters of padding for a component whose character positions occupy <paramref name="unit"/> image
    /// characters each. A national position's space is the national space, the UTF-16BE pair (00, 20), never the byte 0x20
    /// twice (that pair is U+2020), so a national member is padded and trimmed in whole positions exactly as an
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
