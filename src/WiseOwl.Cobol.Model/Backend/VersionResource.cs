// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Runtime.InteropServices;
using System.Text;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>
/// The Win32 version resource of an assembly that states something of itself: what Windows shows of a file (Explorer's Details page,
/// <c>FileVersionInfo</c>) and what the .NET SDK copies into the program's <c>.exe</c>. It repeats the assembly's attributes, which other
/// systems read. The content is the one the C# compiler writes from the same attributes, and this one writer adds it to the image whichever
/// back end wrote that: Mono.Cecil has no way to write one.
/// </summary>
internal static class VersionResource
{
    private const int VersionResourceType = 16;   // RT_VERSION
    private const int SectionHeaderSize = 40;
    private const int ResourceDirectory = 2 * 8;   // the third of the optional header's data directories (ECMA-335 II.25.2.3.3)

    /// <summary>Add the resource to a PE image, in a section of its own after the others. Nothing is added for an assembly that states nothing.</summary>
    /// <param name="image">The image, read and written in place.</param>
    /// <param name="fileName">The assembly's file name.</param>
    /// <param name="library">Whether the assembly is a library.</param>
    /// <param name="attributes">What the assembly states.</param>
    internal static void AddTo(Stream image, string fileName, bool library, IReadOnlyList<AssemblyAttributeValue> attributes)
    {
        if (attributes.Count == 0) return;
        image.Position = 0;
        var bytes = new byte[image.Length];
        image.ReadExactly(bytes);

        // ECMA-335 II.25.2: the PE file header after the signature, the optional header, then the section headers.
        int coff = checked(Int(bytes, 0x3C) + 4), sections = Short(bytes, coff + 2), optional = coff + 20;
        int directories = optional + (Short(bytes, optional) == 0x20B ? 112 : 96);   // PE32+ or PE32
        int sectionAlignment = Int(bytes, optional + 32), fileAlignment = Int(bytes, optional + 36);
        int header = optional + Short(bytes, coff + 16) + SectionHeaderSize * sections;
        if (header + SectionHeaderSize > Int(bytes, optional + 60) || Int(bytes, directories + ResourceDirectory) != 0)
            throw new InvalidOperationException($"the image of {fileName} has no room for a version resource, or has one");

        int address = Aligned(Int(bytes, optional + 56), sectionAlignment), offset = Aligned(bytes.Length, fileAlignment);
        byte[] section = Section(Content(fileName, library, attributes), address);
        int rawSize = Aligned(section.Length, fileAlignment);

        Encoding.ASCII.GetBytes(".rsrc", bytes.AsSpan(header));
        Put(bytes, header + 8, section.Length);
        Put(bytes, header + 12, address);
        Put(bytes, header + 16, rawSize);
        Put(bytes, header + 20, offset);
        Put(bytes, header + 36, 0x40000040);   // initialized data, readable
        BinaryPrimitives.WriteUInt16LittleEndian(bytes.AsSpan(coff + 2), checked((ushort)(sections + 1)));
        Put(bytes, optional + 8, Int(bytes, optional + 8) + rawSize);   // SizeOfInitializedData
        Put(bytes, optional + 56, Aligned(address + section.Length, sectionAlignment));   // SizeOfImage
        Put(bytes, directories + ResourceDirectory, address);
        Put(bytes, directories + ResourceDirectory + 4, section.Length);

        image.Position = 0;
        image.Write(bytes);
        image.SetLength(offset + rawSize);
        image.Position = offset;
        image.Write(section);
        image.Position = 0;
    }

    /// <summary>The section: a directory of types, of names and of languages with one entry each, the data's description, and the data.</summary>
    private static byte[] Section(byte[] content, int address)
    {
        const int directory = 24, description = 3 * directory, data = description + 16;
        const int isDirectory = unchecked((int)0x80000000);
        var section = new byte[data + content.Length];
        int[] ids = [VersionResourceType, 1, 0];
        int[] targets = [directory | isDirectory, 2 * directory | isDirectory, description];
        for (int level = 0; level < 3; level++)
        {
            BinaryPrimitives.WriteUInt16LittleEndian(section.AsSpan(level * directory + 14), 1);   // one entry with a number
            Put(section, level * directory + 16, ids[level]);
            Put(section, level * directory + 20, targets[level]);
        }
        Put(section, description, address + data);
        Put(section, description + 4, content.Length);
        content.CopyTo(section, data);
        return section;
    }

    /// <summary>The VS_VERSIONINFO structure: the fixed numbers, then the texts, each where the C# compiler puts it.</summary>
    internal static byte[] Content(string fileName, bool library, IReadOnlyList<AssemblyAttributeValue> attributes)
    {
        string? Stated(string name) => attributes.FirstOrDefault(a => a.AttributeType == $"System.Reflection.Assembly{name}Attribute")?.Arguments[0];
        string version = AssemblyAttributeOption.VersionIn(attributes).ToString();
        string fileVersion = Stated("FileVersion") ?? version, productVersion = Stated("InformationalVersion") ?? fileVersion;
        (string Name, string? Value)[] texts =
        [
            ("Comments", Stated("Description")), ("CompanyName", Stated("Company")), ("FileDescription", Stated("Title") ?? " "), ("FileVersion", fileVersion),
            ("InternalName", fileName), ("LegalCopyright", Stated("Copyright") ?? " "), ("LegalTrademarks", Stated("Trademark")), ("OriginalFilename", fileName),
            ("ProductName", Stated("Product")), ("ProductVersion", productVersion), ("Assembly Version", version),
        ];

        var writer = new BlockWriter();
        writer.Block("VS_VERSION_INFO", 52, text: false, () =>
        {
            var (fileHigh, fileLow) = Numbers(fileVersion);
            var (productHigh, productLow) = Numbers(productVersion);
            uint[] numbers = [0xFEEF04BD, 0x00010000, fileHigh, fileLow, productHigh, productLow, 0x3F, 0, 4 /* Windows */, library ? 2u : 1u, 0, 0, 0];
            foreach (uint number in numbers) writer.Number(number);
            writer.Block("VarFileInfo", 0, text: true, () => writer.Block("Translation", 4, text: false, () => writer.Number(1200u << 16)));   // no language, UTF-16
            writer.Block("StringFileInfo", 0, text: true, () => writer.Block("000004b0", 0, text: true, () =>
            {
                foreach (var (name, value) in texts)
                    if (value is not null) writer.Block(name, value.Length + 1, text: true, () => writer.Text(value));
            }));
        });
        return writer.ToArray();
    }

    /// <summary>The four numbers a version begins with, two in each word: a part that is no number ends them, after the digits it begins with.</summary>
    private static (uint High, uint Low) Numbers(string version)
    {
        var numbers = new uint[4];
        string[] parts = version.Split('.', 5);
        for (int i = 0; i < Math.Min(4, parts.Length); i++)
        {
            int digits = parts[i].TakeWhile(char.IsAsciiDigit).Count();
            foreach (char digit in parts[i].AsSpan(0, digits)) numbers[i] = (numbers[i] * 10 + (uint)(digit - '0')) & 0xFFFF;
            if (digits < parts[i].Length || digits == 0) break;
        }
        return (numbers[0] << 16 | numbers[1], numbers[2] << 16 | numbers[3]);
    }

    private static int Aligned(int value, int alignment) => checked(value + alignment - 1) / alignment * alignment;
    private static int Int(byte[] bytes, int at) => BinaryPrimitives.ReadInt32LittleEndian(bytes.AsSpan(at));
    private static int Short(byte[] bytes, int at) => BinaryPrimitives.ReadUInt16LittleEndian(bytes.AsSpan(at));
    private static void Put(byte[] bytes, int at, int value) => BinaryPrimitives.WriteInt32LittleEndian(bytes.AsSpan(at), value);

    /// <summary>Writes the nested blocks of a version resource: a length, the length of the value, whether the value is text, a name, the value and the
    /// blocks inside, each part beginning on a boundary of four bytes.</summary>
    private sealed class BlockWriter
    {
        private readonly List<byte> _bytes = [];

        internal void Block(string name, int valueLength, bool text, Action inside)
        {
            Align();
            int start = _bytes.Count;
            Half(0);
            Half(checked((ushort)valueLength));
            Half(text ? (ushort)1 : (ushort)0);
            Text(name);
            Align();
            inside();
            BinaryPrimitives.WriteUInt16LittleEndian(CollectionsMarshal.AsSpan(_bytes)[start..], checked((ushort)(_bytes.Count - start)));
        }

        internal void Number(uint value)
        {
            Half((ushort)value);
            Half((ushort)(value >> 16));
        }

        internal void Text(string value)
        {
            foreach (char c in value) Half(c);
            Half(0);
        }

        internal byte[] ToArray() => [.. _bytes];

        private void Half(ushort value)
        {
            _bytes.Add((byte)value);
            _bytes.Add((byte)(value >> 8));
        }

        private void Align()
        {
            while (_bytes.Count % 4 != 0) _bytes.Add(0);
        }
    }
}
