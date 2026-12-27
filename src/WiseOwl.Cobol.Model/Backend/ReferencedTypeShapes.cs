// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Collections.Immutable;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>
/// What a referenced type states that the type loader reads (ECMA-335 II.10.3, II.12.2, II.22.27): whether it is an interface or abstract, the
/// class it extends, the interfaces it implements, its methods' names, flags and signatures, and its MethodImpl rows. The IL module validator reads it for every
/// class and interface a module's own types extend and implement, so a type the runtime would refuse to load is refused when the module is finished, on both CIL
/// writers, as Roslyn refuses it in the C# back end. Every type and signature is the catalogue's canonical text without value-type marks
/// (<see cref="ReferencedAssemblyCatalog.SignatureText"/>'s grammar, <c>~</c> removed): a type <c>[asm]Ns.Outer+Inner</c>, an instance
/// <c>[asm]Ns.Name`1&lt;i4&gt;</c>, a built-in type by its short form (<c>object</c>, <c>i4</c>), the class <c>System.Object</c> named as a base included; a method's
/// signature <c>`arity(PARAMETERS)RETURN</c> (<see cref="SignatureKey"/>).
/// <para>An assembly is found by its simple name among the compilation's references (the paths given), read once per file version and never loaded; a type is decoded
/// when it is first asked for. A type an assembly forwards (an ExportedType row, ECMA-335 II.22.14) is looked up where it is forwarded to, as the loader and Roslyn
/// find it. A method whose signature the grammar cannot state (a function pointer) is left out: no COBOL type's member has one.</para>
/// </summary>
internal sealed class ReferencedTypeShapes(IReadOnlyDictionary<string, string> assemblyPaths)
{
    /// <summary>The assemblies read so far, by full path and file version: the reference assemblies are the same files for every compilation of a process.</summary>
    private static readonly ConcurrentDictionary<string, Lazy<AssemblyIndex>> s_assemblies = new(StringComparer.Ordinal);

    /// <summary>The type <paramref name="fullName"/> (<c>Ns.Outer+Inner</c>, with its arity suffix) of the assembly named <paramref name="assembly"/>, following forwarders;
    /// null when no reference of the compilation is that assembly or it neither defines nor forwards the type.</summary>
    public ReferencedTypeShape? Shape(string assembly, string fullName)
    {
        for (int hop = 0; hop < 8; hop++)   // a forwarder names the assembly that defines the type; a chain of them is short
        {
            if (!assemblyPaths.TryGetValue(assembly, out string? path)) return null;
            AssemblyIndex index = Index(path);
            if (index.Shape(fullName) is { } shape) return shape;
            if (index.ForwardedTo(fullName) is not { } next) return null;
            assembly = next;
        }
        return null;
    }

    /// <summary>The canonical key of a method signature: <c>`arity</c> when it is generic, then <c>(PARAMETERS)RETURN</c>, the types as canonical text without
    /// value-type marks. The IL module validator writes the same key for a signature it states.</summary>
    public static string SignatureKey(int genericArity, IEnumerable<string> parameters, string returns) =>
        (genericArity > 0 ? "`" + genericArity : "") + "(" + string.Join(",", parameters) + ")" + returns;

    private static AssemblyIndex Index(string path)
    {
        var file = new FileInfo(path);
        string key = file.FullName + "|" + file.LastWriteTimeUtc.Ticks + "|" + file.Length;
        return s_assemblies.GetOrAdd(key, _ => new Lazy<AssemblyIndex>(() => new AssemblyIndex(file.FullName))).Value;
    }

    /// <summary>One assembly's metadata: its type definitions by full name, its forwarders, and each type's shape once decoded.</summary>
    private sealed class AssemblyIndex
    {
        private readonly ReferencedAssemblyCatalog.SignatureText _text;
        private readonly Dictionary<string, TypeDefinitionHandle> _types = new(StringComparer.Ordinal);
        private readonly Dictionary<string, string> _forwarded = new(StringComparer.Ordinal);
        private readonly ConcurrentDictionary<TypeDefinitionHandle, ReferencedTypeShape> _shapes = new();

        // The PE reader is kept for its metadata reader, which reads the image the reader pins (the file's bytes; no handle on the file is held).
        private readonly PEReader _pe;

        private MetadataReader Metadata => _pe.GetMetadataReader();

        public AssemblyIndex(string path)
        {
            _pe = new PEReader(File.ReadAllBytes(path).ToImmutableArray());   // not a compilation input: the framework's, or the repository has named it
            string assembly = Metadata.GetString(Metadata.GetAssemblyDefinition().Name);
            _text = new ReferencedAssemblyCatalog.SignatureText(Metadata, assembly);
            foreach (TypeDefinitionHandle handle in Metadata.TypeDefinitions)
                _types.TryAdd(FullName(handle), handle);
            foreach (ExportedTypeHandle handle in Metadata.ExportedTypes)
            {
                ExportedType exported = Metadata.GetExportedType(handle);
                if (exported.Implementation.Kind != HandleKind.AssemblyReference) continue;   // a nested forwarder's encloser carries the assembly
                string ns = Metadata.GetString(exported.Namespace);
                string name = Metadata.GetString(exported.Name);
                _forwarded.TryAdd(ns.Length == 0 ? name : ns + "." + name,
                    Metadata.GetString(Metadata.GetAssemblyReference((AssemblyReferenceHandle)exported.Implementation).Name));
            }
        }

        public string? ForwardedTo(string fullName)
        {
            int plus = fullName.IndexOf('+', StringComparison.Ordinal);
            return _forwarded.GetValueOrDefault(plus < 0 ? fullName : fullName[..plus]);
        }

        public ReferencedTypeShape? Shape(string fullName) =>
            _types.TryGetValue(fullName, out TypeDefinitionHandle handle) ? _shapes.GetOrAdd(handle, Decode) : null;

        private string FullName(TypeDefinitionHandle handle)
        {
            TypeDefinition type = Metadata.GetTypeDefinition(handle);
            TypeDefinitionHandle enclosing = type.GetDeclaringType();
            if (!enclosing.IsNil) return FullName(enclosing) + "+" + Metadata.GetString(type.Name);
            string ns = Metadata.GetString(type.Namespace);
            return ns.Length == 0 ? Metadata.GetString(type.Name) : ns + "." + Metadata.GetString(type.Name);
        }

        private ReferencedTypeShape Decode(TypeDefinitionHandle handle)
        {
            TypeDefinition type = Metadata.GetTypeDefinition(handle);
            var methods = ImmutableArray.CreateBuilder<ReferencedMethodShape>();
            foreach (MethodDefinitionHandle m in type.GetMethods())
            {
                MethodDefinition method = Metadata.GetMethodDefinition(m);
                if (Signature(method) is { } signature) methods.Add(new ReferencedMethodShape(Metadata.GetString(method.Name), method.Attributes, signature));
            }
            var overrides = ImmutableArray.CreateBuilder<ReferencedOverride>();
            foreach (MethodImplementationHandle m in type.GetMethodImplementations())
            {
                MethodImplementation impl = Metadata.GetMethodImplementation(m);
                if (Member(impl.MethodDeclaration) is { } declaration && Member(impl.MethodBody) is { } body)
                    overrides.Add(new ReferencedOverride(declaration.Type, declaration.Name, declaration.Signature, body.Name, body.Signature));
            }
            return new ReferencedTypeShape(
                (type.Attributes & TypeAttributes.Interface) != 0,
                (type.Attributes & TypeAttributes.Abstract) != 0,
                type.BaseType.IsNil ? null : Use(type.BaseType),
                [.. type.GetInterfaceImplementations().Select(i => Use(Metadata.GetInterfaceImplementation(i).Interface)).OfType<string>()],
                methods.ToImmutable(),
                overrides.ToImmutable());
        }

        /// <summary>The method a MethodImpl row names (a MethodDef of this assembly or a MemberRef): its declaring type, name and signature key; null when its signature
        /// or its parent has no canonical text.</summary>
        private (string Type, string Name, string Signature)? Member(EntityHandle handle)
        {
            try
            {
                switch (handle.Kind)
                {
                    case HandleKind.MethodDefinition:
                        MethodDefinition method = Metadata.GetMethodDefinition((MethodDefinitionHandle)handle);
                        return Signature(method) is { } signature && Use(method.GetDeclaringType()) is { } declaring
                            ? (declaring, Metadata.GetString(method.Name), signature) : null;
                    case HandleKind.MemberReference:
                        MemberReference reference = Metadata.GetMemberReference((MemberReferenceHandle)handle);
                        if (reference.GetKind() != MemberReferenceKind.Method || Use(reference.Parent) is not { } parent) return null;
                        return (parent, Metadata.GetString(reference.Name), Key(reference.DecodeMethodSignature(_text, null)));
                    default:
                        return null;
                }
            }
            catch (ReferencedAssemblyCatalog.UnstatedSignatureException) { return null; }
        }

        private string? Signature(MethodDefinition method)
        {
            try { return Key(method.DecodeSignature(_text, null)); }
            catch (ReferencedAssemblyCatalog.UnstatedSignatureException) { return null; }
        }

        private static string Key(MethodSignature<string> signature) =>
            SignatureKey(signature.GenericParameterCount, signature.ParameterTypes.Select(Unmarked), Unmarked(signature.ReturnType));

        /// <summary>The canonical text of a type a base, an interface or a member's parent names (a TypeDef, TypeRef or TypeSpec); a built-in type, which a signature states
        /// by its element type, by that short form (the base <c>System.Object</c> is <c>object</c>); null for a type the grammar cannot state.</summary>
        private string? Use(EntityHandle handle)
        {
            try
            {
                string text = handle.Kind switch
                {
                    HandleKind.TypeDefinition => _text.GetTypeFromDefinition(Metadata, (TypeDefinitionHandle)handle, 0),
                    HandleKind.TypeReference => _text.GetTypeFromReference(Metadata, (TypeReferenceHandle)handle, 0),
                    HandleKind.TypeSpecification => _text.GetTypeFromSpecification(Metadata, null, (TypeSpecificationHandle)handle, 0),
                    _ => throw new ReferencedAssemblyCatalog.UnstatedSignatureException(),
                };
                text = Unmarked(text);
                return BuiltIn(text) ?? text;
            }
            catch (ReferencedAssemblyCatalog.UnstatedSignatureException) { return null; }
        }

        private static string Unmarked(string text) => text.Replace("~", "", StringComparison.Ordinal);

        /// <summary>The short form of a built-in type named as a type (<c>[System.Runtime]System.Object</c> is <c>object</c>), as a signature states it (ECMA-335 II.23.1.16).</summary>
        private static string? BuiltIn(string text)
        {
            int close = text.IndexOf(']', StringComparison.Ordinal);
            if (!text.StartsWith('[') || close < 0) return null;
            return text[(close + 1)..] switch
            {
                "System.Void" => "void",
                "System.Boolean" => "bool",
                "System.Char" => "char",
                "System.SByte" => "i1",
                "System.Byte" => "u1",
                "System.Int16" => "i2",
                "System.UInt16" => "u2",
                "System.Int32" => "i4",
                "System.UInt32" => "u4",
                "System.Int64" => "i8",
                "System.UInt64" => "u8",
                "System.Single" => "r4",
                "System.Double" => "r8",
                "System.String" => "string",
                "System.Object" => "object",
                "System.IntPtr" => "i",
                "System.UIntPtr" => "u",
                _ => null,
            };
        }
    }
}

/// <summary>A type of a referenced assembly as the type loader reads it (<see cref="ReferencedTypeShapes"/>); every type and signature is open over the type's own
/// generic parameters (<c>!0</c>), which a reader substitutes for an instance.</summary>
/// <param name="IsInterface">An interface.</param>
/// <param name="IsAbstract">Abstract (an interface is).</param>
/// <param name="BaseType">The class it extends, as canonical text; null for an interface and for <c>System.Object</c>.</param>
/// <param name="Interfaces">The interfaces it implements or, for an interface, extends (its InterfaceImpl rows, ECMA-335 II.22.23).</param>
/// <param name="Methods">Its methods.</param>
/// <param name="Overrides">Its MethodImpl rows (ECMA-335 II.22.27).</param>
internal sealed record ReferencedTypeShape(bool IsInterface, bool IsAbstract, string? BaseType, ImmutableArray<string> Interfaces,
    ImmutableArray<ReferencedMethodShape> Methods, ImmutableArray<ReferencedOverride> Overrides);

/// <summary>A method of a <see cref="ReferencedTypeShape"/>: its name, its MethodDef flags (ECMA-335 II.23.1.10) and its signature key
/// (<see cref="ReferencedTypeShapes.SignatureKey"/>).</summary>
internal sealed record ReferencedMethodShape(string Name, MethodAttributes Flags, string Signature);

/// <summary>A MethodImpl row of a <see cref="ReferencedTypeShape"/>: the declaration it implements (its type as canonical text, its name and signature key) and the
/// body that implements it, a method of the type (its name and signature key).</summary>
internal sealed record ReferencedOverride(string DeclaringType, string Name, string Signature, string BodyName, string BodySignature);
