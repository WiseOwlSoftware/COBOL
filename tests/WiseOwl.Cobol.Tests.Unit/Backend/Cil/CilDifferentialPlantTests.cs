// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>The writer defects a plant simulates, each one a mistake a real writer can make silently.</summary>
public enum WriterPlant
{
    /// <summary>No defect: the double writes exactly what its inner writer wrote.</summary>
    None,
    /// <summary>A max stack one greater than the seam's (a library that recomputes its own).</summary>
    MaxStackOffByOne,
    /// <summary>An instruction's operand changed (an <c>ldc.i4.s 100</c> written as 101).</summary>
    OperandChanged,
    /// <summary>A short branch's displacement one short, so it lands on the instruction before its target.</summary>
    BranchDisplacementOffByOne,
    /// <summary>The first two exception clauses written in the other order (inner after outer).</summary>
    ClausesSwapped,
    /// <summary>An attribute's enum argument changed (a byte enumeration's value).</summary>
    AttributeValueChanged,
    /// <summary>A sequence point moved to the next line in the PDB.</summary>
    SequencePointMoved,
}

/// <summary>
/// A TEST DOUBLE OF A WRITER WITH ONE PLANTED DEFECT (kb/Work PB6834 package P3): it writes with a real writer and then
/// corrupts the bytes the way a writer defect would, so the planted bug lives here and never in a writer. Each plant
/// locates its site by reading the written image with System.Reflection.Metadata (a method by name, a blob by its
/// handle), so it hits the same datum whichever writer laid the image out.
/// </summary>
internal sealed class PlantedWriter(IIlWriter inner, WriterPlant plant) : IIlWriter
{
    public void Write(IlFinishedModule module, Stream pe, Stream? pdb)
    {
        using var innerPe = new MemoryStream();
        using var innerPdb = new MemoryStream();
        inner.Write(module, innerPe, pdb is null ? null : innerPdb);
        byte[] peBytes = innerPe.ToArray(), pdbBytes = innerPdb.ToArray();
        switch (plant)
        {
            case WriterPlant.None: break;
            case WriterPlant.MaxStackOffByOne: PatchMaxStack(peBytes, "Run"); break;
            case WriterPlant.OperandChanged: PatchCode(peBytes, "Constants", [0x1F, 100], 1, 101); break;
            case WriterPlant.BranchDisplacementOffByOne: PatchBranch(peBytes, "Over127"); break;
            case WriterPlant.ClausesSwapped: SwapFirstClauses(peBytes, "Run"); break;
            case WriterPlant.AttributeValueChanged: PatchLastAssemblyAttributeByte(peBytes, "MarkAttribute"); break;
            case WriterPlant.SequencePointMoved: PatchFirstSequencePointLine(pdbBytes, peBytes, "Main"); break;
        }
        pe.Write(peBytes);
        pdb?.Write(pdbBytes);
    }

    /// <summary>The file offset of the body of the method named <paramref name="name"/>, and its header's size.</summary>
    private static (int Offset, int HeaderSize, bool Fat) Body(byte[] image, string name)
    {
        using var reader = new PEReader(ImmutableArray.Create(image));
        MetadataReader md = reader.GetMetadataReader();
        MethodDefinition method = md.MethodDefinitions.Select(md.GetMethodDefinition).Single(m => md.GetString(m.Name) == name);
        int rva = method.RelativeVirtualAddress;
        SectionHeader section = reader.PEHeaders.SectionHeaders.Single(s => rva >= s.VirtualAddress && rva < s.VirtualAddress + s.VirtualSize);
        int offset = rva - section.VirtualAddress + section.PointerToRawData;
        bool fat = (image[offset] & 0x3) == 0x3;   // ECMA-335 II.25.4.1: CorILMethod_FatFormat
        return (offset, fat ? 12 : 1, fat);
    }

    private static void PatchMaxStack(byte[] image, string method)
    {
        var (offset, _, fat) = Body(image, method);
        if (!fat) throw new InvalidOperationException($"{method} has a tiny header, whose max stack is fixed at 8");
        ushort maxStack = BitConverter.ToUInt16(image, offset + 2);   // II.25.4.3: MaxStack follows Flags and Size
        BitConverter.TryWriteBytes(image.AsSpan(offset + 2), (ushort)(maxStack + 1));
    }

    private static void PatchCode(byte[] image, string method, byte[] pattern, int at, byte value)
    {
        var (offset, header, _) = Body(image, method);
        int found = image.AsSpan(offset + header).IndexOf(pattern);
        if (found < 0) throw new InvalidOperationException($"{method} holds no {Convert.ToHexString(pattern)}");
        image[offset + header + found + at] = value;
    }

    /// <summary>The first short branch in <paramref name="method"/> (<c>br.s</c> through <c>blt.un.s</c>, II.25 opcodes 0x2B-0x37).</summary>
    private static void PatchBranch(byte[] image, string method)
    {
        var (offset, header, _) = Body(image, method);
        // Over127 starts ldarg.0 (0x02), brtrue.s (0x2D): the displacement is the third byte of the code.
        if (image[offset + header] != 0x02 || image[offset + header + 1] != 0x2D)
            throw new InvalidOperationException($"{method} does not start ldarg.0, brtrue.s");
        image[offset + header + 2]--;
    }

    /// <summary>Swap the first two clauses of the method's exception-handling section (II.25.4.5, II.25.4.6).</summary>
    private static void SwapFirstClauses(byte[] image, string method)
    {
        var (offset, header, fat) = Body(image, method);
        if (!fat) throw new InvalidOperationException($"{method} has no exception section");
        int codeSize = BitConverter.ToInt32(image, offset + 4);
        int section = (offset + header + codeSize + 3) & ~3;
        bool fatSection = (image[section] & 0x40) != 0;
        int clauseSize = fatSection ? 24 : 12;
        Span<byte> first = image.AsSpan(section + 4, clauseSize), second = image.AsSpan(section + 4 + clauseSize, clauseSize);
        byte[] held = first.ToArray();
        second.CopyTo(first);
        held.CopyTo(second);
    }

    private static void PatchLastAssemblyAttributeByte(byte[] image, string attributeType)
    {
        using var reader = new PEReader(ImmutableArray.Create(image));
        MetadataReader md = reader.GetMetadataReader();
        CustomAttribute attribute = md.GetAssemblyDefinition().GetCustomAttributes().Select(md.GetCustomAttribute)
            .Single(a => a.Constructor.Kind == HandleKind.MethodDefinition
                && md.GetString(md.GetTypeDefinition(md.GetMethodDefinition((MethodDefinitionHandle)a.Constructor).GetDeclaringType()).Name) == attributeType);
        BlobReader blob = md.GetBlobReader(attribute.Value);
        int at = reader.PEHeaders.MetadataStartOffset + BlobStart(md, attribute.Value) + blob.Length - 1;
        image[at]++;   // the last named argument is Rules, a one-byte enumeration
    }

    /// <summary>The first non-hidden sequence point's start line is a compressed integer (II.23.2, Portable PDB
    /// "Sequence Points Blob"): add one to it where it is a one-byte value under 0x7F. The method is found by name in the
    /// image (a MethodDebugInformation row is its MethodDef's row) and must begin with a visible point.</summary>
    private static void PatchFirstSequencePointLine(byte[] pdb, byte[] image, string method)
    {
        using var reader = new PEReader(ImmutableArray.Create(image));
        MetadataReader md = reader.GetMetadataReader();
        MethodDefinitionHandle target = md.MethodDefinitions.Single(h => md.GetString(md.GetMethodDefinition(h).Name) == method);
        using MetadataReaderProvider provider = MetadataReaderProvider.FromPortablePdbImage(ImmutableArray.Create(pdb));
        MetadataReader p = provider.GetMetadataReader();
        MethodDebugInformation info = p.GetMethodDebugInformation(target);
        BlobReader blob = p.GetBlobReader(info.SequencePointsBlob);
        blob.ReadCompressedInteger();                                   // LocalSignature
        if (info.Document.IsNil) blob.ReadCompressedInteger();          // InitialDocument
        blob.ReadCompressedInteger();                                   // IL offset
        int deltaLines = blob.ReadCompressedInteger();
        if (deltaLines == 0) blob.ReadCompressedInteger(); else blob.ReadCompressedSignedInteger();   // ΔColumns
        int at = BlobStart(p, info.SequencePointsBlob) + blob.Offset;  // the start line
        if (pdb[at] >= 0x7F) throw new InvalidOperationException("the first point's start line is not a one-byte value under 0x7F");
        pdb[at]++;
    }

    /// <summary>The offset, within the metadata, of the first byte of <paramref name="handle"/>'s blob (past its length prefix).</summary>
    private static int BlobStart(MetadataReader md, BlobHandle handle)
    {
        int length = md.GetBlobReader(handle).Length;
        int prefix = length < 0x80 ? 1 : length < 0x4000 ? 2 : 4;
        return md.GetHeapMetadataOffset(HeapIndex.Blob) + MetadataTokens.GetHeapOffset(handle) + prefix;
    }
}

/// <summary>
/// THE DIFFERENTIAL CATCHES A WRITER BUG (kb/Work PB6834 package P3): each planted defect, put into a test double
/// (<see cref="PlantedWriter"/>) and never into a writer, makes the double's decoded view differ from the honest
/// writer's at the datum planted. The unplanted double agrees, so a difference is the plant's and not noise.
/// </summary>
public sealed class CilDifferentialPlantTests
{
    public static TheoryData<string, WriterPlant, string, string> Plants
    {
        get
        {
            var data = new TheoryData<string, WriterPlant, string, string>();
            foreach (string writer in (string[])["srm", "cecil"])
            {
                data.Add(writer, WriterPlant.MaxStackOffByOne, "Exceptions", "maxstack=");
                data.Add(writer, WriterPlant.OperandChanged, "Branches", "ldc.i4.s 101");
                data.Add(writer, WriterPlant.BranchDisplacementOffByOne, "Branches", "IL_0001 brtrue.s");
                data.Add(writer, WriterPlant.ClausesSwapped, "Exceptions", "clause ");
                data.Add(writer, WriterPlant.AttributeValueChanged, "Attributes", "named Field Rules = ");
                data.Add(writer, WriterPlant.SequencePointMoved, "Debug", "point #0 fixtures/debug.cob (2,8)-");
            }
            return data;
        }
    }

    /// <summary>The planted defect shows in the decoded view, on a line that names the datum planted.</summary>
    [Theory]
    [MemberData(nameof(Plants))]
    public void APlantedWriterBug_IsCaught(string writer, WriterPlant plant, string fixture, string expectedLine)
    {
        IlModule module = IlFixtures.Named(fixture).Build();
        string honest = Emitted.Write(Writers.Of(writer), module).View;
        string planted = Emitted.Write(new PlantedWriter(Writers.Of(writer), plant), module).View;
        Assert.NotEqual(honest, planted);
        string difference = IlDecodedView.Difference(honest, planted);
        Assert.True(difference.Split('\n').Any(l => l.StartsWith("  + ", StringComparison.Ordinal) && l.Contains(expectedLine, StringComparison.Ordinal)),
            $"{plant} on {writer}: no changed line names '{expectedLine}'\n{difference}");
    }

    /// <summary>The double with no plant writes what its writer wrote: the views are equal.</summary>
    [Theory]
    [MemberData(nameof(WriterNames))]
    public void TheUnplantedDouble_Agrees(string writer)
    {
        foreach (IlFixture fixture in IlFixtures.All)
        {
            IlModule module = fixture.Build();
            Assert.Equal(Emitted.Write(Writers.Of(writer), module).View, Emitted.Write(new PlantedWriter(Writers.Of(writer), WriterPlant.None), module).View);
        }
    }

    public static TheoryData<string> WriterNames => Writers.Names;
}
