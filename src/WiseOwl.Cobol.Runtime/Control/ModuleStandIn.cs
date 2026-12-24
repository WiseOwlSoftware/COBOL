// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ THE ASSEMBLY THAT STANDS IN FOR A MODULE THAT IS NOT DEPLOYED (DESIGN-external-repository §15.4; ISO
/// §2023:14.9.23.4 GR7b): the types and members of the absent module that other modules name, and nothing else, each member with
/// the one body, which throws what <see cref="ProgramRegistry.ModuleNotAvailable"/> answers. The CLR resolves a type where it
/// compiles the .NET method that names it, which is before the statement; with the stand-in loaded it finds one, so the program
/// runs up to the statement that invokes a method of the absent module, and the condition is raised where the method would be
/// activated.
/// <para>What the module declared is read from the modules that name it (<see cref="Read"/>), whose metadata holds the name and the
/// exact signature of each member they use. A type is a class when a module derives from it or constructs it, and an interface
/// otherwise: a class of the run unit may implement it. A method of an interface has the body too, so a class that implements
/// it is complete whatever it declares, and an object of that class answers with its own methods: an interface holds no code
/// that could be missing.</para></summary>
internal sealed class ModuleStandIn
{
    private const string ConstructorName = ".ctor";

    /// <summary>What begins the name of every class's factory half, the standard class's among them.</summary>
    private static readonly string FactoryPrefix = nameof(__FACTORY_BASE)[..^nameof(BASE).Length];

    private readonly MetadataBuilder _metadata = new();
    private readonly Dictionary<string, AssemblyReferenceHandle> _assemblies = new(StringComparer.Ordinal);
    private readonly Dictionary<(EntityHandle Scope, string Namespace, string Name), TypeReferenceHandle> _references = [];
    private readonly Dictionary<(int Encloser, string Namespace, string Name), DeclaredType> _byName = [];
    private readonly List<DeclaredType> _types = [];
    private readonly int _id;

    /// <summary>A type of the absent module: its row in the stand-in, its methods by name and signature, and whether it is a class.</summary>
    private sealed record DeclaredType(int Encloser, string Namespace, string Name, int Row)
    {
        public bool IsClass { get; set; }
        public Dictionary<(string Name, string Signature), byte[]> Methods { get; } = [];
    }

    private readonly IReadOnlySet<(string Namespace, string Name)> _deployed;

    /// <summary>The stand-in <paramref name="id"/> for the assembly <paramref name="name"/>, with nothing in it. <paramref name="deployed"/> are the types that the assembly deployed
    /// under the name does have, when it lacks others: a reference to one of them reaches the type itself, forwarded (ECMA-335 II.22.14) to the assembly
    /// of the name and <see cref="DeployedVersion"/>.</summary>
    public ModuleStandIn(int id, AssemblyName name, IReadOnlySet<(string Namespace, string Name)> deployed) => (_id, Name, _deployed) = (id, name, deployed);

    /// <summary>Whether a reference to the deployed type <paramref name="name"/> reaches it through this stand-in.</summary>
    public bool Forwards(string clrNamespace, string name) => _deployed.Contains((clrNamespace, name));

    /// <summary>The version by which a stand-in names the deployed assembly it stands before. No module has it, so the CLR does not take the stand-in, which has the same name, for the assembly asked for.</summary>
    public static readonly Version DeployedVersion = new(ushort.MaxValue - 1, 0, 0, 0);

    /// <summary>The absent assembly's identity, as a module that names it states it.</summary>
    public AssemblyName Name { get; }

    /// <summary>Add every type and method of the absent module that the module of <paramref name="from"/> needs: those it names, and those a class
    /// of it inherits (<see cref="Inherited"/>). Returns whether the stand-in had them all already: a module met after the stand-in is loaded
    /// can run with it only then.</summary>
    /// <param name="from">The module.</param>
    /// <param name="deployed">The other modules of the application, by assembly name, null for one that is not found.</param>
    /// <exception cref="BadImageFormatException">The module names something a compiled COBOL module declares for no other.</exception>
    public bool Read(MetadataReader from, Func<string, MetadataReader?> deployed)
    {
        bool complete = true;
        DeclaredType? Declared(EntityHandle type)
        {
            if (type.Kind != HandleKind.TypeReference) return null;
            int known = _types.Count;
            var declared = TypeOf(from, (TypeReferenceHandle)type);
            complete &= known == _types.Count;
            return declared;
        }
        void Class(DeclaredType type)
        {
            complete &= type.IsClass;
            type.IsClass = true;
        }
        foreach (var h in from.TypeReferences) Declared(h);
        foreach (var h in from.TypeDefinitions)
            if (from.GetTypeDefinition(h).BaseType is { IsNil: false } super && Declared(super) is { } absent) Class(absent);
        foreach (var h in from.MemberReferences)
        {
            var member = from.GetMemberReference(h);
            if (Declared(member.Parent) is not { } type) continue;
            string name = from.GetString(member.Name);
            if (member.GetKind() != MemberReferenceKind.Method)
                throw new BadImageFormatException($"the field {name} of {type.Namespace}.{type.Name} is named from another module");
            if (name == ConstructorName) Class(type);
            complete &= !Add(type, name, from, member.Signature);
        }
        return complete & !Inherited(from, deployed);
    }

    /// <summary>Declare the method <paramref name="name"/> of <paramref name="type"/>, whose signature a module states. Returns whether it is new.</summary>
    private bool Add(DeclaredType type, string name, MetadataReader from, BlobHandle signature)
    {
        var copy = new BlobBuilder();
        var blob = from.GetBlobReader(signature);
        CopyMethodSignature(from, ref blob, copy);
        byte[] bytes = copy.ToArray();
        return type.Methods.TryAdd((name, Convert.ToHexString(bytes)), bytes);
    }

    /// <summary>Declare what the classes of the module <paramref name="from"/> inherit from the absent module. A class implements each method of its interfaces, by one it
    /// declares or by one it inherits (§2023:9.3.11), and the CLR loads no class that lacks one, so each class of the absent module has every method of the interfaces of
    /// the classes derived from it, at any distance. A method the derived class declares itself is there too, and its own answers. Returns whether any is new.</summary>
    private bool Inherited(MetadataReader from, Func<string, MetadataReader?> deployed)
    {
        bool added = false;
        foreach (var h in from.TypeDefinitions)
        {
            if (AbsentAncestor(from, h, deployed) is not { } ancestor) continue;
            var pending = new Stack<(MetadataReader Module, TypeDefinitionHandle Type)>([(from, h)]);
            while (pending.TryPop(out var next))
                foreach (var implemented in next.Module.GetTypeDefinition(next.Type).GetInterfaceImplementations())
                {
                    if (Definition(next.Module, next.Module.GetInterfaceImplementation(implemented).Interface, deployed) is not { } found) continue;
                    pending.Push(found);
                    foreach (var m in found.Module.GetTypeDefinition(found.Type).GetMethods())
                        if (found.Module.GetMethodDefinition(m) is var method && (method.Attributes & MethodAttributes.Virtual) != 0)
                            added |= Add(ancestor, found.Module.GetString(method.Name), found.Module, method.Signature);
                }
        }
        return added;
    }

    /// <summary>The absent module's class that the class <paramref name="type"/> derives from, through the classes of any module deployed, or null.</summary>
    private DeclaredType? AbsentAncestor(MetadataReader module, TypeDefinitionHandle type, Func<string, MetadataReader?> deployed)
    {
        while (module.GetTypeDefinition(type).BaseType is { IsNil: false } super)
        {
            if (super.Kind == HandleKind.TypeReference && TypeOf(module, (TypeReferenceHandle)super) is { } absent) return absent;
            if (Definition(module, super, deployed) is not { } found) return null;
            (module, type) = found;
        }
        return null;
    }

    /// <summary>The definition of the type <paramref name="h"/> names in <paramref name="module"/>, there or in the module it is of, or null when that is absent.</summary>
    private static (MetadataReader Module, TypeDefinitionHandle Type)? Definition(MetadataReader module, EntityHandle h, Func<string, MetadataReader?> deployed)
    {
        if (h.Kind == HandleKind.TypeDefinition) return (module, (TypeDefinitionHandle)h);
        if (h.Kind != HandleKind.TypeReference) return null;
        var type = module.GetTypeReference((TypeReferenceHandle)h);
        if (type.ResolutionScope.Kind != HandleKind.AssemblyReference
            || deployed(module.GetString(module.GetAssemblyReference((AssemblyReferenceHandle)type.ResolutionScope).Name)) is not { } home) return null;
        string clrNamespace = module.GetString(type.Namespace), name = module.GetString(type.Name);
        foreach (var d in home.TypeDefinitions)
            if (home.GetTypeDefinition(d) is var definition && home.StringComparer.Equals(definition.Name, name) && home.StringComparer.Equals(definition.Namespace, clrNamespace))
                return (home, d);
        return null;
    }

    /// <summary>The stand-in's image, of what <see cref="Read"/> found. Taken once.</summary>
    public MemoryStream Image()
    {
        _metadata.AddModule(0, _metadata.GetOrAddString(Name.Name + ".dll"), _metadata.GetOrAddGuid(Guid.NewGuid()), default, default);
        _metadata.AddAssembly(_metadata.GetOrAddString(Name.Name!), Name.Version ?? NoVersion, _metadata.GetOrAddString(Name.CultureName ?? ""),
            default, default, AssemblyHashAlgorithm.None);
        var runtime = Assembly(typeof(ProgramRegistry).Assembly.GetName());
        TypeReferenceHandle Runtime(string type) => Reference(runtime, typeof(ProgramRegistry).Namespace!, type);

        // The one body: throw ProgramRegistry.ModuleNotAvailable(id).
        var signature = new BlobBuilder();
        new BlobEncoder(signature).MethodSignature().Parameters(1,
            r => r.Type().Type(Reference(Assembly(typeof(Exception).Assembly.GetName()), typeof(Exception).Namespace!, nameof(Exception)), isValueType: false),
            p => p.AddParameter().Type().Int32());
        var code = new InstructionEncoder(new BlobBuilder());
        code.LoadConstantI4(_id);
        code.Call(_metadata.AddMemberReference(Runtime(nameof(ProgramRegistry)), _metadata.GetOrAddString(nameof(ProgramRegistry.ModuleNotAvailable)),
            _metadata.GetOrAddBlob(signature)));
        code.OpCode(ILOpCode.Throw);
        var bodies = new BlobBuilder();
        int body = new MethodBodyStreamEncoder(bodies).AddMethodBody(code);

        if (_deployed.Count > 0)
        {
            var home = Assembly(new AssemblyName { Name = Name.Name, Version = DeployedVersion });
            foreach (var (clrNamespace, name) in _deployed)
                _metadata.AddExportedType(TypeForwarder, _metadata.GetOrAddString(clrNamespace), _metadata.GetOrAddString(name), home, 0);
        }
        var noFields = MetadataTokens.FieldDefinitionHandle(1);
        _metadata.AddTypeDefinition(default, default, _metadata.GetOrAddString("<Module>"), default, noFields, MetadataTokens.MethodDefinitionHandle(1));
        int method = 1;
        foreach (var type in _types)
        {
            // A class of COBOL derives from the standard class BASE, whose instance and factory halves the runtime declares (§2023:16.1).
            EntityHandle super = !type.IsClass ? default(EntityHandle)
                : Runtime(type.Name.StartsWith(FactoryPrefix, StringComparison.Ordinal) ? nameof(__FACTORY_BASE) : nameof(BASE));
            _metadata.AddTypeDefinition(
                (type.Encloser == 0 ? TypeAttributes.Public : TypeAttributes.NestedPublic)
                    | (type.IsClass ? TypeAttributes.Class : TypeAttributes.Interface | TypeAttributes.Abstract),
                _metadata.GetOrAddString(type.Namespace), _metadata.GetOrAddString(type.Name), super, noFields, MetadataTokens.MethodDefinitionHandle(method));
            method += type.Methods.Count;
        }
        foreach (var type in _types)
        {
            foreach (var ((name, _), blob) in type.Methods)
            {
                var declared = _metadata.AddMethodDefinition(
                    MethodAttributes.Public | MethodAttributes.HideBySig
                        | (name == ConstructorName ? MethodAttributes.SpecialName | MethodAttributes.RTSpecialName
                            : new SignatureHeader(blob[0]).IsInstance ? MethodAttributes.Virtual | MethodAttributes.NewSlot
                            : MethodAttributes.Static),
                    MethodImplAttributes.IL, _metadata.GetOrAddString(name), _metadata.GetOrAddBlob(blob), body, MetadataTokens.ParameterHandle(1));
                if (new SignatureHeader(blob[0]).IsGeneric)   // the number of its type parameters is the second item of its signature
                    for (int i = 0; i < ReadArity(blob); i++) _metadata.AddGenericParameter(declared, GenericParameterAttributes.None, _metadata.GetOrAddString("T" + i), i);
            }
            if (type.Encloser != 0)
                _metadata.AddNestedType(MetadataTokens.TypeDefinitionHandle(type.Row), MetadataTokens.TypeDefinitionHandle(type.Encloser));
        }
        var image = new BlobBuilder();
        new ManagedPEBuilder(PEHeaderBuilder.CreateLibraryHeader(), new MetadataRootBuilder(_metadata), bodies).Serialize(image);
        var stream = new MemoryStream();
        image.WriteContentTo(stream);
        stream.Position = 0;
        return stream;
    }

    private static unsafe int ReadArity(byte[] signature)
    {
        fixed (byte* start = signature) return new BlobReader(start + 1, signature.Length - 1).ReadCompressedInteger();
    }

    private const TypeAttributes TypeForwarder = (TypeAttributes)0x00200000;   // ECMA-335 II.23.1.15, tdForwarder

    private static readonly Version NoVersion = new(0, 0, 0, 0);

    private bool IsAbsent(MetadataReader from, AssemblyReferenceHandle h) =>
        from.StringComparer.Equals(from.GetAssemblyReference(h).Name, Name.Name!, ignoreCase: true);

    /// <summary>The absent module's type that <paramref name="h"/> names, declared on first sight, or null for a type of another module and for one the module deployed does have.</summary>
    private DeclaredType? TypeOf(MetadataReader from, TypeReferenceHandle h)
    {
        var type = from.GetTypeReference(h);
        int encloser = 0;
        if (type.ResolutionScope.Kind == HandleKind.TypeReference)
        {
            if (TypeOf(from, (TypeReferenceHandle)type.ResolutionScope) is not { } outer) return null;
            encloser = outer.Row;
        }
        else if (type.ResolutionScope.Kind != HandleKind.AssemblyReference || !IsAbsent(from, (AssemblyReferenceHandle)type.ResolutionScope)
            || _deployed.Contains((from.GetString(type.Namespace), from.GetString(type.Name))))
            return null;
        var key = (encloser, from.GetString(type.Namespace), from.GetString(type.Name));
        if (!_byName.TryGetValue(key, out var declared))
        {
            // The first row is <Module>, and an enclosing type's row precedes its nested types'.
            declared = new DeclaredType(encloser, key.Item2, key.Item3, _types.Count + 2);
            _types.Add(declared);
            _byName.Add(key, declared);
        }
        return declared;
    }

    /// <summary>The type <paramref name="h"/> of the module <paramref name="from"/> names, as the stand-in names it.</summary>
    private EntityHandle Type(MetadataReader from, EntityHandle h)
    {
        switch (h.Kind)
        {
            case HandleKind.TypeReference:
                if (TypeOf(from, (TypeReferenceHandle)h) is { } own) return MetadataTokens.TypeDefinitionHandle(own.Row);
                var reference = from.GetTypeReference((TypeReferenceHandle)h);
                EntityHandle scope = reference.ResolutionScope.Kind switch
                {
                    HandleKind.TypeReference => Type(from, reference.ResolutionScope),
                    HandleKind.AssemblyReference => Assembly(from.GetAssemblyReference((AssemblyReferenceHandle)reference.ResolutionScope).GetAssemblyName()),
                    _ => Assembly(from.GetAssemblyDefinition().GetAssemblyName()),
                };
                return Reference(scope, from.GetString(reference.Namespace), from.GetString(reference.Name));
            case HandleKind.TypeDefinition:   // the absent module names a type of the module that names it
                var definition = from.GetTypeDefinition((TypeDefinitionHandle)h);
                EntityHandle encloser = definition.GetDeclaringType() is { IsNil: false } outer ? Type(from, outer)
                    : Assembly(from.GetAssemblyDefinition().GetAssemblyName());
                return Reference(encloser, from.GetString(definition.Namespace), from.GetString(definition.Name));
            default:
                throw new BadImageFormatException($"a signature names a type by a {h.Kind}");
        }
    }

    private AssemblyReferenceHandle Assembly(AssemblyName name)
    {
        if (!_assemblies.TryGetValue(name.FullName, out var h))
            _assemblies.Add(name.FullName, h = _metadata.AddAssemblyReference(_metadata.GetOrAddString(name.Name!), name.Version ?? NoVersion,
                _metadata.GetOrAddString(name.CultureName ?? ""), name.GetPublicKeyToken() is { Length: > 0 } token ? _metadata.GetOrAddBlob(token) : default,
                default, default));
        return h;
    }

    private TypeReferenceHandle Reference(EntityHandle scope, string clrNamespace, string name)
    {
        if (!_references.TryGetValue((scope, clrNamespace, name), out var h))
            _references.Add((scope, clrNamespace, name),
                h = _metadata.AddTypeReference(scope, _metadata.GetOrAddString(clrNamespace), _metadata.GetOrAddString(name)));
        return h;
    }

    /// <summary>Copy a method signature (ECMA-335 II.23.2.1, II.23.2.2), each type in it as the stand-in names it, so two modules'
    /// signatures of one method are the same bytes.</summary>
    private void CopyMethodSignature(MetadataReader from, ref BlobReader r, BlobBuilder w)
    {
        var header = r.ReadSignatureHeader();
        w.WriteByte(header.RawValue);
        if (header.IsGeneric) w.WriteCompressedInteger(r.ReadCompressedInteger());
        int parameters = r.ReadCompressedInteger();
        w.WriteCompressedInteger(parameters);
        for (int i = 0; i <= parameters; i++) CopyType(from, ref r, w);
    }

    /// <summary>Copy one type of a signature (ECMA-335 II.23.2.12), with the custom modifiers before it.</summary>
    private void CopyType(MetadataReader from, ref BlobReader r, BlobBuilder w)
    {
        while (true)
        {
            int code = r.ReadCompressedInteger();
            w.WriteCompressedInteger(code);
            switch ((SignatureTypeCode)code)
            {
                case SignatureTypeCode.Pointer or SignatureTypeCode.ByReference or SignatureTypeCode.SZArray or SignatureTypeCode.Pinned:
                    continue;   // the type it is of follows
                case SignatureTypeCode.RequiredModifier or SignatureTypeCode.OptionalModifier:
                    CopyToken(from, ref r, w);
                    continue;
                case SignatureTypeCode.GenericTypeParameter or SignatureTypeCode.GenericMethodParameter:
                    w.WriteCompressedInteger(r.ReadCompressedInteger());
                    return;
                case SignatureTypeCode.GenericTypeInstance:
                    CopyType(from, ref r, w);
                    int arguments = r.ReadCompressedInteger();
                    w.WriteCompressedInteger(arguments);
                    for (int i = 0; i < arguments; i++) CopyType(from, ref r, w);
                    return;
                case SignatureTypeCode.Array:
                    CopyType(from, ref r, w);
                    w.WriteCompressedInteger(r.ReadCompressedInteger());
                    int sizes = r.ReadCompressedInteger();
                    w.WriteCompressedInteger(sizes);
                    for (int i = 0; i < sizes; i++) w.WriteCompressedInteger(r.ReadCompressedInteger());
                    int bounds = r.ReadCompressedInteger();
                    w.WriteCompressedInteger(bounds);
                    for (int i = 0; i < bounds; i++) w.WriteCompressedSignedInteger(r.ReadCompressedSignedInteger());
                    return;
                case SignatureTypeCode.FunctionPointer:
                    CopyMethodSignature(from, ref r, w);
                    return;
                default:
                    if (code is (int)SignatureTypeKind.Class or (int)SignatureTypeKind.ValueType) CopyToken(from, ref r, w);
                    return;   // else a primitive type, which is its code
            }
        }
    }

    private void CopyToken(MetadataReader from, ref BlobReader r, BlobBuilder w) =>
        w.WriteCompressedInteger(CodedIndex.TypeDefOrRefOrSpec(Type(from, r.ReadTypeHandle())));
}
