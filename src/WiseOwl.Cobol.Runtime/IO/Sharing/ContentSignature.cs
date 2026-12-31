// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Security.Cryptography;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>What tells whether a file still has the content that a transaction replaced: its length, and the SHA-256 of its first and of its last <see cref="Sampled"/> bytes.</summary>
internal readonly record struct ContentSignature(long Length, UInt256 First, UInt256 Last)
{
    /// <summary>A WIRE VALUE: how many bytes each hash covers at most.</summary>
    internal const int Sampled = 4096;

    /// <summary>A WIRE VALUE: the bytes of a signature in a log.</summary>
    internal const int Bytes = 8 + (2 * SHA256.HashSizeInBytes);

    /// <summary>The signature of <paramref name="file"/> as it is now; its position is left where it was.</summary>
    internal static ContentSignature Of(FileStream file)
    {
        long length = file.Length, position = file.Position;
        try
        {
            byte[] sample = new byte[(int)Math.Min(length, Sampled)];
            file.Position = 0;
            file.ReadExactly(sample);
            var first = UInt256.HashOf(sample);
            file.Position = length - sample.Length;
            file.ReadExactly(sample);
            return new(length, first, UInt256.HashOf(sample));
        }
        finally { file.Position = position; }
    }

    /// <summary>Whether <paramref name="file"/>, which is at least as long, still begins with this content or ends it as it did: another program may have rewritten a record at one end since.
    /// Its position is not kept.</summary>
    internal bool IsPartlyAtTheStartOf(FileStream file)
    {
        byte[] sample = new byte[(int)Math.Min(Length, Sampled)];
        file.Position = 0;
        file.ReadExactly(sample);
        if (UInt256.HashOf(sample) == First) return true;
        file.Position = Length - sample.Length;
        file.ReadExactly(sample);
        return UInt256.HashOf(sample) == Last;
    }

    internal void WriteTo(Span<byte> into)
    {
        BinaryPrimitives.WriteInt64LittleEndian(into, Length);
        First.WriteTo(into[8..]);
        Last.WriteTo(into[(8 + SHA256.HashSizeInBytes)..]);
    }

    internal static ContentSignature ReadFrom(ReadOnlySpan<byte> from) =>
        new(BinaryPrimitives.ReadInt64LittleEndian(from), UInt256.ReadFrom(from[8..]), UInt256.ReadFrom(from[(8 + SHA256.HashSizeInBytes)..]));
}

/// <summary>A SHA-256 as a value that compares.</summary>
internal readonly record struct UInt256(UInt128 High, UInt128 Low)
{
    internal static UInt256 HashOf(ReadOnlySpan<byte> bytes)
    {
        Span<byte> hash = stackalloc byte[SHA256.HashSizeInBytes];
        SHA256.HashData(bytes, hash);
        return ReadFrom(hash);
    }

    internal void WriteTo(Span<byte> into)
    {
        BinaryPrimitives.WriteUInt128BigEndian(into, High);
        BinaryPrimitives.WriteUInt128BigEndian(into[16..], Low);
    }

    internal static UInt256 ReadFrom(ReadOnlySpan<byte> from) => new(BinaryPrimitives.ReadUInt128BigEndian(from), BinaryPrimitives.ReadUInt128BigEndian(from[16..]));
}
