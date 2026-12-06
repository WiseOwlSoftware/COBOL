// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using Mono.Cecil;
using Mono.Cecil.Cil;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Cecil;

/// <summary>
/// The writer seam over Mono.Cecil's <c>ModuleDefinition</c> (kb/Work PB6834; DESIGN-backend-abstraction section 3.5).
/// <see cref="CecilModuleBuilder"/> states the module in Cecil's model; this class writes it and then HOLDS CECIL TO THE
/// SEAM where Cecil decides for itself:
/// <list type="bullet">
/// <item>Cecil lays out every body again on write. Each instruction's offset and each body's code size must equal the
/// seam's (<see cref="IlBody.OffsetOf"/>), or the forms the seam chose were not the forms written; that throws.</item>
/// <item>Cecil computes every max stack itself and ignores the value it is given, and its computation is a linear walk
/// that counts a call whose return type carries a custom modifier (<c>modreq(IsExternalInit) void</c>) as pushing a
/// value. The seam's <see cref="IlBody.MaxStack"/> is the datum, so a fat header whose value differs is patched to it in
/// the written image; a tiny header (which states 8) the seam's value does not allow throws.</item>
/// <item>Cecil names the PDB in the debug directory by the PDB stream's file path, or the assembly name when the stream
/// has none. The writer gives it a memory stream, so the name is <c>&lt;assembly&gt;.pdb</c> and never a path; an
/// <see cref="IlWriteOptions.PdbFileName"/> other than that throws.</item>
/// </list>
/// The module is checked first by <see cref="IlModuleValidator"/>, the one copy of what a writer may not write (the System.Reflection.Metadata
/// writer runs the same check). The refusals this writer keeps are Mono.Cecil's own: the PDB name it can state, an assembly
/// named as a core library (its type system would read built-in types from it), an opcode it lacks, an assembly it would
/// load, and the layout and max stack it decides for itself on write (above).
/// <para>The image's MVID is Cecil's deterministic one (a hash of the image before any max-stack patch), and its time stamp
/// is 0, so one module gives the same bytes on every run.</para>
/// </summary>
public sealed class CecilWriter : IIlWriter
{
    /// <inheritdoc/>
    public void Write(IlModule module, Stream pe, Stream? pdb, IlWriteOptions options)
    {
        ArgumentNullException.ThrowIfNull(pe);
        IlModuleValidator.Validate(module, pdb is not null, options);
        string expectedPdbName = module.AssemblyName + ".pdb";
        if (options.PdbFileName is { } pdbName && !string.Equals(pdbName, expectedPdbName, StringComparison.Ordinal))
            throw new IlModelException($"Mono.Cecil names the PDB {expectedPdbName} in the debug directory; the PDB file name {pdbName} cannot be stated");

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
        List<(MethodDefinition Method, int MaxStack)> patches;
        using (cecil)
        {
            cecil.Write(image, parameters);
            patches = CheckBodies(bodies);
        }
        byte[] bytes = image.ToArray();
        if (patches.Count > 0) PatchMaxStack(bytes, patches);

        pe.Write(bytes);
        if (pdb is not null) symbols!.WriteTo(pdb);
    }

    /// <summary>Hold each written body to the seam's layout; return the fat headers whose max stack is not the seam's.</summary>
    private static List<(MethodDefinition, int)> CheckBodies(IReadOnlyList<(IlMethodDef Seam, MethodDefinition Cecil)> bodies)
    {
        var patches = new List<(MethodDefinition, int)>();
        foreach ((IlMethodDef seam, MethodDefinition method) in bodies)
        {
            IlBody body = seam.Body!;
            MethodBody written = method.Body;
            if (written.CodeSize != body.CodeSize)
                throw new IlModelException($"{seam}: Mono.Cecil wrote {written.CodeSize} bytes of IL and the seam laid out {body.CodeSize}");
            for (int i = 0; i < written.Instructions.Count; i++)
                if (written.Instructions[i].Offset != body.OffsetOf(i))
                    throw new IlModelException($"{seam}: Mono.Cecil wrote instruction {i} at offset {written.Instructions[i].Offset}, the seam at {body.OffsetOf(i)}");

            // A tiny header (ECMA-335 II.25.4.2) states a max stack of 8; Cecil writes one under these conditions.
            bool tiny = written.CodeSize < 64 && !written.InitLocals && !written.HasVariables && !written.HasExceptionHandlers
                && written.MaxStackSize <= 8;
            bool seamTiny = body.CodeSize < 64 && !body.InitLocals && body.Locals.IsEmpty && body.Regions.IsEmpty && body.MaxStack <= 8;
            if (tiny)
            {
                if (body.MaxStack > 8)
                    throw new IlModelException($"{seam}: Mono.Cecil computed a max stack of {written.MaxStackSize} and wrote a tiny header; the seam states {body.MaxStack}");
                continue;
            }
            // A body the seam would give a tiny header states 8, whichever header Cecil chose.
            int stated = seamTiny ? 8 : body.MaxStack;
            if (written.MaxStackSize != stated) patches.Add((method, stated));
        }
        return patches;
    }

    /// <summary>Write each seam max stack into its fat header (ECMA-335 II.25.4.3: the 16-bit MaxStack follows the
    /// flags-and-size word). The method's RVA is read back from the image, which Cecil reads with the resolver that
    /// loads nothing.</summary>
    private static void PatchMaxStack(byte[] image, List<(MethodDefinition Method, int MaxStack)> patches)
    {
        using var stream = new MemoryStream(image, writable: false);
        using ModuleDefinition readBack = ModuleDefinition.ReadModule(stream, new ReaderParameters(ReadingMode.Deferred)
        {
            AssemblyResolver = NoLoadAssemblyResolver.Instance,
            ReadSymbols = false,
        });
        foreach ((MethodDefinition method, int maxStack) in patches)
        {
            if (readBack.LookupToken(method.MetadataToken) is not MethodDefinition read || read.RVA == 0)
                throw new IlModelException($"{method.FullName}: its body is not found in the written image");
            int offset = FileOffset(image, read.RVA);
            if ((image[offset] & 0x3) != 0x3)
                throw new IlModelException($"{method.FullName}: the body at RVA {read.RVA:X} has no fat header to patch");
            BinaryPrimitives.WriteUInt16LittleEndian(image.AsSpan(offset + 2), checked((ushort)maxStack));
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
