// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>
/// The members the .NET runtime counts of each class of a finished assembly (<see cref="ClassMemberLimits"/> states the rule), read from metadata: what the class declares, and what its base
/// classes declare, whichever module they are in. The assemblies that can declare a base class are the image itself, the COBOL runtime and the external repository's; a class of the framework
/// ends the chain, for the generated classes derive there from <see cref="object"/> and <see cref="ValueType"/> alone, whose few members the limits leave out. A base class that none of these
/// assemblies declares is refused loudly, never counted as nothing.
/// </summary>
internal sealed class ClassMemberCounts : IDisposable
{
    /// <summary>What one class declares, or several together.</summary>
    /// <param name="MethodSlots">The method slots: the methods except the overrides, and a value type's virtual methods once more.</param>
    /// <param name="VirtualMethods">Those of them a derived class has too.</param>
    /// <param name="InstanceFields">The instance fields.</param>
    /// <param name="StaticFields">The static fields, constants excluded.</param>
    internal readonly record struct Members(int MethodSlots, int VirtualMethods, int InstanceFields, int StaticFields)
    {
        public static Members operator +(Members a, Members b) =>
            new(a.MethodSlots + b.MethodSlots, a.VirtualMethods + b.VirtualMethods, a.InstanceFields + b.InstanceFields, a.StaticFields + b.StaticFields);
    }

    /// <summary>A class: the assembly that declares it and its row there.</summary>
    private readonly record struct Class(MetadataReader Module, TypeDefinitionHandle Handle);

    private readonly MetadataReader _image;
    private readonly IReadOnlyList<string> _repositoryReferences;
    private readonly List<PEReader> _open = [];
    private readonly Dictionary<Class, Members> _through = [];
    private readonly Dictionary<MetadataReader, ILookup<string, TypeDefinitionHandle>> _named = [];
    private Dictionary<string, MetadataReader>? _referenced;

    /// <summary>The classes of the assembly <paramref name="image"/> holds, which is read from its beginning and left open; <paramref name="repositoryReferences"/> are the files of the external
    /// repository's assemblies it references. No referenced file is opened until a class has a base class in one.</summary>
    public ClassMemberCounts(Stream image, IReadOnlyList<string> repositoryReferences)
    {
        image.Position = 0;
        _image = Open(new PEReader(image, PEStreamOptions.LeaveOpen));
        _repositoryReferences = repositoryReferences;
    }

    /// <summary>The types the assembly defines, nested ones included, in the order of their rows.</summary>
    public TypeDefinitionHandleCollection Defined => _image.TypeDefinitions;

    /// <summary>What <paramref name="type"/> itself declares.</summary>
    public Members Declared(TypeDefinitionHandle type) => DeclaredBy(new Class(_image, type));

    /// <summary>What the base classes of <paramref name="type"/> declare together.</summary>
    public Members Inherited(TypeDefinitionHandle type)
    {
        // up to the first base class whose own total is known, then down again, so a hierarchy is climbed once
        var total = default(Members);
        var climbed = new Stack<Class>();
        for (var up = BaseOf(new Class(_image, type)); up is { } declaring && !_through.TryGetValue(declaring, out total); up = BaseOf(declaring)) climbed.Push(declaring);
        while (climbed.TryPop(out var declaring)) _through.Add(declaring, total += DeclaredBy(declaring));
        return total;
    }

    /// <summary>The simple name of <paramref name="type"/>, then those of the types it is nested in, the innermost first.</summary>
    public ImmutableArray<string> NamesOf(TypeDefinitionHandle type)
    {
        var names = ImmutableArray.CreateBuilder<string>();
        for (var at = type; !at.IsNil; at = _image.GetTypeDefinition(at).GetDeclaringType())
            names.Add(_image.GetString(_image.GetTypeDefinition(at).Name));
        return names.ToImmutable();
    }

    /// <summary>Closes the files this opened.</summary>
    public void Dispose()
    {
        foreach (var file in _open) file.Dispose();
    }

    private static Members DeclaredBy(Class declaring)
    {
        var (module, handle) = declaring;
        var type = module.GetTypeDefinition(handle);
        int slots = 0, virtuals = 0, instance = 0, statics = 0;
        bool isValueType = IsValueType(module, type);
        foreach (var method in type.GetMethods())
        {
            var attributes = module.GetMethodDefinition(method).Attributes;
            // every back end gives a virtual method that overrides none a new slot
            bool isVirtual = (attributes & MethodAttributes.Virtual) != 0, isNew = !isVirtual || (attributes & MethodAttributes.NewSlot) != 0;
            if (isNew) slots++;
            if (isVirtual && isValueType) slots++;
            if (isVirtual && isNew) virtuals++;
        }
        foreach (var field in type.GetFields())
        {
            var attributes = module.GetFieldDefinition(field).Attributes;
            if ((attributes & FieldAttributes.Static) == 0) instance++;
            else if ((attributes & FieldAttributes.Literal) == 0) statics++;
        }
        return new(slots, virtuals, instance, statics);
    }

    private static bool IsValueType(MetadataReader module, TypeDefinition type)
    {
        if (type.BaseType is not { IsNil: false, Kind: HandleKind.TypeReference } up) return false;
        var named = module.GetTypeReference((TypeReferenceHandle)up);
        return module.StringComparer.Equals(named.Namespace, nameof(System)) && (module.StringComparer.Equals(named.Name, nameof(ValueType)) || module.StringComparer.Equals(named.Name, nameof(Enum)));
    }

    /// <summary>The base class of <paramref name="derived"/>, or null when it has none or the framework declares it.</summary>
    private Class? BaseOf(Class derived)
    {
        var (module, handle) = derived;
        var up = module.GetTypeDefinition(handle).BaseType;
        if (up.IsNil) return null;
        return up.Kind switch
        {
            HandleKind.TypeDefinition => new Class(module, (TypeDefinitionHandle)up),
            HandleKind.TypeReference => Referenced(module, module.GetTypeReference((TypeReferenceHandle)up)),
            _ => throw new InvalidOperationException($"the class {module.GetString(module.GetTypeDefinition(handle).Name)} derives from an instance of a generic class, which no COBOL class does"),
        };
    }

    private Class? Referenced(MetadataReader from, TypeReference type)
    {
        string name = $"{from.GetString(type.Namespace)}.{from.GetString(type.Name)}";
        if (type.ResolutionScope.Kind != HandleKind.AssemblyReference) throw new InvalidOperationException($"the base class {name} is not a top-level class of another assembly");
        string assembly = from.GetString(from.GetAssemblyReference((AssemblyReferenceHandle)type.ResolutionScope).Name);
        if (s_framework.Value.Contains(assembly)) return null;
        if (!(_referenced ??= OpenReferenced()).TryGetValue(assembly, out var module))
            throw new InvalidOperationException($"the base class {name} is of the assembly {assembly}, which the compilation does not reference");
        if (!_named.TryGetValue(module, out var named))
            _named.Add(module, named = module.TypeDefinitions.Where(handle => module.GetTypeDefinition(handle).GetDeclaringType().IsNil)
                .ToLookup(handle => module.GetString(module.GetTypeDefinition(handle).Namespace) + "." + module.GetString(module.GetTypeDefinition(handle).Name), StringComparer.Ordinal));
        foreach (var handle in named[name]) return new Class(module, handle);
        throw new InvalidOperationException($"the assembly {assembly} declares no class {name}");
    }

    private Dictionary<string, MetadataReader> OpenReferenced()
    {
        var modules = new Dictionary<string, MetadataReader>(StringComparer.OrdinalIgnoreCase);   // not a COBOL word: an assembly's simple name
        foreach (string path in _repositoryReferences.Prepend(AssemblyPackager.RuntimePath))
        {
            var module = Open(new PEReader(new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.Read | FileShare.Delete)));   // not a compilation input: the repository has named it
            modules.TryAdd(module.GetString(module.GetAssemblyDefinition().Name), module);
        }
        return modules;
    }

    private MetadataReader Open(PEReader file)
    {
        _open.Add(file);
        return file.GetMetadataReader();
    }

    private static readonly Lazy<HashSet<string>> s_framework = new(
        static () => new(AssemblyPackager.ReferenceAssemblyPaths.Select(static p => Path.GetFileNameWithoutExtension(p)), StringComparer.OrdinalIgnoreCase),   // not a COBOL word: an assembly's simple name
        LazyThreadSafetyMode.ExecutionAndPublication);
}
