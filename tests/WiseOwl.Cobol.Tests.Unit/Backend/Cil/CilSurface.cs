// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Metadata;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>THE PUBLIC METADATA SURFACE OF AN IMAGE (the plan's D5; kb/Work PB6834, PB6861): read from the metadata alone, by no writer, so the C# back end's image and each CIL
/// writer's compare as lines. Shared by <c>CilMetadataSurfaceTests</c> and the architecture oracle's CIL census.</summary>
internal static class CilSurface
{
    /// <summary>The public surface of the assembly at <paramref name="path"/>, one line per public type and per public
    /// member of it, sorted: a type's line names its kind facts (abstract, sealed, interface, value type), a member's its
    /// name and signature.</summary>
    public static IReadOnlyList<string> Of(string path)
    {
        using var assembly = new CilMetadata(path);
        MetadataReader md = assembly.Reader;
        var lines = new List<string>();
        foreach (TypeDefinitionHandle h in md.TypeDefinitions)
        {
            TypeDefinition type = md.GetTypeDefinition(h);
            if (!Visible(md, type)) continue;
            string typeName = CilMetadata.FullName(md, h);
            const TypeAttributes Shape = TypeAttributes.Abstract | TypeAttributes.Sealed | TypeAttributes.Interface | TypeAttributes.VisibilityMask;
            lines.Add($"type {typeName} [{type.Attributes & Shape}] : {BaseName(md, type.BaseType)}");
            foreach (MethodDefinitionHandle m in type.GetMethods())
            {
                MethodDefinition method = md.GetMethodDefinition(m);
                if ((method.Attributes & MethodAttributes.MemberAccessMask) is not (MethodAttributes.Public or MethodAttributes.Family or MethodAttributes.FamORAssem)) continue;
                const MethodAttributes Facts = MethodAttributes.MemberAccessMask | MethodAttributes.Static | MethodAttributes.Virtual | MethodAttributes.Abstract;
                lines.Add($"  {typeName}::{md.GetString(method.Name)} [{method.Attributes & Facts}] {CilMetadata.MethodSignature(md, method.Signature)}");
            }
            foreach (FieldDefinitionHandle f in type.GetFields())
            {
                FieldDefinition field = md.GetFieldDefinition(f);
                if ((field.Attributes & FieldAttributes.FieldAccessMask) is not (FieldAttributes.Public or FieldAttributes.Family or FieldAttributes.FamORAssem)) continue;
                lines.Add($"  {typeName}::{md.GetString(field.Name)} field {CilMetadata.FieldSignature(md, field.Signature)}");
            }
        }
        lines.Sort(StringComparer.Ordinal);
        return lines;
    }

    private static bool Visible(MetadataReader md, TypeDefinition type) => (type.Attributes & TypeAttributes.VisibilityMask) switch
    {
        TypeAttributes.Public => true,
        TypeAttributes.NestedPublic or TypeAttributes.NestedFamily or TypeAttributes.NestedFamORAssem => Visible(md, md.GetTypeDefinition(type.GetDeclaringType())),
        _ => false,
    };

    /// <summary>A type's base, by name. An interface has none: its nil handle reads as a type definition (kind 0x02, row 0), which names nothing, so it is checked first (the census met it on the
    /// first interface of the population; kb/Work PB6861).</summary>
    private static string BaseName(MetadataReader md, EntityHandle handle) => handle.IsNil ? "" : handle.Kind switch
    {
        HandleKind.TypeReference => CilMetadata.FullName(md, (TypeReferenceHandle)handle),
        HandleKind.TypeDefinition => CilMetadata.FullName(md, (TypeDefinitionHandle)handle),
        HandleKind.TypeSpecification => "a constructed type",
        _ => "",
    };
}
