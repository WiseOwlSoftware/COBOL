// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Metadata;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// THE PUBLIC METADATA SURFACE OF AN IMAGE (the plan's D5, section 4.5 item 5; kb/Work PB6834, PB6861): read from the metadata alone, by no writer, so the C# back end's image
/// and each CIL writer's compare as lines. Every public or protected type, method, field, property and event, each with its NULLABILITY DECODED PER MEMBER (item 5: "not as
/// attribute rows"): the member's own <c>NullableAttribute</c>, else the nearest <c>NullableContextAttribute</c> of the method and its enclosing types, so two images that state
/// one annotation through different attribute placements read equal, and an image that drops <c>[Nullable(2)]</c> from a member reads different. Shared by
/// <c>CilMetadataSurfaceTests</c> and the architecture oracle's CIL census.
/// </summary>
internal static class CilSurface
{
    private const string NullableAttribute = "System.Runtime.CompilerServices.NullableAttribute";
    private const string NullableContextAttribute = "System.Runtime.CompilerServices.NullableContextAttribute";

    /// <summary>The public surface of the assembly at <paramref name="path"/>, one line per public type and per public member of it, sorted: a type's line names its kind
    /// facts (abstract, sealed, interface, value type) and base; a method's its name, facts, signature and the nullability of its return and each parameter; a field's,
    /// a property's and an event's their name, type and nullability.</summary>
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
            lines.Add($"type {typeName} [{type.Attributes & Shape}] : {TypeName(md, type.BaseType)}");
            byte typeContext = Context(md, h);
            foreach (MethodDefinitionHandle m in type.GetMethods())
            {
                MethodDefinition method = md.GetMethodDefinition(m);
                if (!Visible(method.Attributes)) continue;
                const MethodAttributes Facts = MethodAttributes.MemberAccessMask | MethodAttributes.Static | MethodAttributes.Virtual | MethodAttributes.Abstract;
                lines.Add($"  {typeName}::{md.GetString(method.Name)} [{method.Attributes & Facts}] {CilMetadata.MethodSignature(md, method.Signature)}"
                          + $" nullable {MethodNullability(md, method, typeContext)}");
            }
            foreach (FieldDefinitionHandle f in type.GetFields())
            {
                FieldDefinition field = md.GetFieldDefinition(f);
                if ((field.Attributes & FieldAttributes.FieldAccessMask) is not (FieldAttributes.Public or FieldAttributes.Family or FieldAttributes.FamORAssem)) continue;
                lines.Add($"  {typeName}::{md.GetString(field.Name)} field {CilMetadata.FieldSignature(md, field.Signature)} nullable {Flags(Nullable(md, field.GetCustomAttributes()), typeContext)}");
            }
            foreach (PropertyDefinitionHandle p in type.GetProperties())
            {
                PropertyDefinition property = md.GetPropertyDefinition(p);
                PropertyAccessors accessors = property.GetAccessors();
                if (!Visible(md, accessors.Getter) && !Visible(md, accessors.Setter)) continue;
                lines.Add($"  {typeName}::{md.GetString(property.Name)} property {CilMetadata.MethodSignature(md, property.Signature)}"
                          + $" nullable {Flags(Nullable(md, property.GetCustomAttributes()), typeContext)}");
            }
            foreach (EventDefinitionHandle e in type.GetEvents())
            {
                EventDefinition @event = md.GetEventDefinition(e);
                EventAccessors accessors = @event.GetAccessors();
                if (!Visible(md, accessors.Adder) && !Visible(md, accessors.Remover)) continue;
                lines.Add($"  {typeName}::{md.GetString(@event.Name)} event {TypeName(md, @event.Type)} nullable {Flags(Nullable(md, @event.GetCustomAttributes()), typeContext)}");
            }
        }
        lines.Sort(StringComparer.Ordinal);
        return lines;
    }

    /// <summary>Every <c>NullableContextAttribute</c> and <c>NullableAttribute</c> row of the assembly at <paramref name="path"/> as it stands, one line each, sorted: the owner
    /// (a type, one of its interfaces, a member, a parameter or a return value, public or not) and the attribute's bytes. A closure's own members, which a compiler names between
    /// <c>&lt;</c> and <c>&gt;</c> and no source can name, are left out: each back end makes its closures its own way. So is a constant's field, which an IL image has no row for.</summary>
    public static IReadOnlyList<string> NullableRows(string path)
    {
        using var assembly = new CilMetadata(path);
        MetadataReader md = assembly.Reader;
        var lines = new List<string>();
        void Rows(string owner, CustomAttributeHandleCollection attributes)
        {
            if (NullableByte(md, attributes, NullableContextAttribute) is { } context) lines.Add($"{owner} context {context}");
            if (Nullable(md, attributes) is { } own) lines.Add($"{owner} nullable [{string.Join(",", own)}]");
        }
        static bool Named(string name) => !name.StartsWith('<') || name.EndsWith("k__BackingField", StringComparison.Ordinal);
        foreach (TypeDefinitionHandle h in md.TypeDefinitions)
        {
            TypeDefinition type = md.GetTypeDefinition(h);
            string typeName = CilMetadata.FullName(md, h);
            if (typeName.Contains('<', StringComparison.Ordinal)) continue;
            Rows(typeName, type.GetCustomAttributes());
            foreach (InterfaceImplementationHandle i in type.GetInterfaceImplementations())
            {
                InterfaceImplementation face = md.GetInterfaceImplementation(i);
                Rows($"{typeName} : {TypeName(md, face.Interface)}", face.GetCustomAttributes());
            }
            foreach (FieldDefinitionHandle f in type.GetFields())
                if (md.GetFieldDefinition(f) is var field && Named(md.GetString(field.Name)) && !field.Attributes.HasFlag(FieldAttributes.Literal)) Rows($"{typeName}::{md.GetString(field.Name)}", field.GetCustomAttributes());
            foreach (PropertyDefinitionHandle p in type.GetProperties())
                if (md.GetPropertyDefinition(p) is var property) Rows($"{typeName}::{md.GetString(property.Name)} property", property.GetCustomAttributes());
            foreach (MethodDefinitionHandle m in type.GetMethods())
            {
                MethodDefinition method = md.GetMethodDefinition(m);
                if (!Named(md.GetString(method.Name))) continue;
                string methodName = $"{typeName}::{md.GetString(method.Name)}{CilMetadata.MethodSignature(md, method.Signature)}";
                Rows(methodName, method.GetCustomAttributes());
                foreach (ParameterHandle ph in method.GetParameters())
                    if (md.GetParameter(ph) is var parameter) Rows($"{methodName} #{parameter.SequenceNumber}", parameter.GetCustomAttributes());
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

    private static bool Visible(MethodAttributes attributes) =>
        (attributes & MethodAttributes.MemberAccessMask) is MethodAttributes.Public or MethodAttributes.Family or MethodAttributes.FamORAssem;

    private static bool Visible(MetadataReader md, MethodDefinitionHandle accessor) => !accessor.IsNil && Visible(md.GetMethodDefinition(accessor).Attributes);

    /// <summary>A method's nullability, decoded: <c>return</c> and each parameter in order, each the flags of its own <c>NullableAttribute</c> or the method's context
    /// (its own <c>NullableContextAttribute</c>, else its type's).</summary>
    private static string MethodNullability(MetadataReader md, MethodDefinition method, byte typeContext)
    {
        byte context = NullableByte(md, method.GetCustomAttributes(), NullableContextAttribute) ?? typeContext;
        string returns = Flags(null, context);
        var parameters = new SortedDictionary<int, string>();
        foreach (ParameterHandle ph in method.GetParameters())
        {
            Parameter parameter = md.GetParameter(ph);
            string flags = Flags(Nullable(md, parameter.GetCustomAttributes()), context);
            if (parameter.SequenceNumber == 0) returns = flags;
            else parameters[parameter.SequenceNumber] = flags;
        }
        return $"return {returns} ({string.Join(", ", parameters.Select(p => $"{p.Key}:{p.Value}"))})";
    }

    /// <summary>The nearest <c>NullableContextAttribute</c> of a type and its enclosing types; 0 (oblivious) when none states one.</summary>
    private static byte Context(MetadataReader md, TypeDefinitionHandle handle)
    {
        for (TypeDefinitionHandle h = handle; !h.IsNil; h = md.GetTypeDefinition(h).GetDeclaringType())
            if (NullableByte(md, md.GetTypeDefinition(h).GetCustomAttributes(), NullableContextAttribute) is { } context)
                return context;
        return 0;
    }

    /// <summary>A member's flags: its own <c>NullableAttribute</c>'s bytes, else the context's one byte (0 oblivious, 1 not annotated, 2 annotated).</summary>
    private static string Flags(byte[]? own, byte context) => own is null ? $"[{context}]" : $"[{string.Join(",", own)}]";

    /// <summary>The bytes of the <c>NullableAttribute</c> among <paramref name="attributes"/>: its one byte, or its byte array; null when there is none.</summary>
    private static byte[]? Nullable(MetadataReader md, CustomAttributeHandleCollection attributes)
    {
        foreach (CustomAttributeHandle h in attributes)
        {
            CustomAttribute attribute = md.GetCustomAttribute(h);
            if (AttributeType(md, attribute) != NullableAttribute) continue;
            BlobReader blob = md.GetBlobReader(attribute.Value);
            blob.ReadUInt16();   // the prolog, 0x0001
            // NullableAttribute(byte) or NullableAttribute(byte[]): the one-byte form's blob is the prolog, the byte and the named-argument count (5 bytes).
            if (blob.Length == 5) return [blob.ReadByte()];
            int count = blob.ReadInt32();
            var bytes = new byte[Math.Max(count, 0)];
            for (int i = 0; i < bytes.Length; i++) bytes[i] = blob.ReadByte();
            return bytes;
        }
        return null;
    }

    /// <summary>The one byte of the attribute named <paramref name="name"/> among <paramref name="attributes"/> (a <c>NullableContextAttribute</c>); null when there is none.</summary>
    private static byte? NullableByte(MetadataReader md, CustomAttributeHandleCollection attributes, string name)
    {
        foreach (CustomAttributeHandle h in attributes)
        {
            CustomAttribute attribute = md.GetCustomAttribute(h);
            if (AttributeType(md, attribute) != name) continue;
            BlobReader blob = md.GetBlobReader(attribute.Value);
            blob.ReadUInt16();
            return blob.ReadByte();
        }
        return null;
    }

    /// <summary>The full name of a custom attribute's type, through its constructor (a definition when the compiler embedded the attribute, else a reference).</summary>
    private static string AttributeType(MetadataReader md, CustomAttribute attribute) => attribute.Constructor.Kind switch
    {
        HandleKind.MethodDefinition => CilMetadata.FullName(md, md.GetMethodDefinition((MethodDefinitionHandle)attribute.Constructor).GetDeclaringType()),
        HandleKind.MemberReference => TypeName(md, md.GetMemberReference((MemberReferenceHandle)attribute.Constructor).Parent),
        _ => "",
    };

    /// <summary>A type by name (a type's base, an event's type, an attribute's type). A nil handle (an interface has no base) names nothing; it reads as a type definition of
    /// row 0, so it is checked first (the census met it on the first interface of the population; kb/Work PB6861).</summary>
    private static string TypeName(MetadataReader md, EntityHandle handle) => handle.IsNil ? "" : handle.Kind switch
    {
        HandleKind.TypeReference => CilMetadata.FullName(md, (TypeReferenceHandle)handle),
        HandleKind.TypeDefinition => CilMetadata.FullName(md, (TypeDefinitionHandle)handle),
        HandleKind.TypeSpecification => "a constructed type",
        _ => "",
    };
}
