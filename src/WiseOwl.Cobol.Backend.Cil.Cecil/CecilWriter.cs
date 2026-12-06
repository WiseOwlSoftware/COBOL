// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using Mono.Cecil;
using Mono.Cecil.Cil;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Cecil;

/// <summary>
/// The writer seam over Mono.Cecil's <c>ModuleDefinition</c> (kb/Work PB6834; DESIGN-backend-abstraction section 3.5).
/// <see cref="CecilModuleBuilder"/> states the finished module in Cecil's model; this class writes it and then HOLDS CECIL
/// TO THE SEAM where Cecil decides for itself:
/// <list type="bullet">
/// <item>Cecil lays out every body again on write. Each instruction's offset and each body's code size must equal the
/// seam's (<see cref="IlBody.OffsetOf"/>), or the forms the seam chose were not the forms written; that throws.</item>
/// <item>Cecil chooses each body's header form itself, from the max stack it computes (a linear walk that counts a call
/// whose return type carries a custom modifier, <c>modreq(IsExternalInit) void</c>, as pushing a value) rather than the
/// one it is given, and no option makes it take another. The seam states the form (<see cref="IlBody.TinyHeader"/>): a
/// header written in the other form throws, since the two forms differ in size and the image cannot be patched. A fat
/// header whose max stack is not the seam's (<see cref="IlBody.MaxStack"/>, the datum) is patched to it in the written
/// image.</item>
/// <item>Cecil names the PDB in the debug directory by the assembly's name with <c>.pdb</c> when the PDB stream has no
/// file path, which is <see cref="IlFinishedModule.PdbFileName"/>.</item>
/// </list>
/// The module was checked once, by <see cref="IlModule.Finish"/>. The refusals this writer keeps are Mono.Cecil's own: an
/// assembly named as a core library (its type system would read built-in types from it), an opcode it lacks, an assembly
/// it would load, and the layout and header form it decides for itself on write (above).
/// <para>The image's MVID is Cecil's deterministic one (a hash of the image before any max-stack patch), and its time
/// stamp is 0, so one module gives the same bytes on every run.</para>
/// </summary>
public sealed class CecilWriter : IIlWriter
{
    /// <inheritdoc/>
    public void Write(IlFinishedModule module, Stream pe, Stream? pdb)
    {
        ArgumentNullException.ThrowIfNull(module);
        ArgumentNullException.ThrowIfNull(pe);

        (ModuleDefinition cecil, IReadOnlyList<(IlMethodDef Seam, MethodDefinition Cecil)> bodies) = CecilModuleBuilder.Build(module);
        using var image = new MemoryStream();
        using var symbols = pdb is null ? null : new MemoryStream();
        var parameters = new WriterParameters
        {
            DeterministicMvid = true,
            Timestamp = 0,
            WriteSymbols = symbols is not null,
            SymbolStream = symbols,
            SymbolWriterProvider = symbols is null ? null : new PortablePdbWriterProvider(),
        };
        byte[] bytes;
        using (cecil)
        {
            cecil.Write(image, parameters);
            CheckLayout(bodies);
            bytes = image.ToArray();
            HoldHeaders(bytes, bodies);
        }

        pe.Write(bytes);
        if (pdb is not null) symbols!.WriteTo(pdb);
    }

    /// <summary>Hold each written body to the seam's layout.</summary>
    private static void CheckLayout(IReadOnlyList<(IlMethodDef Seam, MethodDefinition Cecil)> bodies)
    {
        foreach ((IlMethodDef seam, MethodDefinition method) in bodies)
        {
            IlBody body = seam.Body!;
            MethodBody written = method.Body;
            if (written.CodeSize != body.CodeSize)
                throw new IlModelException($"{seam}: Mono.Cecil wrote {written.CodeSize} bytes of IL and the seam laid out {body.CodeSize}");
            for (int i = 0; i < written.Instructions.Count; i++)
                if (written.Instructions[i].Offset != body.OffsetOf(i))
                    throw new IlModelException($"{seam}: Mono.Cecil wrote instruction {i} at offset {written.Instructions[i].Offset}, the seam at {body.OffsetOf(i)}");
        }
    }

    /// <summary>Hold each written body's header to the seam's form (ECMA-335 II.25.4.1: the low two bits of its first
    /// byte are 2 for tiny, 3 for fat), and write the seam's max stack into a fat header (II.25.4.3: the 16-bit MaxStack
    /// follows the flags-and-size word). Each method's RVA is read back from the image, which Cecil reads with the
    /// resolver that loads nothing.</summary>
    private static void HoldHeaders(byte[] image, IReadOnlyList<(IlMethodDef Seam, MethodDefinition Cecil)> bodies)
    {
        using var stream = new MemoryStream(image, writable: false);
        using ModuleDefinition readBack = ModuleDefinition.ReadModule(stream, new ReaderParameters(ReadingMode.Deferred)
        {
            AssemblyResolver = NoLoadAssemblyResolver.Instance,
            ReadSymbols = false,
        });
        foreach ((IlMethodDef seam, MethodDefinition method) in bodies)
        {
            IlBody body = seam.Body!;
            if (readBack.LookupToken(method.MetadataToken) is not MethodDefinition read || read.RVA == 0)
                throw new IlModelException($"{seam}: its body is not found in the written image");
            int offset = FileOffset(image, read.RVA);
            bool tiny = (image[offset] & 0x3) == 0x2;
            if (tiny != body.TinyHeader)
                throw new IlModelException($"{seam}: Mono.Cecil wrote a {(tiny ? "tiny" : "fat")} header (it computed a max stack of {method.Body.MaxStackSize}); the seam states a {(body.TinyHeader ? "tiny" : "fat")} one with a max stack of {body.MaxStack}");
            if (!tiny && BinaryPrimitives.ReadUInt16LittleEndian(image.AsSpan(offset + 2)) != body.MaxStack)
                BinaryPrimitives.WriteUInt16LittleEndian(image.AsSpan(offset + 2), checked((ushort)body.MaxStack));
        }
    }

    /// <summary>The file offset of <paramref name="rva"/>, from the PE section table (ECMA-335 II.25.2, II.25.3).</summary>
    private static int FileOffset(byte[] image, int rva)
    {
        int peHeader = BinaryPrimitives.ReadInt32LittleEndian(image.AsSpan(0x3C));
        int coff = peHeader + 4;
        int sections = BinaryPrimitives.ReadUInt16LittleEndian(image.AsSpan(coff + 2));
        int optionalSize = BinaryPrimitives.ReadUInt16LittleEndian(image.AsSpan(coff + 16));
        int table = coff + 20 + optionalSize;
        for (int s = 0; s < sections; s++)
        {
            ReadOnlySpan<byte> section = image.AsSpan(table + 40 * s, 40);
            int virtualSize = BinaryPrimitives.ReadInt32LittleEndian(section[8..]);
            int virtualAddress = BinaryPrimitives.ReadInt32LittleEndian(section[12..]);
            int rawSize = BinaryPrimitives.ReadInt32LittleEndian(section[16..]);
            int rawPointer = BinaryPrimitives.ReadInt32LittleEndian(section[20..]);
            if (rva >= virtualAddress && rva < virtualAddress + Math.Max(virtualSize, rawSize))
                return rawPointer + (rva - virtualAddress);
        }
        throw new IlModelException($"the RVA {rva:X} lies in no section of the written image");
    }
}
