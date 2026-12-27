// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Collections.Immutable;
using System.Security.Cryptography;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>How an assembly with a strong name is signed.</summary>
public enum StrongNameSigning
{
    /// <summary>With the key pair.</summary>
    Full,

    /// <summary>It has the public key and says that it is signed, without a signature (<c>--public-sign</c>).</summary>
    Public,

    /// <summary>It has the public key and room for the signature, which another tool writes later (<c>--delay-sign</c>).</summary>
    Delayed,
}

/// <summary>
/// An assembly's strong name (ECMA-335 II.6.2.1.3): the public key its identity holds, and the signature over its image. A back end writes the key into the
/// Assembly row and leaves room for the signature; this one writer signs the finished image, whichever back end wrote it.
/// </summary>
/// <param name="PublicKey">The public key as the Assembly row holds it.</param>
/// <param name="Signing">How the image is signed.</param>
/// <param name="KeyPair">The key file, when the image is signed with it.</param>
public sealed record StrongName(ImmutableArray<byte> PublicKey, StrongNameSigning Signing, ImmutableArray<byte> KeyPair)
{
    /// <summary>What stands before the key in a public key blob: the algorithms (RSA for signatures, SHA-1) and the key's length.</summary>
    private const int PublicKeyHeader = 12;

    /// <summary>The bytes of a CSP public key blob besides the modulus.</summary>
    private const int KeyHeader = 20;

    /// <summary>The bits of the shortest key: a strong name's signature has at least 128 bytes, whatever the key (.NET's own rule).</summary>
    private const int ShortestKey = 1024;

    /// <summary>The length of the signature, which is that of the key's modulus.</summary>
    public int SignatureSize => PublicKey.Length - PublicKeyHeader - KeyHeader;

    /// <summary>The strong name of the key file <paramref name="content"/>, which <c>sn -k</c> writes (a key pair) or <c>sn -p</c> (a public key, which signs
    /// nothing); null with the reason when it holds no key that can sign so.</summary>
    public static StrongName? Read(byte[] content, StrongNameSigning signing, out string? problem)
    {
        if (KeyOf(content, signing, out problem) is not { } name) return null;
        if (name.SignatureSize * 8 >= ShortestKey) return name;
        problem = $"its key has {name.SignatureSize * 8} bits, and a strong name needs {ShortestKey} or more";
        return null;
    }

    private static StrongName? KeyOf(byte[] content, StrongNameSigning signing, out string? problem)
    {
        problem = null;
        if (IsPublicKey(content))
        {
            if (signing is not StrongNameSigning.Full) return new StrongName([.. content], signing, []);
            problem = "it holds a public key alone, which signs nothing: give the key pair, --public-sign or --delay-sign";
            return null;
        }
        if (IsKeyPair(content)) try
        {
            using var rsa = new RSACryptoServiceProvider();
            rsa.ImportCspBlob(content);
            return new StrongName(PublicKeyOf(rsa.ExportCspBlob(includePrivateParameters: false)), signing, signing is StrongNameSigning.Full ? [.. content] : []);
        }
        catch (CryptographicException) { }
        problem = "it holds no strong-name key pair (sn -k writes one)";
        return null;
    }

    /// <summary>Whether <paramref name="content"/> is a public key as an Assembly row holds it: its header, and a key blob of the length the header says.</summary>
    private static bool IsPublicKey(ReadOnlySpan<byte> content) =>
        content.Length > PublicKeyHeader + KeyHeader && BinaryPrimitives.ReadUInt32LittleEndian(content[8..]) == content.Length - PublicKeyHeader
        && content[PublicKeyHeader] == 0x06 && content.Slice(PublicKeyHeader + 8, 4).SequenceEqual("RSA1"u8);

    /// <summary>Whether <paramref name="content"/> is as long as the CSP private key blob its header says it is: a modulus and an exponent of the key's
    /// length and five numbers of half of it.</summary>
    private static bool IsKeyPair(ReadOnlySpan<byte> content) =>
        content.Length > KeyHeader && content[0] == 0x07 && content.Slice(8, 4).SequenceEqual("RSA2"u8)
        && BinaryPrimitives.ReadUInt32LittleEndian(content[12..]) is var bits && content.Length >= KeyHeader + (long)bits / 16 * 9;

    private static ImmutableArray<byte> PublicKeyOf(byte[] key)
    {
        BinaryPrimitives.WriteUInt32LittleEndian(key.AsSpan(4), 0x00002400);   // CALG_RSA_SIGN
        var blob = new byte[PublicKeyHeader + key.Length];
        BinaryPrimitives.WriteUInt32LittleEndian(blob, 0x00002400);
        BinaryPrimitives.WriteUInt32LittleEndian(blob.AsSpan(4), 0x00008004);   // CALG_SHA1
        BinaryPrimitives.WriteInt32LittleEndian(blob.AsSpan(8), key.Length);
        key.CopyTo(blob, PublicKeyHeader);
        return [.. blob];
    }

    /// <summary>Sign the image, which no one changes afterwards: the signature covers all of it but the signature itself.</summary>
    internal void Sign(Stream image)
    {
        if (Signing is StrongNameSigning.Delayed) return;
        image.Position = 0;
        var bytes = new byte[image.Length];
        image.ReadExactly(bytes);
        var pe = new PortableImage(bytes);
        int cor = pe.OffsetOf(pe.DataDirectory(14));   // the CLI header (ECMA-335 II.25.3.3)
        const int flags = 16, signature = 32, strongNameSigned = 8;
        pe.Put(cor + flags, pe.Int(cor + flags) | strongNameSigned);
        if (Signing is StrongNameSigning.Full)
        {
            int at = pe.OffsetOf(cor + signature), size = pe.Int(cor + signature + 4);
            if (size != SignatureSize) throw new InvalidOperationException($"the image leaves {size} bytes for a signature of {SignatureSize}");
            using var rsa = new RSACryptoServiceProvider();
            rsa.ImportCspBlob([.. KeyPair]);
            // A strong name's signature is one over a SHA-1 hash, whatever key makes it: the format says so, and it proves identity, not integrity.
#pragma warning disable CA5350
            using var hash = IncrementalHash.CreateHash(HashAlgorithmName.SHA1);
#pragma warning restore CA5350
            // The headers without the padding after them, then every section without the signature (what sn.exe checks).
            hash.AppendData(bytes, 0, pe.SectionHeadersEnd);
            hash.AppendData(bytes, pe.HeadersSize, at - pe.HeadersSize);
            hash.AppendData(bytes, at + size, bytes.Length - at - size);
            byte[] signed = rsa.SignHash(hash.GetHashAndReset(), HashAlgorithmName.SHA1, RSASignaturePadding.Pkcs1);
            Array.Reverse(signed);   // the format has the number's low byte first
            signed.CopyTo(bytes, at);
        }
        image.Position = 0;
        image.Write(bytes);
        image.Position = 0;
    }
}
