// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// The metadata readings the CIL family tests make with <see cref="System.Reflection.Metadata"/>: an assembly opened from
/// its bytes, a type's name as a signature names it, and a signature decoded to text that names every type by its
/// namespace-qualified name and no assembly, so two modules that name the same member compare equal as text.
/// </summary>
internal sealed class CilMetadata : IDisposable
{
    private readonly PEReader _pe;

    /// <summary>The assembly at <paramref name="path"/>, read into memory (the file is closed before this returns).</summary>
    public CilMetadata(string path)
    {
        _pe = new PEReader(ImmutableArray.Create(File.ReadAllBytes(path)));
        Reader = _pe.GetMetadataReader();
    }

    /// <summary>The metadata.</summary>
    public MetadataReader Reader { get; }

    /// <summary>The assembly's simple name.</summary>
    public string Name => Reader.GetString(Reader.GetAssemblyDefinition().Name);

    /// <inheritdoc/>
    public void Dispose() => _pe.Dispose();

    /// <summary>The full name of a type definition, a nested type as <c>Outer+Inner</c>.</summary>
    public static string FullName(MetadataReader md, TypeDefinitionHandle handle)
    {
        TypeDefinition type = md.GetTypeDefinition(handle);
        string name = md.GetString(type.Name);
        if (type.GetDeclaringType() is { IsNil: false } outer) return FullName(md, outer) + "+" + name;
        string ns = md.GetString(type.Namespace);
        return ns.Length == 0 ? name : ns + "." + name;
    }

    /// <summary>The full name of a type reference, a nested type as <c>Outer+Inner</c>.</summary>
    public static string FullName(MetadataReader md, TypeReferenceHandle handle)
    {
        TypeReference type = md.GetTypeReference(handle);
        string name = md.GetString(type.Name);
        if (type.ResolutionScope.Kind == HandleKind.TypeReference) return FullName(md, (TypeReferenceHandle)type.ResolutionScope) + "+" + name;
        string ns = md.GetString(type.Namespace);
        return ns.Length == 0 ? name : ns + "." + name;
    }

    /// <summary>A method signature as text.</summary>
    public static string MethodSignature(MetadataReader md, BlobHandle signature)
    {
        BlobReader reader = md.GetBlobReader(signature);
        MethodSignature<string> s = new SignatureDecoder<string, object?>(Text.Instance, md, null).DecodeMethodSignature(ref reader);
        return $"{(s.Header.IsInstance ? "instance " : "")}{s.ReturnType} ({string.Join(", ", s.ParameterTypes)}){(s.GenericParameterCount > 0 ? $"`{s.GenericParameterCount}" : "")}";
    }

    /// <summary>A field signature as text.</summary>
    public static string FieldSignature(MetadataReader md, BlobHandle signature)
    {
        BlobReader reader = md.GetBlobReader(signature);
        return new SignatureDecoder<string, object?>(Text.Instance, md, null).DecodeFieldSignature(ref reader);
    }

    /// <summary>A member reference's or definition's signature as text, method or field by the blob's header.</summary>
    public static string MemberSignature(MetadataReader md, BlobHandle signature) =>
        md.GetBlobReader(signature).ReadSignatureHeader().Kind == SignatureKind.Field
            ? FieldSignature(md, signature) : MethodSignature(md, signature);

    /// <summary>The signature-type provider that writes types as text.</summary>
    private sealed class Text : ISignatureTypeProvider<string, object?>
    {
        public static readonly Text Instance = new();
        public string GetPrimitiveType(PrimitiveTypeCode typeCode) => typeCode.ToString();
        public string GetTypeFromDefinition(MetadataReader reader, TypeDefinitionHandle handle, byte rawTypeKind) => FullName(reader, handle);
        public string GetTypeFromReference(MetadataReader reader, TypeReferenceHandle handle, byte rawTypeKind) => FullName(reader, handle);
        public string GetTypeFromSpecification(MetadataReader reader, object? genericContext, TypeSpecificationHandle handle, byte rawTypeKind) =>
            reader.GetTypeSpecification(handle).DecodeSignature(this, genericContext);
        public string GetSZArrayType(string elementType) => elementType + "[]";
        public string GetArrayType(string elementType, ArrayShape shape) => elementType + "[" + new string(',', shape.Rank - 1) + "]";
        public string GetByReferenceType(string elementType) => elementType + "&";
        public string GetPointerType(string elementType) => elementType + "*";
        public string GetPinnedType(string elementType) => elementType + " pinned";
        public string GetGenericInstantiation(string genericType, ImmutableArray<string> typeArguments) => $"{genericType}<{string.Join(",", typeArguments)}>";
        public string GetGenericTypeParameter(object? genericContext, int index) => "!" + index;
        public string GetGenericMethodParameter(object? genericContext, int index) => "!!" + index;
        public string GetFunctionPointerType(MethodSignature<string> signature) => $"method {signature.ReturnType}({string.Join(",", signature.ParameterTypes)})";
        public string GetModifiedType(string modifier, string unmodifiedType, bool isRequired) => $"{unmodifiedType} {(isRequired ? "modreq" : "modopt")}({modifier})";
    }
}
