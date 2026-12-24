// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

/// <summary>Which boundary items of a published method cross as CHARACTERS (a <c>string</c>), read from the CLR method's own
/// signature (DESIGN-external-repository §10.1). The storage form of a returning item or of a PROPERTY clause's subject can depend on
/// what its own class does with it (an INSPECT of it, a REDEFINES over it), so no description tells it. It is a fact of the ASSEMBLY and no part of the signature ISO §2023:8.13 records, so it stands beside the
/// <see cref="Model.MethodRecord"/> and never in it: two builds that differ in it have one signature.</summary>
/// <param name="Returning">The return value is a <c>string</c>.</param>
/// <param name="Formals">For each formal by position, its carrier is a <c>ManagedPointer&lt;string&gt;</c>.</param>
internal sealed record MethodCrossing(bool Returning, ImmutableArray<bool> Formals)
{
    /// <summary>The CLR parameters one formal takes: its carrier, its area and its omitted flag (<c>OoSignatureNodes.Parameters</c>).</summary>
    private const int ParametersPerFormal = 3;

    /// <summary>The crossing of <paramref name="method"/>, which has <paramref name="formals"/> formal parameters.</summary>
    public static MethodCrossing Of(MethodDefinition method, int formals)
    {
        var signature = method.DecodeSignature(CharacterTypes.Instance, null);
        return new MethodCrossing(signature.ReturnType, [.. Enumerable.Range(0, formals)
            .Select(i => i * ParametersPerFormal < signature.ParameterTypes.Length && signature.ParameterTypes[i * ParametersPerFormal])]);
    }

    /// <summary>Decodes a type to one question: is it <c>string</c>, or a generic type over <c>string</c> alone (a formal's
    /// <c>ManagedPointer&lt;string&gt;</c>)?</summary>
    private sealed class CharacterTypes : ISignatureTypeProvider<bool, object?>
    {
        public static readonly CharacterTypes Instance = new();

        public bool GetPrimitiveType(PrimitiveTypeCode typeCode) => typeCode is PrimitiveTypeCode.String;
        public bool GetGenericInstantiation(bool genericType, ImmutableArray<bool> typeArguments) => typeArguments is [true];
        public bool GetModifiedType(bool modifier, bool unmodifiedType, bool isRequired) => unmodifiedType;
        public bool GetArrayType(bool elementType, ArrayShape shape) => false;
        public bool GetSZArrayType(bool elementType) => false;
        public bool GetByReferenceType(bool elementType) => false;
        public bool GetPointerType(bool elementType) => false;
        public bool GetPinnedType(bool elementType) => false;
        public bool GetFunctionPointerType(MethodSignature<bool> signature) => false;
        public bool GetGenericMethodParameter(object? genericContext, int index) => false;
        public bool GetGenericTypeParameter(object? genericContext, int index) => false;
        public bool GetTypeFromDefinition(MetadataReader reader, TypeDefinitionHandle handle, byte rawTypeKind) => false;
        public bool GetTypeFromReference(MetadataReader reader, TypeReferenceHandle handle, byte rawTypeKind) => false;
        public bool GetTypeFromSpecification(MetadataReader reader, object? genericContext, TypeSpecificationHandle handle, byte rawTypeKind) => false;
    }
}
