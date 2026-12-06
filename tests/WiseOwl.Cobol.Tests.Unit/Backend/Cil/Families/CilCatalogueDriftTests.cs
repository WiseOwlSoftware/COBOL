// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Metadata;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Backend;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ WHAT A CIL MODULE NAMES, THE ASSEMBLIES IT BINDS AGAINST HOLD (kb/Work PB6834 P6; D1 drift test D3). The program a
/// CIL back end writes binds at run time against the framework's reference identities and the deployed runtime, not
/// against the implementation assemblies the compiler runs on, so a member the lowering names through reflection must
/// exist, with the same signature, in <see cref="AssemblyPackager.ReferenceAssemblyPaths"/> and
/// <see cref="AssemblyPackager.RuntimePath"/>:
/// <list type="bullet">
/// <item>every member <see cref="RuntimeCatalog"/> names is found by its lookup, and is defined, by name and signature,
/// in the reference set (through any type forwarder);</item>
/// <item>every TypeRef and MemberRef of each accepted witness's module, as srm and as cecil write it, resolves there: the
/// type by its assembly reference and name, the member by name and signature.</item>
/// </list>
/// Everything is read with <see cref="System.Reflection.Metadata"/>; nothing is loaded.
/// </summary>
public sealed class CilCatalogueDriftTests
{
    [Fact]
    public void EveryMemberTheCatalogueNames_ResolvesInTheReferenceSet()
    {
        var catalog = new RuntimeCatalog(new ReferenceImporter(new IlModule("catalogue", IlModuleKind.ConsoleApplication)));
        var members = new List<(string What, MethodBase Member)>();
        foreach (PropertyInfo property in typeof(RuntimeCatalog).GetProperties(BindingFlags.Public | BindingFlags.Instance))
            if (typeof(MethodBase).IsAssignableFrom(property.PropertyType))
                members.Add((property.Name, (MethodBase)property.GetValue(catalog)!));
        members.Add((nameof(RuntimeCatalog.DelegateConstructor), catalog.DelegateConstructor(typeof(Action))));
        Assert.True(members.Count >= 14, $"the catalogue names {members.Count} members; the reflection over its properties found too few");

        using var references = new ReferenceSet();
        List<string> missing = [.. members.Select(m => references.Find(m.Member) is { } why ? $"{m.What} ({m.Member.DeclaringType}.{m.Member}): {why}" : null)
            .OfType<string>()];
        Assert.True(missing.Count == 0, "catalogue members the reference set does not define:\n" + string.Join("\n", missing));
    }

    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.All.Select(w => w.Name)];

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void EveryReferenceOfALoweredModule_ResolvesInTheReferenceSet(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        using var references = new ReferenceSet();
        CilWitness.WithEach(witness, CilWitness.Cil, compilations =>
        {
            foreach (CilCompilation c in compilations)
            {
                Assert.True(c.Result.Success, CilWitness.Describe(c));
                using var module = new CilMetadata(c.Dll);
                MetadataReader md = module.Reader;
                var unresolved = new List<string>();
                Assert.NotEmpty(md.TypeReferences);
                Assert.NotEmpty(md.MemberReferences);
                foreach (TypeReferenceHandle h in md.TypeReferences)
                    if (references.Resolve(md, h) is null) unresolved.Add($"TypeRef {CilMetadata.FullName(md, h)} (scope {Scope(md, h)})");
                foreach (MemberReferenceHandle h in md.MemberReferences)
                    if (references.Find(md, h) is { } why) unresolved.Add($"MemberRef {md.GetString(md.GetMemberReference(h).Name)}: {why}");
                Assert.True(unresolved.Count == 0, $"{CilWitness.Describe(c)}: references the reference set does not hold:\n" + string.Join("\n", unresolved));
            }
        });
    }

    private static string Scope(MetadataReader md, TypeReferenceHandle h) => md.GetTypeReference(h).ResolutionScope switch
    {
        { Kind: HandleKind.AssemblyReference } scope => md.GetString(md.GetAssemblyReference((AssemblyReferenceHandle)scope).Name),
        var scope => scope.Kind.ToString(),
    };

    /// <summary>The reference assemblies and the runtime, by simple name, read once.</summary>
    private sealed class ReferenceSet : IDisposable
    {
        private readonly Dictionary<string, CilMetadata> _assemblies = new(StringComparer.OrdinalIgnoreCase);

        public ReferenceSet()
        {
            foreach (string path in AssemblyPackager.ReferenceAssemblyPaths.Append(AssemblyPackager.RuntimePath))
            {
                var assembly = new CilMetadata(path);
                _assemblies[assembly.Name] = assembly;
            }
        }

        public void Dispose()
        {
            foreach (CilMetadata assembly in _assemblies.Values) assembly.Dispose();
        }

        /// <summary>The definition the type reference <paramref name="h"/> of <paramref name="md"/> names, or null.</summary>
        public (MetadataReader Md, TypeDefinitionHandle Type)? Resolve(MetadataReader md, TypeReferenceHandle h)
        {
            TypeReference type = md.GetTypeReference(h);
            if (type.ResolutionScope.Kind == HandleKind.TypeReference)
                return Resolve(md, (TypeReferenceHandle)type.ResolutionScope) is { } outer ? Nested(outer, md.GetString(type.Name)) : null;
            if (type.ResolutionScope.Kind != HandleKind.AssemblyReference) return null;
            string assembly = md.GetString(md.GetAssemblyReference((AssemblyReferenceHandle)type.ResolutionScope).Name);
            return Find(assembly, CilMetadata.FullName(md, h), depth: 0);
        }

        private (MetadataReader, TypeDefinitionHandle)? Find(string assembly, string fullName, int depth)
        {
            if (depth > 8 || !_assemblies.TryGetValue(assembly, out CilMetadata? target)) return null;
            MetadataReader md = target.Reader;
            foreach (TypeDefinitionHandle t in md.TypeDefinitions)
                if (CilMetadata.FullName(md, t) == fullName) return (md, t);
            // A type forwarder: the reference assembly exports the name from another assembly of the set.
            foreach (ExportedTypeHandle e in md.ExportedTypes)
            {
                ExportedType exported = md.GetExportedType(e);
                string ns = md.GetString(exported.Namespace);
                string name = (ns.Length == 0 ? "" : ns + ".") + md.GetString(exported.Name);
                if (name == fullName && exported.Implementation.Kind == HandleKind.AssemblyReference)
                    return Find(md.GetString(md.GetAssemblyReference((AssemblyReferenceHandle)exported.Implementation).Name), fullName, depth + 1);
            }
            return null;
        }

        private static (MetadataReader, TypeDefinitionHandle)? Nested((MetadataReader Md, TypeDefinitionHandle Type) outer, string name)
        {
            foreach (TypeDefinitionHandle n in outer.Md.GetTypeDefinition(outer.Type).GetNestedTypes())
                if (outer.Md.GetString(outer.Md.GetTypeDefinition(n).Name) == name) return (outer.Md, n);
            return null;
        }

        /// <summary>Why the member reference <paramref name="h"/> of <paramref name="md"/> does not resolve, or null when its
        /// type defines a member of its name and signature.</summary>
        public string? Find(MetadataReader md, MemberReferenceHandle h)
        {
            MemberReference member = md.GetMemberReference(h);
            TypeReferenceHandle? parent = member.Parent.Kind switch
            {
                HandleKind.TypeReference => (TypeReferenceHandle)member.Parent,
                HandleKind.TypeSpecification => GenericDefinition(md, (TypeSpecificationHandle)member.Parent),
                _ => null,
            };
            if (parent is not { } p) return $"a parent of kind {member.Parent.Kind}";
            if (Resolve(md, p) is not { } type) return $"its type {CilMetadata.FullName(md, p)} does not resolve";
            return Defines(type, md.GetString(member.Name), CilMetadata.MemberSignature(md, member.Signature), CilMetadata.FullName(md, p));
        }

        /// <summary>Why the reflection member <paramref name="member"/> is not defined in the reference set, or null.</summary>
        public string? Find(MethodBase member)
        {
            Type declaring = member.DeclaringType!;
            string assembly = ReferenceEquals(declaring.Assembly, typeof(object).Assembly) ? "System.Runtime" : declaring.Assembly.GetName().Name!;
            string fullName = (declaring.IsGenericType ? declaring.GetGenericTypeDefinition() : declaring).FullName!;
            if (Find(assembly, fullName, depth: 0) is not { } type) return $"its type {fullName} is not in {assembly}";
            MethodBase definition = declaring.IsConstructedGenericType
                ? MethodBase.GetMethodFromHandle(member.MethodHandle, declaring.GetGenericTypeDefinition().TypeHandle)!
                : member;
            string returns = definition is MethodInfo info ? Modified(Text(info.ReturnType), info.ReturnParameter) : "Void";
            string parameters = string.Join(", ", definition.GetParameters().Select(p => Modified(Text(p.ParameterType), p)));
            int generic = definition.IsGenericMethodDefinition ? definition.GetGenericArguments().Length : 0;
            string signature = $"{(definition.IsStatic ? "" : "instance ")}{returns} ({parameters}){(generic > 0 ? $"`{generic}" : "")}";
            return Defines(type, definition.Name, signature, fullName);
        }

        private static string? Defines((MetadataReader Md, TypeDefinitionHandle Type) type, string name, string signature, string typeName)
        {
            TypeDefinition definition = type.Md.GetTypeDefinition(type.Type);
            var named = new List<string>();
            foreach (MethodDefinitionHandle m in definition.GetMethods())
            {
                MethodDefinition method = type.Md.GetMethodDefinition(m);
                if (type.Md.GetString(method.Name) != name) continue;
                string candidate = CilMetadata.MethodSignature(type.Md, method.Signature);
                if (candidate == signature) return null;
                named.Add(candidate);
            }
            foreach (FieldDefinitionHandle f in definition.GetFields())
            {
                FieldDefinition field = type.Md.GetFieldDefinition(f);
                if (type.Md.GetString(field.Name) != name) continue;
                string candidate = CilMetadata.FieldSignature(type.Md, field.Signature);
                if (candidate == signature) return null;
                named.Add(candidate);
            }
            return $"{typeName}.{name} {signature}: " + (named.Count == 0 ? "no member of that name" : "the members of that name are " + string.Join("; ", named));
        }

        private static TypeReferenceHandle? GenericDefinition(MetadataReader md, TypeSpecificationHandle h)
        {
            BlobReader blob = md.GetBlobReader(md.GetTypeSpecification(h).Signature);
            if (blob.ReadSignatureTypeCode() != SignatureTypeCode.GenericTypeInstance) return null;
            blob.ReadCompressedInteger();   // CLASS or VALUETYPE
            EntityHandle definition = blob.ReadTypeHandle();
            return definition.Kind == HandleKind.TypeReference ? (TypeReferenceHandle)definition : null;
        }

        /// <summary>A reflection type as <see cref="CilMetadata"/> writes a decoded one.</summary>
        private static string Text(Type type)
        {
            if (type.IsByRef) return Text(type.GetElementType()!) + "&";
            if (type.IsSZArray) return Text(type.GetElementType()!) + "[]";
            if (type.IsGenericParameter) return (type.DeclaringMethod is null ? "!" : "!!") + type.GenericParameterPosition;
            if (type.IsConstructedGenericType)
                return $"{Text(type.GetGenericTypeDefinition())}<{string.Join(",", type.GetGenericArguments().Select(Text))}>";
            return Primitive(type) ?? type.FullName!;
        }

        private static string? Primitive(Type type) =>
            type == typeof(void) ? "Void" : type == typeof(bool) ? "Boolean" : type == typeof(char) ? "Char"
            : type == typeof(sbyte) ? "SByte" : type == typeof(byte) ? "Byte" : type == typeof(short) ? "Int16"
            : type == typeof(ushort) ? "UInt16" : type == typeof(int) ? "Int32" : type == typeof(uint) ? "UInt32"
            : type == typeof(long) ? "Int64" : type == typeof(ulong) ? "UInt64" : type == typeof(float) ? "Single"
            : type == typeof(double) ? "Double" : type == typeof(string) ? "String" : type == typeof(object) ? "Object"
            : type == typeof(nint) ? "IntPtr" : type == typeof(nuint) ? "UIntPtr" : null;

        private static string Modified(string type, ParameterInfo parameter)
        {
            foreach (Type optional in parameter.GetOptionalCustomModifiers()) type = $"{type} modopt({optional.FullName})";
            foreach (Type required in parameter.GetRequiredCustomModifiers()) type = $"{type} modreq({required.FullName})";
            return type;
        }
    }
}
