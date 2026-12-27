// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>
/// The types and members of a referenced assembly, as canonical signature text: what an IL back end reads of a class or
/// interface the external repository imported, so it names the type and its members by the identity their definitions state, as Roslyn reads them from the same
/// <c>BackendOptions.RepositoryReferences</c>. The text is the catalogue's grammar (<c>CatalogSignature</c> in <c>WiseOwl.Cobol.Compiler.SourceGen</c>, read by
/// <c>SignatureReader</c> in <c>WiseOwl.Cobol.Backend.Cil</c>): a type <c>[asm]Ns.Name</c>, <c>~</c> before a value type; a method
/// <c>static|instance DECLARING::name`arity(PARAMETERS)RETURN</c>; a field <c>field static|instance DECLARING::name:TYPE</c>; a custom modifier <c>T modreq([asm]Ns.Name)</c>.
/// <para>The file is read, never loaded: its bytes are decoded once and no handle on it is kept. A member whose signature the grammar cannot state (a function
/// pointer, a pinned or multi-dimensional type, a typed reference) is left out, so a tree that names one finds no member and the IL emitter says so.</para>
/// </summary>
internal sealed class ReferencedAssemblyCatalog
{
    private readonly Dictionary<(string Namespace, string Name), ReferencedType> _types;

    private ReferencedAssemblyCatalog(string assemblyName, Dictionary<(string, string), ReferencedType> types)
    {
        AssemblyName = assemblyName;
        _types = types;
    }

    /// <summary>The assembly's simple name, as its Assembly row states it.</summary>
    public string AssemblyName { get; }

    /// <summary>The top-level type <paramref name="namespace"/>.<paramref name="name"/> the assembly declares, or null when it declares none.</summary>
    public ReferencedType? Type(string @namespace, string name) => _types.GetValueOrDefault((@namespace, name));

    /// <summary>Read the assembly at <paramref name="path"/>.</summary>
    public static ReferencedAssemblyCatalog Read(string path)
    {
        using var pe = new PEReader(File.ReadAllBytes(path).ToImmutableArray());   // not a compilation input: the framework's, or the repository has named it
        MetadataReader md = pe.GetMetadataReader();
        string assembly = md.GetString(md.GetAssemblyDefinition().Name);
        var texts = new SignatureText(md, assembly);
        var types = new Dictionary<(string, string), ReferencedType>();
        foreach (TypeDefinitionHandle handle in md.TypeDefinitions)
        {
            TypeDefinition type = md.GetTypeDefinition(handle);
            if (!type.GetDeclaringType().IsNil) continue;   // a COBOL class or interface is a top-level type of its module's namespace
            string declaring = texts.Definition(handle, texts.IsValueType(handle));
            var members = ImmutableArray.CreateBuilder<ReferencedMember>();
            foreach (MethodDefinitionHandle m in type.GetMethods())
            {
                MethodDefinition method = md.GetMethodDefinition(m);
                if (texts.Method(method, declaring) is { } signature)
                    members.Add(new ReferencedMember(signature, (method.Attributes & (MethodAttributes.Virtual | MethodAttributes.Final)) == MethodAttributes.Virtual));
            }
            foreach (FieldDefinitionHandle f in type.GetFields())
                if (texts.Field(md.GetFieldDefinition(f), declaring) is { } signature) members.Add(new ReferencedMember(signature, false));
            types[(md.GetString(type.Namespace), md.GetString(type.Name))] =
                new ReferencedType(declaring, (type.Attributes & TypeAttributes.Interface) != 0, type.BaseType.IsNil ? null : texts.NameOf(type.BaseType),
                    [.. type.GetInterfaceImplementations().Select(i => texts.NameOf(md.GetInterfaceImplementation(i).Interface)).OfType<ReferencedTypeName>()], members.ToImmutable());
        }
        return new ReferencedAssemblyCatalog(assembly, types);
    }

    /// <summary>The canonical text of the types a signature of the assembly names (<see cref="ISignatureTypeProvider{TType, TGenericContext}"/>); <see cref="ReferencedTypeShapes"/>
    /// reads a referenced type's signatures with it too.</summary>
    internal sealed class SignatureText(MetadataReader md, string assembly) : ISignatureTypeProvider<string, object?>
    {
        public string? Method(MethodDefinition method, string declaring)
        {
            try
            {
                MethodSignature<string> signature = method.DecodeSignature(this, null);
                string arity = signature.GenericParameterCount > 0 ? "`" + signature.GenericParameterCount : "";
                return $"{(signature.Header.IsInstance ? "instance" : "static")} {declaring}::{md.GetString(method.Name)}{arity}({string.Join(",", signature.ParameterTypes)}){signature.ReturnType}";
            }
            catch (UnstatedSignatureException) { return null; }
        }

        public string? Field(FieldDefinition field, string declaring)
        {
            try
            {
                bool isStatic = (field.Attributes & FieldAttributes.Static) != 0;
                return $"field {(isStatic ? "static" : "instance")} {declaring}::{md.GetString(field.Name)}:{field.DecodeSignature(this, null)}";
            }
            catch (UnstatedSignatureException) { return null; }
        }

        /// <summary>The top-level type <paramref name="handle"/> names (a base class or an implemented interface), by its home; null for a nested or a constructed type.</summary>
        public ReferencedTypeName? NameOf(EntityHandle handle)
        {
            switch (handle.Kind)
            {
                case HandleKind.TypeDefinition:
                    TypeDefinition defined = md.GetTypeDefinition((TypeDefinitionHandle)handle);
                    return defined.GetDeclaringType().IsNil ? new ReferencedTypeName(assembly, md.GetString(defined.Namespace), md.GetString(defined.Name)) : null;
                case HandleKind.TypeReference:
                    TypeReference reference = md.GetTypeReference((TypeReferenceHandle)handle);
                    string scope = reference.ResolutionScope.Kind switch
                    {
                        HandleKind.AssemblyReference => md.GetString(md.GetAssemblyReference((AssemblyReferenceHandle)reference.ResolutionScope).Name),
                        HandleKind.ModuleDefinition => assembly,
                        _ => "",
                    };
                    return scope.Length == 0 ? null : new ReferencedTypeName(scope, md.GetString(reference.Namespace), md.GetString(reference.Name));
                default:
                    return null;
            }
        }

        /// <summary>Whether the type <paramref name="handle"/> defines is a value type: it extends <c>System.ValueType</c> or <c>System.Enum</c> (ECMA-335 II.13).</summary>
        public bool IsValueType(TypeDefinitionHandle handle)
        {
            EntityHandle extends = md.GetTypeDefinition(handle).BaseType;
            if (extends.Kind != HandleKind.TypeReference) return false;
            TypeReference reference = md.GetTypeReference((TypeReferenceHandle)extends);
            return md.StringComparer.Equals(reference.Namespace, "System")
                && (md.StringComparer.Equals(reference.Name, "ValueType") || md.StringComparer.Equals(reference.Name, "Enum"));
        }

        /// <summary><c>[asm]Ns.Outer+Inner</c> of a type the assembly defines, <c>~</c> before it when <paramref name="isValueType"/>. No mark is written for an enclosing type.</summary>
        public string Definition(TypeDefinitionHandle handle, bool isValueType) => (isValueType ? "~" : "") + "[" + assembly + "]" + DefinitionName(handle);

        private string DefinitionName(TypeDefinitionHandle handle)
        {
            TypeDefinition type = md.GetTypeDefinition(handle);
            TypeDefinitionHandle enclosing = type.GetDeclaringType();
            if (!enclosing.IsNil)
                return DefinitionName(enclosing) + "+" + md.GetString(type.Name);
            string ns = md.GetString(type.Namespace);
            return ns.Length == 0 ? md.GetString(type.Name) : ns + "." + md.GetString(type.Name);
        }

        private string ReferenceName(TypeReferenceHandle handle, out string scope)
        {
            TypeReference type = md.GetTypeReference(handle);
            string name = md.GetString(type.Name);
            switch (type.ResolutionScope.Kind)
            {
                case HandleKind.TypeReference:
                    return ReferenceName((TypeReferenceHandle)type.ResolutionScope, out scope) + "+" + name;
                case HandleKind.AssemblyReference:
                    scope = md.GetString(md.GetAssemblyReference((AssemblyReferenceHandle)type.ResolutionScope).Name);
                    break;
                case HandleKind.ModuleDefinition:
                    scope = assembly;
                    break;
                default:
                    throw new UnstatedSignatureException();   // a type of another module of a multi-module assembly, or an exported type: no COBOL assembly has one
            }
            string ns = md.GetString(type.Namespace);
            return ns.Length == 0 ? name : ns + "." + name;
        }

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
            _ => throw new UnstatedSignatureException(),
        };

        public string GetTypeFromDefinition(MetadataReader reader, TypeDefinitionHandle handle, byte rawTypeKind) =>
            Definition(handle, rawTypeKind == (byte)SignatureTypeKind.ValueType);

        public string GetTypeFromReference(MetadataReader reader, TypeReferenceHandle handle, byte rawTypeKind)
        {
            string name = ReferenceName(handle, out string scope);
            return (rawTypeKind == (byte)SignatureTypeKind.ValueType ? "~" : "") + "[" + scope + "]" + name;
        }

        public string GetTypeFromSpecification(MetadataReader reader, object? genericContext, TypeSpecificationHandle handle, byte rawTypeKind) =>
            reader.GetTypeSpecification(handle).DecodeSignature(this, genericContext);

        public string GetSZArrayType(string elementType) => elementType + "[]";

        public string GetByReferenceType(string elementType) => elementType + "&";

        public string GetPointerType(string elementType) => elementType + "*";

        public string GetGenericInstantiation(string genericType, ImmutableArray<string> typeArguments) => genericType + "<" + string.Join(",", typeArguments) + ">";

        public string GetGenericTypeParameter(object? genericContext, int index) => "!" + index;

        public string GetGenericMethodParameter(object? genericContext, int index) => "!!" + index;

        public string GetModifiedType(string modifier, string unmodifiedType, bool isRequired) =>
            unmodifiedType + (isRequired ? " modreq(" : " modopt(") + modifier.TrimStart('~') + ")";

        public string GetPinnedType(string elementType) => throw new UnstatedSignatureException();

        public string GetFunctionPointerType(MethodSignature<string> signature) => throw new UnstatedSignatureException();

        public string GetArrayType(string elementType, ArrayShape shape) => throw new UnstatedSignatureException();
    }

    /// <summary>A signature the catalogue's grammar has no text for.</summary>
    internal sealed class UnstatedSignatureException : Exception;
}

/// <summary>A top-level type of a referenced assembly (<see cref="ReferencedAssemblyCatalog"/>).</summary>
/// <param name="Text">Its canonical text, <c>[asm]Ns.Name</c>, with <c>~</c> before a value type.</param>
/// <param name="IsInterface">Whether it is an interface.</param>
/// <param name="BaseType">The top-level class it derives from; null for an interface.</param>
/// <param name="Interfaces">The top-level interfaces it implements or, for an interface, extends (its InterfaceImpl rows, ECMA-335 II.22.23).</param>
/// <param name="Members">Its methods (constructors included) and fields, each by its canonical text.</param>
internal sealed record ReferencedType(string Text, bool IsInterface, ReferencedTypeName? BaseType, ImmutableArray<ReferencedTypeName> Interfaces,
    ImmutableArray<ReferencedMember> Members);

/// <summary>A top-level type by its home: the simple name of the assembly that declares it, its namespace and its name.</summary>
internal sealed record ReferencedTypeName(string Assembly, string Namespace, string Name);

/// <summary>A method or field of a <see cref="ReferencedType"/>.</summary>
/// <param name="Signature">Its canonical text, as its definition states it (custom modifiers and value-type marks included).</param>
/// <param name="IsOverridable">Whether it is a virtual method that is not final, which an override may replace (ECMA-335 II.10.3).</param>
internal sealed record ReferencedMember(string Signature, bool IsOverridable);
