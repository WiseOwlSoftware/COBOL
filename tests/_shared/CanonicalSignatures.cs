// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// THE CANONICAL SIGNATURE TEXT, READ FROM METADATA (kb/Work PB6850, drift test D3). The runtime-member catalogue
/// (<c>RuntimeMembers</c>) keys each member by one text, written from a compiled symbol by the source generator
/// (<c>CatalogSignature</c>) and read into the seam's references by <c>SignatureReader</c>. This is the third writer of that
/// grammar: it reads a built assembly's MemberRef (what a generated program calls) or a reference assembly's definition
/// (what the catalogue names) with <see cref="System.Reflection.Metadata"/>, so the drift test compares text with text.
/// <para>A MemberRef's parent is a TypeRef, which does not say whether the type is a value type, and a field reference does
/// not say whether the field is static; <see cref="Normalize"/> drops both facts from a key before two keys are compared.</para>
/// </summary>
internal static class CanonicalSignatures
{
    /// <summary>The key of the member reference <paramref name="handle"/> of <paramref name="md"/>, or null when its parent is
    /// not a named type (an array's or a pointer's member, a global method).</summary>
    public static string? MemberRef(MetadataReader md, MemberReferenceHandle handle)
    {
        MemberReference member = md.GetMemberReference(handle);
        string? declaring = member.Parent.Kind switch
        {
            HandleKind.TypeReference => Named(md, (TypeReferenceHandle)member.Parent),
            HandleKind.TypeSpecification => GenericDefinition(md, (TypeSpecificationHandle)member.Parent),
            _ => null,
        };
        return declaring is null ? null : Member(md, declaring, md.GetString(member.Name), member.Signature);
    }

    /// <summary>The key of the method definition <paramref name="handle"/> of <paramref name="md"/> (a reference assembly's).</summary>
    public static string Method(MetadataReader md, TypeDefinitionHandle type, MethodDefinitionHandle handle)
    {
        MethodDefinition method = md.GetMethodDefinition(handle);
        return Member(md, Named(md, type), md.GetString(method.Name), method.Signature);
    }

    /// <summary>The key of the field definition <paramref name="handle"/> of <paramref name="md"/>.</summary>
    public static string Field(MetadataReader md, TypeDefinitionHandle type, FieldDefinitionHandle handle)
    {
        FieldDefinition field = md.GetFieldDefinition(handle);
        return Member(md, Named(md, type), md.GetString(field.Name), field.Signature);
    }

    private static string Member(MetadataReader md, string declaring, string name, BlobHandle signature)
    {
        BlobReader reader = md.GetBlobReader(signature);
        var decoder = new SignatureDecoder<string, object?>(Text.Instance, md, null);
        if (md.GetBlobReader(signature).ReadSignatureHeader().Kind == SignatureKind.Field)
            return $"field {declaring}::{name}:{decoder.DecodeFieldSignature(ref reader)}";
        MethodSignature<string> s = decoder.DecodeMethodSignature(ref reader);
        return $"{(s.Header.IsInstance ? "instance" : "static")} {declaring}::{name}{(s.GenericParameterCount > 0 ? "`" + s.GenericParameterCount : "")}"
            + $"({string.Join(",", s.ParameterTypes)}){s.ReturnType}";
    }

    /// <summary>A key with the facts a member reference cannot state removed: the declaring type's value-type marker and the
    /// enclosing types' (<c>Ns.~Outer+Inner</c>), and a field's static or instance word.</summary>
    public static string Normalize(string key)
    {
        int declaringEnd = key.IndexOf("::", StringComparison.Ordinal);
        if (declaringEnd < 0) return key;
        string head = key[..declaringEnd], rest = key[declaringEnd..];
        foreach (string word in new[] { "field static ", "field instance " })
            if (head.StartsWith(word, StringComparison.Ordinal)) head = "field " + head[word.Length..];
        int space = head.LastIndexOf(' ');
        head = head[..(space + 1)] + head[(space + 1)..].Replace("~", "", StringComparison.Ordinal);
        return Enclosing.Replace(head + rest, "");
    }

    private static readonly Regex Enclosing = new(@"(?<=[.\]])~", RegexOptions.CultureInvariant);

    private static string Named(MetadataReader md, TypeReferenceHandle handle)
    {
        TypeReference type = md.GetTypeReference(handle);
        return type.ResolutionScope.Kind switch
        {
            HandleKind.TypeReference => Named(md, (TypeReferenceHandle)type.ResolutionScope) + "+" + md.GetString(type.Name),
            HandleKind.AssemblyReference => $"[{md.GetString(md.GetAssemblyReference((AssemblyReferenceHandle)type.ResolutionScope).Name)}]{Dotted(md, type.Namespace)}{md.GetString(type.Name)}",
            _ => throw new InvalidOperationException($"the type reference {md.GetString(type.Name)} has a {type.ResolutionScope.Kind} scope"),
        };
    }

    private static string Named(MetadataReader md, TypeDefinitionHandle handle)
    {
        string assembly = md.GetString(md.GetAssemblyDefinition().Name);
        return $"[{assembly}]" + Path(md, handle);
    }

    private static string Path(MetadataReader md, TypeDefinitionHandle handle)
    {
        TypeDefinition type = md.GetTypeDefinition(handle);
        if (type.GetDeclaringType() is { IsNil: false } outer) return Path(md, outer) + "+" + md.GetString(type.Name);
        return Dotted(md, type.Namespace) + md.GetString(type.Name);
    }

    private static string Dotted(MetadataReader md, StringHandle ns) => md.GetString(ns) is { Length: > 0 } text ? text + "." : "";

    private static string? GenericDefinition(MetadataReader md, TypeSpecificationHandle handle)
    {
        BlobReader blob = md.GetBlobReader(md.GetTypeSpecification(handle).Signature);
        if (blob.ReadSignatureTypeCode() != SignatureTypeCode.GenericTypeInstance) return null;
        blob.ReadCompressedInteger();   // CLASS or VALUETYPE
        EntityHandle definition = blob.ReadTypeHandle();
        return definition.Kind == HandleKind.TypeReference ? Named(md, (TypeReferenceHandle)definition) : null;
    }

    /// <summary>The signature-type provider that writes types in the canonical grammar.</summary>
    private sealed class Text : ISignatureTypeProvider<string, object?>
    {
        public static readonly Text Instance = new();

        public string GetPrimitiveType(PrimitiveTypeCode typeCode) => typeCode switch
        {
            PrimitiveTypeCode.Void => "void",
            PrimitiveTypeCode.Boolean => "bool",
            PrimitiveTypeCode.Char => "char",
            PrimitiveTypeCode.SByte => "i1",
            PrimitiveTypeCode.Byte => "u1",
            PrimitiveTypeCode.Int16 => "i2",
            PrimitiveTypeCode.UInt16 => "u2",
            PrimitiveTypeCode.Int32 => "i4",
            PrimitiveTypeCode.UInt32 => "u4",
            PrimitiveTypeCode.Int64 => "i8",
            PrimitiveTypeCode.UInt64 => "u8",
            PrimitiveTypeCode.Single => "r4",
            PrimitiveTypeCode.Double => "r8",
            PrimitiveTypeCode.String => "string",
            PrimitiveTypeCode.Object => "object",
            PrimitiveTypeCode.IntPtr => "i",
            PrimitiveTypeCode.UIntPtr => "u",
            _ => throw new InvalidOperationException($"the catalogue states no {typeCode}"),
        };

        public string GetTypeFromDefinition(MetadataReader reader, TypeDefinitionHandle handle, byte rawTypeKind) =>
            (rawTypeKind == 0x11 ? "~" : "") + Named(reader, handle);

        public string GetTypeFromReference(MetadataReader reader, TypeReferenceHandle handle, byte rawTypeKind) =>
            (rawTypeKind == 0x11 ? "~" : "") + Named(reader, handle);

        public string GetTypeFromSpecification(MetadataReader reader, object? genericContext, TypeSpecificationHandle handle, byte rawTypeKind) =>
            reader.GetTypeSpecification(handle).DecodeSignature(this, genericContext);

        public string GetSZArrayType(string elementType) => elementType + "[]";

        public string GetArrayType(string elementType, ArrayShape shape) => throw new InvalidOperationException("the catalogue states no multi-dimensional array");

        public string GetByReferenceType(string elementType) => elementType + "&";

        public string GetPointerType(string elementType) => throw new InvalidOperationException("the catalogue states no pointer");

        public string GetPinnedType(string elementType) => throw new InvalidOperationException("the catalogue states no pinned local");

        public string GetGenericInstantiation(string genericType, ImmutableArray<string> typeArguments) => $"{genericType}<{string.Join(",", typeArguments)}>";

        public string GetGenericTypeParameter(object? genericContext, int index) => "!" + index;

        public string GetGenericMethodParameter(object? genericContext, int index) => "!!" + index;

        public string GetFunctionPointerType(MethodSignature<string> signature) => throw new InvalidOperationException("the catalogue states no function pointer");

        public string GetModifiedType(string modifier, string unmodifiedType, bool isRequired) => $"{unmodifiedType} {(isRequired ? "modreq" : "modopt")}({modifier})";
    }
}
