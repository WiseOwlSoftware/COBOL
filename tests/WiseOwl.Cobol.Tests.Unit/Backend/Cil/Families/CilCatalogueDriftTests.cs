// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ WHAT A CIL MODULE NAMES, THE ASSEMBLIES IT BINDS AGAINST HOLD (kb/Work PB6834 P6; D1 drift test D3). The program a
/// CIL back end writes binds at run time against the framework's reference identities and the deployed runtime, not
/// against the implementation assemblies the compiler runs on, so a member the lowering names through the generated
/// catalogue (<c>RuntimeMembers</c>, kb/Work PB6850) must exist, with the same signature, in <see cref="AssemblyPackager.ReferenceAssemblyPaths"/> and
/// <see cref="AssemblyPackager.RuntimePath"/>:
/// <list type="bullet">
/// <item>every member and type the generated <c>RuntimeMembers</c> catalogue holds is defined, by canonical signature text,
/// in the reference set (<c>CanonicalSignatures</c>);</item>
/// <item>every TypeRef and MemberRef of each accepted witness's module, as srm and as cecil write it, resolves there: the
/// type by its assembly reference and name, the member by name and signature.</item>
/// </list>
/// Everything is read with <see cref="System.Reflection.Metadata"/>; nothing is loaded.
/// </summary>
public sealed class CilCatalogueDriftTests
{
    [Fact]
    public void EveryEntryOfTheGeneratedCatalogue_ResolvesInTheReferenceSet()
    {
        MemberEntry[] members = [.. RuntimeMembers.AllMembers];
        TypeEntry[] types = [.. RuntimeMembers.AllTypes];
        Assert.True(members.Length >= 24 && types.Length >= 6, $"the catalogue holds {members.Length} members and {types.Length} types; the generator found too few");

        using var references = new ReferenceSet();
        List<string> missing = [.. members.Select(m => references.Find(m) is { } why ? $"{m.Signature}: {why}" : null).OfType<string>(),
            .. types.Select(t => references.Has(t.Assembly, t.FullName) is false ? $"type {t.Signature}: not in {t.Assembly}" : null).OfType<string>()];
        Assert.True(missing.Count == 0, "catalogue entries the reference set does not define:\n" + string.Join("\n", missing));
    }

    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.Admitted.Select(w => w.Name)];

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
                foreach (string repository in c.References) references.Add(repository);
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

        /// <summary>Add the assembly at <paramref name="path"/>, an external repository's module a witness was compiled against, in place of one of its name.</summary>
        public void Add(string path)
        {
            var assembly = new CilMetadata(path);
            if (_assemblies.Remove(assembly.Name, out CilMetadata? replaced)) replaced.Dispose();
            _assemblies[assembly.Name] = assembly;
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
            return FindType(assembly, CilMetadata.FullName(md, h), depth: 0);
        }

        private (MetadataReader Md, TypeDefinitionHandle Type)? FindType(string assembly, string fullName, int depth)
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
                    return FindType(md.GetString(md.GetAssemblyReference((AssemblyReferenceHandle)exported.Implementation).Name), fullName, depth + 1);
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

        /// <summary>Whether the reference set defines the type <paramref name="fullName"/> of <paramref name="assembly"/>.</summary>
        public bool Has(string assembly, string fullName) => FindType(assembly, fullName, depth: 0) is not null;

        /// <summary>Why the catalogue entry <paramref name="entry"/> is not defined in the reference set, or null when its declaring
        /// type defines a member whose canonical text it is.</summary>
        public string? Find(MemberEntry entry)
        {
            TypeEntry declaring = entry.Declaring;
            if (FindType(declaring.Assembly, declaring.FullName, depth: 0) is not { } type) return $"its type {declaring.FullName} is not in {declaring.Assembly}";
            string wanted = CanonicalSignatures.Normalize(entry.Signature);
            var named = new List<string>();
            TypeDefinition definition = type.Md.GetTypeDefinition(type.Type);
            foreach (MethodDefinitionHandle m in definition.GetMethods())
            {
                string key = CanonicalSignatures.Normalize(Try(() => CanonicalSignatures.Method(type.Md, type.Type, m)));
                if (key == wanted) return null;
                if (key.Contains("::" + entry.Name + "(", StringComparison.Ordinal) || key.Contains("::" + entry.Name + "`", StringComparison.Ordinal)) named.Add(key);
            }
            foreach (FieldDefinitionHandle f in definition.GetFields())
            {
                string key = CanonicalSignatures.Normalize(Try(() => CanonicalSignatures.Field(type.Md, type.Type, f)));
                if (key == wanted) return null;
                if (key.Contains("::" + entry.Name + ":", StringComparison.Ordinal)) named.Add(key);
            }
            return named.Count == 0 ? "no member of that name" : "the members of that name are:\n  " + string.Join("\n  ", named);
        }

        /// <summary>A key, or a marker no catalogue entry equals when the definition has a shape the catalogue does not state.</summary>
        private static string Try(Func<string> key)
        {
            try { return key(); }
            catch (InvalidOperationException) { return "(a shape the catalogue states no entry for)"; }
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
    }
}
