// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>What an assembly states of itself outside its metadata, written into the finished image: its version resource, then its signature, which covers the rest.</summary>
internal static class AssemblyImage
{
    /// <summary>Finish <paramref name="image"/>, the assembly a back end wrote for <paramref name="options"/>.</summary>
    internal static void Finish(Stream image, string fileName, bool library, BackendOptions options)
    {
        VersionResource.AddTo(image, fileName, library, options.Attributes ?? []);
        options.StrongName?.Sign(image);
    }
}

/// <summary>The headers of a PE image in memory (ECMA-335 II.25.2), by their offsets in it.</summary>
internal sealed class PortableImage(byte[] bytes)
{
    /// <summary>The length of one section header.</summary>
    internal const int SectionHeaderSize = 40;

    private int Coff => Int(0x3C) + 4;   // after the signature
    private int Optional => Coff + 20;

    internal int SectionCount
    {
        get => BinaryPrimitives.ReadUInt16LittleEndian(bytes.AsSpan(Coff + 2));
        set => BinaryPrimitives.WriteUInt16LittleEndian(bytes.AsSpan(Coff + 2), checked((ushort)value));
    }

    internal int SectionAlignment => Int(Optional + 32);
    internal int FileAlignment => Int(Optional + 36);
    internal int HeadersSize => Int(Optional + 60);

    internal int InitializedDataSize
    {
        get => Int(Optional + 8);
        set => Put(Optional + 8, value);
    }

    internal int ImageSize
    {
        get => Int(Optional + 56);
        set => Put(Optional + 56, value);
    }

    private int SectionHeaders => Optional + BinaryPrimitives.ReadUInt16LittleEndian(bytes.AsSpan(Coff + 16));

    /// <summary>Where the section headers end, and the padding before the first section begins.</summary>
    internal int SectionHeadersEnd => SectionHeaders + SectionHeaderSize * SectionCount;

    /// <summary>The offset of a data directory's entry, an address and a size: PE32+ has its directories further on than PE32.</summary>
    internal int DataDirectory(int number) => Optional + (BinaryPrimitives.ReadUInt16LittleEndian(bytes.AsSpan(Optional)) == 0x20B ? 112 : 96) + 8 * number;

    /// <summary>The offset in the file of what the entry at <paramref name="entry"/> names by its address.</summary>
    internal int OffsetOf(int entry)
    {
        int address = Int(entry);
        for (int section = SectionHeaders; section < SectionHeadersEnd; section += SectionHeaderSize)
            if (address >= Int(section + 12) && address < Int(section + 12) + Int(section + 16)) return address - Int(section + 12) + Int(section + 20);
        throw new InvalidOperationException($"no section holds the address {address:X}");
    }

    internal int Int(int at) => BinaryPrimitives.ReadInt32LittleEndian(bytes.AsSpan(at));
    internal void Put(int at, int value) => BinaryPrimitives.WriteInt32LittleEndian(bytes.AsSpan(at), value);
}
