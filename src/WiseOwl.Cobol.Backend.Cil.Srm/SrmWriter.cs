// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using System.Security.Cryptography;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>
/// The writer seam over System.Reflection.Metadata's <c>MetadataBuilder</c> and <c>ManagedPEBuilder</c>.
/// It writes exactly what the <see cref="IlFinishedModule"/> states:
/// <list type="number">
/// <item>the rows are planned first (<see cref="SrmRowPlan"/>), from the seam's order;</item>
/// <item>the Module and Assembly rows, the assembly references in the seam's order, then <c>&lt;Module&gt;</c> and every
/// type with its fields, methods (each body written in its final form by <see cref="SrmBodyEncoder"/>) and parameters,
/// then the PropertyMap, Property and MethodSemantics rows, the NestedClass, InterfaceImpl and MethodImpl rows in TypeDef order and the custom attributes
/// (<see cref="IlAttributeBlob"/>, the one encoding both writers store); every reference row is made once per seam object (<see cref="SrmReferences"/>);</item>
/// <item>when a PDB is asked for, the portable PDB (<see cref="SrmPdbEncoder"/>) and a debug directory that names it
/// <see cref="IlFinishedModule.PdbFileName"/> (CodeView, PDB checksum and Reproducible entries);</item>
/// <item>the identity is deterministic: the PDB id and the PE's content id are SHA-256 hashes of their content, and the
/// module's MVID is the PE content id's GUID, so one module gives the same bytes on every run.</item>
/// </list>
/// The module was checked once, by <see cref="IlModule.Finish"/> (<see cref="IlModuleValidator"/>), so every datum has an
/// encoding and nothing is dropped. The one refusal this writer keeps is a check on its library: System.Reflection.Metadata
/// chooses each body's header form itself, and a form other than the seam's (<see cref="IlBody.TinyHeader"/>) throws.
/// </summary>
public sealed class SrmWriter : IIlWriter
{
    /// <inheritdoc/>
    public void Write(IlFinishedModule module, Stream pe, Stream? pdb)
    {
        ArgumentNullException.ThrowIfNull(module);
        ArgumentNullException.ThrowIfNull(pe);

        var plan = new SrmRowPlan(module);
        var md = new MetadataBuilder();
        var il = new BlobBuilder();
        var bodies = new MethodBodyStreamEncoder(il);

        ReservedBlob<GuidHandle> mvid = md.ReserveGuid();
        md.AddModule(0, md.GetOrAddString(module.ModuleName), mvid.Handle, default, default);
        md.AddAssembly(md.GetOrAddString(module.AssemblyName), module.AssemblyVersion, default, module.StrongName is { } named ? md.GetOrAddBlob(named.PublicKey) : default,
            module.StrongName is null ? default : AssemblyFlags.PublicKey, AssemblyHashAlgorithm.Sha1);
        var references = new SrmReferences(md, module, plan);
        SrmPdbEncoder? debug = pdb is null ? null : new SrmPdbEncoder(module, references);

        md.AddTypeDefinition(default, default, md.GetOrAddString("<Module>"), default,
            MetadataTokens.FieldDefinitionHandle(1), MetadataTokens.MethodDefinitionHandle(1));
        int methodIndex = 0;
        for (int t = 0; t < plan.Types.Count; t++)
        {
            IlTypeDef type = plan.Types[t];
            md.AddTypeDefinition(type.Flags, type.Namespace.Length == 0 ? default : md.GetOrAddString(type.Namespace),
                md.GetOrAddString(type.Name), type.BaseType is null ? default : references.Type(type.BaseType),
                MetadataTokens.FieldDefinitionHandle(plan.FirstField[t]), MetadataTokens.MethodDefinitionHandle(plan.FirstMethod[t]));
            foreach (IlFieldDef field in type.Fields)
                md.AddFieldDefinition(field.Flags, md.GetOrAddString(field.Name), references.FieldSignature(field.FieldType));
            foreach (IlMethodDef method in type.Methods)
            {
                MethodDefinitionHandle handle = plan.MethodOf(method);
                int bodyOffset = -1;
                StandaloneSignatureHandle locals = default;
                if (method.Body is { } body) bodyOffset = SrmBodyEncoder.Write(bodies, il, method, body, references, md, out locals);
                int firstParameter = plan.FirstParameter[methodIndex++];
                md.AddMethodDefinition(method.Flags, method.ImplFlags, md.GetOrAddString(method.Name),
                    references.MethodSignature(method.Signature), bodyOffset, MetadataTokens.ParameterHandle(firstParameter));
                // the return value's Param row (sequence 0, no name) precedes the parameters' when its attributes need a parent (ECMA-335 II.22.33)
                if (method.ReturnAttributes.Count > 0) md.AddParameter(ParameterAttributes.None, default, 0);
                for (int p = 0; p < method.ParameterNames.Length; p++)
                    md.AddParameter(ParameterAttributes.None, md.GetOrAddString(method.ParameterNames[p]), p + 1);
                debug?.AddMethod(handle, method, locals);
            }
        }

        // the Property rows, contiguous per type in type row order, each type's run named by its PropertyMap row and each getter and setter by a MethodSemantics row (ECMA-335 II.22.34,
        // II.22.35, II.22.28; the builder sorts MethodSemantics by its association)
        int propertyRow = 1;
        foreach (IlTypeDef type in plan.Types)
        {
            if (type.Properties.Count == 0) continue;
            md.AddPropertyMap(plan.TypeOf(type), MetadataTokens.PropertyDefinitionHandle(propertyRow));
            foreach (IlPropertyDef property in type.Properties)
            {
                PropertyDefinitionHandle handle = md.AddProperty(PropertyAttributes.None, md.GetOrAddString(property.Name), references.PropertySignature(property));
                foreach (IlAttribute attribute in property.Attributes) AddAttribute(md, references, handle, attribute);
                md.AddMethodSemantics(handle, MethodSemanticsAttributes.Getter, plan.MethodOf(property.Getter));
                if (property.Setter is { } setter) md.AddMethodSemantics(handle, MethodSemanticsAttributes.Setter, plan.MethodOf(setter));
                propertyRow++;
            }
        }

        foreach (IlTypeDef type in plan.Types)
        {
            TypeDefinitionHandle handle = plan.TypeOf(type);
            if (type.DeclaringType is { } enclosing) md.AddNestedType(handle, plan.TypeOf(enclosing));
            for (int i = 0; i < type.Interfaces.Count; i++)
            {
                InterfaceImplementationHandle implementation = md.AddInterfaceImplementation(handle, references.Type(type.Interfaces[i]));
                foreach (IlAttribute attribute in type.InterfaceAttributes(i)) AddAttribute(md, references, implementation, attribute);
            }
            foreach (IlMethodOverride over in type.Overrides)
                md.AddMethodImplementation(handle, plan.MethodOf(over.Body), references.Method(over.Declaration));
        }

        foreach (IlAttribute attribute in module.AssemblyAttributes) AddAttribute(md, references, EntityHandle.AssemblyDefinition, attribute);
        foreach (IlTypeDef type in plan.Types)
        {
            foreach (IlAttribute attribute in type.Attributes) AddAttribute(md, references, plan.TypeOf(type), attribute);
            foreach (IlFieldDef field in type.Fields)
                foreach (IlAttribute attribute in field.Attributes) AddAttribute(md, references, plan.FieldOf(field), attribute);
            foreach (IlMethodDef method in type.Methods)
            {
                foreach (IlAttribute attribute in method.Attributes) AddAttribute(md, references, plan.MethodOf(method), attribute);
                int parameterRow = plan.FirstParameterOf(method);
                if (method.ReturnAttributes.Count > 0)
                {
                    foreach (IlAttribute attribute in method.ReturnAttributes) AddAttribute(md, references, MetadataTokens.ParameterHandle(parameterRow), attribute);
                    parameterRow++;
                }
                for (int p = 0; p < method.ParameterNames.Length; p++, parameterRow++)
                    foreach (IlAttribute attribute in method.ParameterAttributes(p)) AddAttribute(md, references, MetadataTokens.ParameterHandle(parameterRow), attribute);
            }
        }

        // each resource is its length and its bytes, on a boundary of eight (ECMA-335 II.24.2.4 and II.22.24)
        BlobBuilder? resources = module.Resources.Count == 0 ? null : new BlobBuilder();
        foreach (AssemblyResource resource in module.Resources)
        {
            resources!.Align(8);
            md.AddManifestResource(ManifestResourceAttributes.Public, md.GetOrAddString(resource.Name), default, (uint)resources.Count);
            resources.WriteInt32(resource.Content.Length);
            resources.WriteBytes(resource.Content);
        }

        MethodDefinitionHandle entryPoint = module.EntryPoint is { } entry ? plan.MethodOf(entry) : default;
        DebugDirectoryBuilder? debugDirectory = null;
        if (debug is not null)
        {
            byte[]? pdbHash = null;
            var pdbBuilder = new PortablePdbBuilder(debug.Builder, md.GetRowCounts(), entryPoint, content =>
            {
                pdbHash = Hash(content);
                return BlobContentId.FromHash(pdbHash);
            });
            var pdbBlob = new BlobBuilder();
            BlobContentId pdbId = pdbBuilder.Serialize(pdbBlob);
            debugDirectory = new DebugDirectoryBuilder();
            debugDirectory.AddCodeViewEntry(module.PdbFileName, pdbId, pdbBuilder.FormatVersion);
            debugDirectory.AddPdbChecksumEntry(HashAlgorithmName.SHA256.Name!, [.. pdbHash!]);
            debugDirectory.AddReproducibleEntry();
            pdbBlob.WriteContentTo(pdb!);
        }

        var header = new PEHeaderBuilder(imageCharacteristics: module.Kind == IlModuleKind.Library
            ? Characteristics.ExecutableImage | Characteristics.Dll
            : Characteristics.ExecutableImage);
        var peBuilder = new ManagedPEBuilder(header, new MetadataRootBuilder(md), il, managedResources: resources, entryPoint: entryPoint, flags: CorFlags.ILOnly,
            strongNameSignatureSize: module.StrongName?.SignatureSize ?? DefaultSignatureSize,
            debugDirectoryBuilder: debugDirectory, deterministicIdProvider: static content => BlobContentId.FromHash(Hash(content)));
        var peBlob = new BlobBuilder();
        BlobContentId peId = peBuilder.Serialize(peBlob);
        new BlobWriter(mvid.Content).WriteGuid(peId.Guid);
        peBlob.WriteContentTo(pe);
    }

    /// <summary>The room <see cref="ManagedPEBuilder"/> leaves for a signature when it is told of none.</summary>
    private const int DefaultSignatureSize = 128;

    private static void AddAttribute(MetadataBuilder md, SrmReferences references, EntityHandle parent, IlAttribute attribute) =>
        md.AddCustomAttribute(parent, references.Method(attribute.Constructor), md.GetOrAddBlob(IlAttributeBlob.Encode(attribute)));

    private static byte[] Hash(IEnumerable<Blob> content)
    {
        using var hash = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);
        foreach (Blob blob in content) hash.AppendData(blob.GetBytes());
        return hash.GetHashAndReset();
    }
}
