// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using WiseOwl.Cobol.Backend.Cil.Model;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Backend.Cil.IlFixtures;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// THE ONE CUSTOM-ATTRIBUTE BLOB ENCODING (<see cref="IlAttributeBlob"/>, ECMA-335 II.23.3): its bytes are the clause's, and both writers store exactly
/// those bytes, so a value an attribute states cannot be encoded two ways.
/// </summary>
public sealed class IlAttributeBlobTests
{
    private static readonly IlPrimitiveType Void = IlPrimitiveType.Of(IlPrimitive.Void);

    /// <summary>An attribute over <c>.ctor(string[], char)</c> with the fixed arguments <c>["a", null]</c> and <c>'x'</c>, a FIELD <c>N = new int[] { 7 }</c> and a
    /// PROPERTY <c>P = "hi"</c>, byte by byte from II.23.3: the prolog 01 00; the string array untagged as its count (4 bytes, little-endian) then each SerString
    /// (a compressed length and the UTF-8 bytes; FF for null); the char as two bytes; the named count (2 bytes); FIELD 0x53, SZARRAY 0x1D and I4 0x08, the
    /// name, the array's count and element; PROPERTY 0x54, STRING 0x0E, the name and the value.</summary>
    [Fact]
    public void ABlob_IsTheBytesOfII_23_3_WithAnArrayAsAFixedAndANamedArgument()
    {
        var module = NewModule("Blob");
        var bcl = new Bcl(module);
        var ctor = module.MethodRef(bcl.Type("Fixtures", "BlobAttribute"), ".ctor",
            Instance(Void, module.ArrayOf(IlPrimitiveType.Of(IlPrimitive.String)), IlPrimitiveType.Of(IlPrimitive.Char)));
        var attribute = new IlAttribute(ctor,
            [new IlAttributeArray(Text(null), [Text("a"), Text(null)]), new IlAttributePrimitive(IlPrimitive.Char, 'x')],
            [
                new IlAttributeNamedArgument(true, "N", new IlAttributeArray(new IlAttributePrimitive(IlPrimitive.Int32, 0), [new IlAttributePrimitive(IlPrimitive.Int32, 7)])),
                new IlAttributeNamedArgument(false, "P", Text("hi")),
            ]);
        byte[] expected =
        [
            0x01, 0x00,
            0x02, 0x00, 0x00, 0x00, 0x01, (byte)'a', 0xFF,
            (byte)'x', 0x00,
            0x02, 0x00,
            0x53, 0x1D, 0x08, 0x01, (byte)'N', 0x01, 0x00, 0x00, 0x00, 0x07, 0x00, 0x00, 0x00,
            0x54, 0x0E, 0x01, (byte)'P', 0x02, (byte)'h', (byte)'i',
        ];
        Assert.Equal(expected, IlAttributeBlob.Encode(attribute));
    }

    /// <summary>The attributes fixture (string, char and enumeration arrays as fixed arguments, an enumeration array as a named field, a null and an empty array) written
    /// by each writer: every custom attribute's stored value blob, in row order, is the same bytes under srm and cecil.</summary>
    [Fact]
    public void BothWriters_StoreTheSameAttributeBlobs()
    {
        var srm = Blobs(Emitted.Write(Writers.Of("srm"), Named("Attributes").Build()).Pe);
        var cecil = Blobs(Emitted.Write(Writers.Of("cecil"), Named("Attributes").Build()).Pe);
        Assert.True(srm.Count >= 5, $"the fixture states five attributes or more; srm wrote {srm.Count}");
        Assert.Equal(srm.Select(Convert.ToHexString), cecil.Select(Convert.ToHexString));
    }

    private static IlAttributePrimitive Text(string? s) => new(IlPrimitive.String, s);

    /// <summary>Each custom attribute's value blob, ordered by its parent's token and then its bytes.</summary>
    private static List<byte[]> Blobs(byte[] pe)
    {
        using var reader = new PEReader(new MemoryStream(pe));
        MetadataReader md = reader.GetMetadataReader();
        return [.. md.CustomAttributes.Select(md.GetCustomAttribute)
            .Select(a => (Parent: MetadataTokens.GetToken(a.Parent), Value: md.GetBlobBytes(a.Value)))
            .OrderBy(a => a.Parent).ThenBy(a => Convert.ToHexString(a.Value), StringComparer.Ordinal)
            .Select(a => a.Value)];
    }
}
