// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The national coded character sets of a CODE-SET clause whose coded characters are not the native ones
/// (ISO §2023:12.3.7.4 GR7 f and g). UTF-16 is the native national set, and so has no conversion.</summary>
[GeneratedCodeCallable]
public enum NationalMediumCode
{
    /// <summary>UCS-4: each character is its ISO/IEC 10646 code in four bytes, the high-order byte first.</summary>
    Ucs4,

    /// <summary>UTF-8: each character is one to four bytes.</summary>
    Utf8,
}

/// <summary>
/// The CODE-SET conversion of national records (ISO §2023:13.18.13.4 GR6) for the two national coded character sets whose
/// characters do not have the size they have in the record area. It converts a record whole, so the compiler registers it only
/// for a file whose elementary items are all described as usage national (§2023:13.18.13.3 SR3 b).
/// <para><b>The size of a record on the medium</b> (§2023:13.18.43.4 GR2: the RECORD clause specifies the size in the record area, and
/// the CODE-SET clause may give the record another one on the medium; docs/conformance/2/DOC-A.3-27.md states the calculation).
/// A national position is two bytes in the record area and has <see cref="BytesPerPosition"/> bytes on the medium, the most any
/// character of one position needs. The coded characters stand first, with nothing between them, and spaces of the coded character
/// set follow up to that size. So the size is a function of the record's size in the record area alone: a fixed-length file's records
/// stay fixed-length, and a REWRITE of a record of the same size replaces it in place, whatever the characters are.</para>
/// <para>A supplementary character is two positions in the record area (UTF-16) and one coded character on the medium. A surrogate
/// that has no partner is no character of either set, so an output statement refuses the record
/// (<see cref="HasCharacterWithoutImage"/>).</para>
/// </summary>
internal sealed class NationalCodeSetConversion(NationalMediumCode code)
{
    private const int Ucs4Bytes = 4;

    /// <summary>The bytes the medium has for each national position of a record: four in UCS-4; three in UTF-8, where a character of
    /// one position takes at most three and a character of two positions takes four.</summary>
    private int BytesPerPosition => code is NationalMediumCode.Ucs4 ? Ucs4Bytes : 3;

    /// <summary>The bytes that a record of <paramref name="length"/> bytes of the record area occupies on the medium. A last byte that is
    /// half a position is no character, and crosses as it is.</summary>
    public int MediumLength(int length) =>
        length / NationalImage.BytesPerNational * BytesPerPosition + length % NationalImage.BytesPerNational;

    /// <summary>Whether <paramref name="record"/> holds a character that has no associated coded character (§2023:13.18.13.4 GR6 b).</summary>
    public bool HasCharacterWithoutImage(ReadOnlySpan<char> record)
    {
        if (FileCharacterSet.HasCharacterWithoutByteImage(record)) return true;
        string text = Characters(record.ToString());
        for (int i = 0; i < text.Length; i++)
        {
            if (!char.IsSurrogate(text[i])) continue;
            if (!char.IsHighSurrogate(text[i]) || i + 1 == text.Length || !char.IsLowSurrogate(text[i + 1])) return true;
            i++;
        }
        return false;
    }

    /// <summary>GR6 b: the medium form of a record, one channel character for each byte.</summary>
    /// <param name="record">The record area's bytes, UTF-16BE pairs, one character for each byte.</param>
    /// <param name="fill">Give the record its size on the medium (<see cref="MediumLength"/>). False for a line of a text stream, which ends
    /// where its text does.</param>
    public string ToMedium(string record, bool fill)
    {
        string text = Characters(record);
        var medium = new StringBuilder(MediumLength(record.Length));
        if (code is NationalMediumCode.Utf8) medium.Append(LineSequentialEncoding.ToChannel(text, nationalArea: false));
        else foreach (var character in text.EnumerateRunes()) AppendUcs4(medium, character.Value);
        if (!fill) return medium.ToString();
        for (int size = text.Length * BytesPerPosition; medium.Length < size;)
        {
            if (code is NationalMediumCode.Utf8) medium.Append(' ');
            else AppendUcs4(medium, ' ');
        }
        if (record.Length % NationalImage.BytesPerNational != 0) medium.Append((char)StorageByte.ToByte(record[^1]));
        return medium.ToString();
    }

    /// <summary>GR6 a: the record area's form of a record just read, at the size <see cref="MediumLength"/> gives this one. What the size of
    /// the medium record does not account for (a record another program wrote with no spaces behind it, cut short at the end of the file) is
    /// kept too, less its trailing spaces.</summary>
    /// <param name="medium">The record on the medium, one character for each byte.</param>
    /// <param name="halfPosition">Whether the file has records that end in half a position, so that one byte past the last position is that half.</param>
    public string FromMedium(string medium, bool halfPosition)
    {
        int positions = medium.Length / BytesPerPosition;
        bool half = halfPosition && medium.Length % BytesPerPosition == 1;
        string coded = half ? medium[..^1] : medium;
        string text = code is NationalMediumCode.Utf8 ? LineSequentialEncoding.FromChannel(coded, nationalArea: false) : Ucs4Characters(coded);
        if (text.Length > positions) text = text[..positions] + text[positions..].TrimEnd(' ');
        string record = NationalImage.Bytes(text);
        return half ? record + StorageByte.ToChar((byte)medium[^1]) : record;
    }

    /// <summary>The characters of a record area's UTF-16BE pairs; half a position at the end is none.</summary>
    private static string Characters(string record) => NationalImage.ReadWindow(record, 0, record.Length / NationalImage.BytesPerNational);

    private static void AppendUcs4(StringBuilder medium, int character) =>
        medium.Append((char)(character >> 24)).Append((char)((character >> 16) & 0xFF)).Append((char)((character >> 8) & 0xFF)).Append((char)(character & 0xFF));

    /// <summary>The characters of a run of UCS-4 codes. A code that is no character, and bytes that are no whole code, read as an unpaired
    /// surrogate, as a byte that is not UTF-8 does (<see cref="LineSequentialEncoding"/>): it is no character of the record area either, so a
    /// WRITE of it is refused and never silently replaces it.</summary>
    private static string Ucs4Characters(string coded)
    {
        var text = new StringBuilder(coded.Length / Ucs4Bytes);
        for (int at = 0; at < coded.Length; at += Ucs4Bytes)
        {
            uint value = 0;
            for (int i = at; i < Math.Min(at + Ucs4Bytes, coded.Length); i++) value = (value << 8) | coded[i];
            if (at + Ucs4Bytes <= coded.Length && Rune.TryCreate(value, out var character)) text.Append(character.ToString());
            else text.Append((char)(0xDC00 | (value & 0xFF)));
        }
        return text.ToString();
    }
}
