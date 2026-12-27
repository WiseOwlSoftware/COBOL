// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;

namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>Whether the module is launched or loaded.</summary>
public enum IlModuleKind
{
    /// <summary>A console application: it has an entry point.</summary>
    ConsoleApplication,
    /// <summary>A library: nothing launches it.</summary>
    Library,
}

/// <summary>A source document the PDB names.</summary>
/// <param name="Name">The document's name as the PDB records it (relative to the compilation's document root, with '/').</param>
public sealed record IlDocument(string Name)
{
    /// <summary>The PDB's language id for COBOL (the CorSym language GUID <c>CorSym_LanguageType_Cobol</c>): every
    /// document of a COBOL compilation is COBOL source, so a writer states this one value.</summary>
    public static Guid CobolLanguage { get; } = new("AF046CD3-D0E1-11D2-977C-00A0C9B4D50C");
}

/// <summary>One import of a portable PDB import scope (Portable PDB v1.0, ImportScope table, "Imports blob"): what a debugger's
/// expression evaluator resolves a simple name against where the code that names it stands.</summary>
public abstract record IlImport;

/// <summary>The import of a namespace (C# <c>using N;</c>; the blob's <c>ImportNamespace</c>, kind 1).</summary>
/// <param name="Namespace">The namespace's full name.</param>
public sealed record IlNamespaceImport(string Namespace) : IlImport;

/// <summary>The import of one type under an alias (C# <c>using A = T;</c>; the blob's <c>AliasType</c>, kind 9).</summary>
/// <param name="Alias">The alias.</param>
/// <param name="Type">The type it names, which the PE's metadata names by a TypeDef, TypeRef or TypeSpec token.</param>
public sealed record IlTypeAliasImport(string Alias, IlNamedType Type) : IlImport;

/// <summary>
/// An import scope (Portable PDB v1.0, ImportScope table): its imports and the scope that encloses it, the root having none. The
/// chain from a method's scope to the root is the lexical nesting the method's code stands in, innermost first, as a C#
/// compiler writes it: the root holds the module's own imports, then the compilation unit's, then one scope per segment of
/// the namespace the code is declared in (Roslyn writes <c>namespace A.B;</c> as A's scope and B's inside it). Every local
/// scope of a method names the innermost (<see cref="IlModule.ImportScope"/>).
/// </summary>
public sealed class IlImportScope
{
    /// <summary>A scope inside <paramref name="parent"/> (null for the root) holding <paramref name="imports"/>, in order.</summary>
    public IlImportScope(IlImportScope? parent, ImmutableArray<IlImport> imports)
    {
        Parent = parent;
        Imports = imports.IsDefault ? [] : imports;
    }

    /// <summary>The enclosing scope; null for the root.</summary>
    public IlImportScope? Parent { get; }

    /// <summary>The imports, in the order they are written.</summary>
    public ImmutableArray<IlImport> Imports { get; }

    /// <summary>The chain from the root to this scope, the root first: the order a writer adds the rows in (a parent precedes its child).</summary>
    public IReadOnlyList<IlImportScope> FromRoot()
    {
        var chain = new List<IlImportScope>();
        for (IlImportScope? s = this; s is not null; s = s.Parent) chain.Add(s);
        chain.Reverse();
        return chain;
    }
}

/// <summary>
/// One assembly as the writer seam states it: the definitions in
/// the order they are to be written, every reference interned, every method body finished (<see cref="IlBody"/>). The
/// lowering builds it; a writer (<see cref="IIlWriter"/>) reads it and changes nothing. The same object is handed to
/// both writers by the differential, so anything that differs between their outputs is a writer's doing.
/// </summary>
public sealed class IlModule
{
    private readonly List<IlTypeDef> _types = [];
    private readonly List<IlAttribute> _assemblyAttributes = [];
    private readonly List<IlDocument> _documents = [];
    private readonly Dictionary<string, IlDocument> _documentByName = new(StringComparer.Ordinal);
    private readonly Dictionary<string, IlAssemblyRef> _assemblies = new(StringComparer.Ordinal);
    private readonly Dictionary<(object Scope, string Namespace, string Name), IlTypeRef> _typeRefs = [];
    private readonly Dictionary<IlType, IlArrayType> _arrays = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<IlType, IlByRefType> _byRefs = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<ShapeKey, object> _shapes = [];
    private IlAssemblyRef? _coreLibrary;
    private IlMethodDef? _entryPoint;
    private IlImportScope? _importScope;
    private IlFinishedModule? _finished;

    /// <summary>A module named <paramref name="assemblyName"/>.</summary>
    /// <param name="assemblyName">The assembly's simple name; the module is <c>&lt;name&gt;.dll</c>.</param>
    /// <param name="kind">Launched or loaded.</param>
    public IlModule(string assemblyName, IlModuleKind kind)
    {
        AssemblyName = assemblyName;
        Kind = kind;
    }

    /// <summary>The assembly's simple name.</summary>
    public string AssemblyName { get; }

    /// <summary>The module's name in its Module row: the file name the assembly is deployed under.</summary>
    public string ModuleName => AssemblyName + ".dll";

    /// <summary>The assembly's version: 0.0.0.0 unless the compilation states one.</summary>
    public Version AssemblyVersion
    {
        get => _assemblyVersion;
        set
        {
            ThrowIfFinished();
            _assemblyVersion = value;
        }
    }

    private Version _assemblyVersion = new(0, 0, 0, 0);

    /// <summary>Launched or loaded.</summary>
    public IlModuleKind Kind { get; }

    /// <summary>The assembly that defines the built-in types (System.Runtime of the reference assemblies). A writer
    /// names a built-in type through a TypeRef into it (namespace System, the type's CLR name) wherever an instruction,
    /// an exception clause or a member's parent names that type as a token: ECMA-335 II.23.2.14 has no TypeSpec form for
    /// one. Null when the module never does; a writer that meets such a site with none throws.</summary>
    public IlAssemblyRef? CoreLibrary
    {
        get => _coreLibrary;
        set
        {
            ThrowIfFinished();
            _coreLibrary = value;
        }
    }

    /// <summary>The method a launch starts at; required of a <see cref="IlModuleKind.ConsoleApplication"/>, null for a library.</summary>
    public IlMethodDef? EntryPoint
    {
        get => _entryPoint;
        set
        {
            ThrowIfFinished();
            _entryPoint = value;
        }
    }

    /// <summary>The import scope every local scope of every method body names (<see cref="IlImportScope"/>): the innermost of
    /// the chain the module's types are declared in. A writer adds the chain's rows, root first, once some body has a local
    /// scope. Null: the PDB holds no import scope but an empty root, which every local scope then names.</summary>
    public IlImportScope? ImportScope
    {
        get => _importScope;
        set
        {
            ThrowIfFinished();
            _importScope = value;
        }
    }

    /// <summary>What the types the module references state that the type loader reads (<see cref="ReferencedTypeShapes"/>): the classes and interfaces
    /// its own types extend and implement, so <see cref="Finish"/> refuses a type the runtime would not load (<see cref="IlTypeLoadRules"/>). The IL emitter states the
    /// compilation's references. Null: the module states nothing of them, and the type-load rules hold its types only to what the module itself defines (a
    /// referenced interface then demands nothing, and a referenced base class may supply any method).</summary>
    internal ReferencedTypeShapes? ReferencedTypes
    {
        get => _referencedTypes;
        set
        {
            ThrowIfFinished();
            _referencedTypes = value;
        }
    }

    private ReferencedTypeShapes? _referencedTypes;

    /// <summary>The PDB's file name as the assembly's debug directory names it: the assembly's name with <c>.pdb</c>, never
    /// a path, so the assembly's bytes do not depend on where it is written. A back end writes the PDB under this name
    /// beside the assembly (the assembly's name is the output file's base name).</summary>
    public string PdbFileName => AssemblyName + ".pdb";

    /// <summary>
    /// Check the module once and freeze it: <see cref="IlModuleValidator"/> runs here and nowhere else,
    /// and its success is the only way to the <see cref="IlFinishedModule"/> a writer (<see cref="IIlWriter"/>) accepts.
    /// After it every mutator of this module and of the types, fields and methods it defines throws, so the module a
    /// writer reads is the module that was checked. A second call returns the same finished module.
    /// </summary>
    public IlFinishedModule Finish()
    {
        if (_finished is not null) return _finished;
        _finished = new IlFinishedModule(this, IlModuleValidator.Validate(this));
        return _finished;
    }

    /// <summary>Refuse a change once the module is finished.</summary>
    internal void ThrowIfFinished()
    {
        if (_finished is not null)
            throw new IlModelException($"the module {AssemblyName} is finished; a finished module and what it defines do not change");
    }

    /// <summary>The top-level types, in the order they are written. The <c>&lt;Module&gt;</c> type is the writer's own.</summary>
    public IReadOnlyList<IlTypeDef> Types => _types;

    /// <summary>The assembly's custom attributes, in order.</summary>
    public IReadOnlyList<IlAttribute> AssemblyAttributes => _assemblyAttributes;

    /// <summary>The source documents a sequence point of this module may name, in first-use order. Marking a point asks for its document, and a statement
    /// with no code leaves none, so the documents the PDB lists are the finished module's (<see cref="IlFinishedModule.Documents"/>).</summary>
    public IReadOnlyList<IlDocument> Documents => _documents;

    /// <summary>The assemblies referenced, in first-use order.</summary>
    public IReadOnlyCollection<IlAssemblyRef> AssemblyReferences => _assemblies.Values;

    /// <summary>Define a top-level type.</summary>
    public IlTypeDef DefineType(string @namespace, string name, TypeAttributes flags, IlType? baseType, bool isValueType = false)
    {
        ThrowIfFinished();
        var type = new IlTypeDef(this, null, @namespace, name, flags, baseType, isValueType);
        _types.Add(type);
        return type;
    }

    /// <summary>Attach a custom attribute to the assembly.</summary>
    public void AddAssemblyAttribute(IlAttribute attribute)
    {
        ThrowIfFinished();
        _assemblyAttributes.Add(attribute);
    }

    /// <summary>The assembly's strong name: a writer gives the assembly its public key and leaves room for its signature. Null for none.</summary>
    public StrongName? StrongName
    {
        get => _strongName;
        set
        {
            ThrowIfFinished();
            _strongName = value;
        }
    }

    private StrongName? _strongName;

    /// <summary>The files the assembly carries, in order.</summary>
    public IReadOnlyList<AssemblyResource> Resources => _resources;

    /// <summary>Give the assembly a file to carry.</summary>
    public void AddResource(AssemblyResource resource)
    {
        ThrowIfFinished();
        _resources.Add(resource);
    }

    private readonly List<AssemblyResource> _resources = [];

    /// <summary>The document named <paramref name="name"/>: one object per name.</summary>
    public IlDocument Document(string name)
    {
        ThrowIfFinished();
        if (!_documentByName.TryGetValue(name, out IlDocument? document))
        {
            document = new IlDocument(name);
            _documentByName.Add(name, document);
            _documents.Add(document);
        }
        return document;
    }

    /// <summary>The reference to the assembly <paramref name="name"/>: one object per name. Naming it again with another
    /// version or token is a defect and throws (one compilation references one identity of an assembly).</summary>
    public IlAssemblyRef AssemblyRef(string name, Version version, ImmutableArray<byte> publicKeyToken)
    {
        ThrowIfFinished();
        if (_assemblies.TryGetValue(name, out IlAssemblyRef? existing))
        {
            if (existing.Version != version || !existing.PublicKeyToken.AsSpan().SequenceEqual(publicKeyToken.AsSpan()))
                throw new IlModelException($"the assembly {name} is referenced as {existing.DisplayName} and again with another identity");
            return existing;
        }
        var made = new IlAssemblyRef(name, version, publicKeyToken);
        _assemblies.Add(name, made);
        return made;
    }

    /// <summary>The reference to the top-level type <paramref name="namespace"/>.<paramref name="name"/> of <paramref name="assembly"/>.</summary>
    public IlTypeRef TypeRef(IlAssemblyRef assembly, string @namespace, string name, bool isValueType) =>
        InternTypeRef(assembly, assembly, null, @namespace, name, isValueType);

    /// <summary>The reference to the type <paramref name="name"/> nested in <paramref name="enclosing"/>.</summary>
    public IlTypeRef TypeRef(IlTypeRef enclosing, string name, bool isValueType) =>
        InternTypeRef(enclosing, enclosing.Assembly, enclosing, "", name, isValueType);

    private IlTypeRef InternTypeRef(object scope, IlAssemblyRef assembly, IlTypeRef? enclosing, string @namespace, string name, bool isValueType)
    {
        ThrowIfFinished();
        if (_typeRefs.TryGetValue((scope, @namespace, name), out IlTypeRef? existing))
        {
            if (existing.IsValueType != isValueType)
                throw new IlModelException($"{existing} is referenced as a value type and as a reference type");
            return existing;
        }
        var made = new IlTypeRef(assembly, enclosing, @namespace, name, isValueType);
        _typeRefs.Add((scope, @namespace, name), made);
        return made;
    }

    /// <summary>The array type <c><paramref name="element"/>[]</c>.</summary>
    public IlArrayType ArrayOf(IlType element)
    {
        ThrowIfFinished();
        if (!_arrays.TryGetValue(element, out IlArrayType? array))
            _arrays.Add(element, array = new IlArrayType(element));
        return array;
    }

    /// <summary>The managed-pointer type <c>ref <paramref name="element"/></c>.</summary>
    public IlByRefType ByRef(IlType element)
    {
        ThrowIfFinished();
        if (element is IlByRefType) throw new IlModelException("a managed pointer to a managed pointer is not a CLI type");
        if (!_byRefs.TryGetValue(element, out IlByRefType? byRef))
            _byRefs.Add(element, byRef = new IlByRefType(element));
        return byRef;
    }

    /// <summary>The type <paramref name="element"/> under the custom modifier <paramref name="modifier"/>.</summary>
    public IlModifiedType Modified(IlType element, IlNamedType modifier, bool required)
    {
        ThrowIfFinished();
        var key = new ShapeKey(ShapeKind.Modified, element, null, "", required, 0, [modifier]);
        if (!_shapes.TryGetValue(key, out object? made))
            _shapes.Add(key, made = new IlModifiedType(element, modifier, required));
        return (IlModifiedType)made;
    }

    /// <summary>The generic type <paramref name="definition"/> instantiated over <paramref name="arguments"/>.</summary>
    public IlGenericInstanceType Generic(IlNamedType definition, params ImmutableArray<IlType> arguments)
    {
        ThrowIfFinished();
        if (arguments.IsDefaultOrEmpty) throw new IlModelException($"{definition} instantiated over no type argument");
        var key = new ShapeKey(ShapeKind.GenericType, definition, null, "", false, 0, arguments);
        if (!_shapes.TryGetValue(key, out object? made))
            _shapes.Add(key, made = new IlGenericInstanceType(definition, arguments));
        return (IlGenericInstanceType)made;
    }

    /// <summary>The reference to the method <paramref name="name"/> of <paramref name="declaringType"/> with exactly
    /// <paramref name="signature"/> (as its definition states it: open over <see cref="IlGenericParameterType"/>s for a
    /// member of a generic type or a generic method).</summary>
    public IlMethodRef MethodRef(IlType declaringType, string name, IlMethodSignature signature)
    {
        ThrowIfFinished();
        if (declaringType is IlTypeDef)
            throw new IlModelException($"{declaringType}::{name} is defined by this module: name the definition, not a reference to it");
        var key = new ShapeKey(ShapeKind.Method, declaringType, signature.ReturnType, name, signature.HasThis, signature.GenericArity, signature.Parameters);
        if (!_shapes.TryGetValue(key, out object? made))
            _shapes.Add(key, made = new IlMethodRef(declaringType, name, signature));
        return (IlMethodRef)made;
    }

    /// <summary>The generic method <paramref name="definition"/> instantiated over <paramref name="arguments"/>.</summary>
    public IlMethodInstance MethodInstance(IlMethod definition, params ImmutableArray<IlType> arguments)
    {
        ThrowIfFinished();
        if (definition is IlMethodInstance) throw new IlModelException($"{definition} is already instantiated");
        if (definition.Signature.GenericArity == 0) throw new IlModelException($"{definition} is not a generic method, and only a generic method is instantiated");
        if (arguments.IsDefault || arguments.Length != definition.Signature.GenericArity)
            throw new IlModelException($"{definition} takes {definition.Signature.GenericArity} type arguments");
        var key = new ShapeKey(ShapeKind.MethodInstance, definition, null, "", false, 0, arguments);
        if (!_shapes.TryGetValue(key, out object? made))
            _shapes.Add(key, made = new IlMethodInstance(definition, arguments));
        return (IlMethodInstance)made;
    }

    /// <summary>The reference to the field <paramref name="name"/> of <paramref name="declaringType"/>.</summary>
    public IlFieldRef FieldRef(IlType declaringType, string name, IlType fieldType)
    {
        ThrowIfFinished();
        if (declaringType is IlTypeDef)
            throw new IlModelException($"{declaringType}::{name} is defined by this module: name the definition, not a reference to it");
        var key = new ShapeKey(ShapeKind.Field, declaringType, fieldType, name, false, 0, []);
        if (!_shapes.TryGetValue(key, out object? made))
            _shapes.Add(key, made = new IlFieldRef(declaringType, name, fieldType));
        return (IlFieldRef)made;
    }

    private enum ShapeKind : byte { GenericType, Method, MethodInstance, Field, Modified }

    /// <summary>The identity of a composed reference: its parts compared by reference (each part is itself interned), so two
    /// requests for one shape find one object.</summary>
    private readonly struct ShapeKey(ShapeKind kind, object head, IlType? second, string name, bool hasThis, int arity, ImmutableArray<IlType> types)
        : IEquatable<ShapeKey>
    {
        private readonly ShapeKind _kind = kind;
        private readonly object _head = head;
        private readonly IlType? _second = second;
        private readonly string _name = name;
        private readonly bool _hasThis = hasThis;
        private readonly int _arity = arity;
        private readonly ImmutableArray<IlType> _types = types.IsDefault ? [] : types;

        public bool Equals(ShapeKey other)
        {
            if (_kind != other._kind || !ReferenceEquals(_head, other._head) || !ReferenceEquals(_second, other._second)
                || _hasThis != other._hasThis || _arity != other._arity || _types.Length != other._types.Length
                || !string.Equals(_name, other._name, StringComparison.Ordinal))
                return false;
            for (int i = 0; i < _types.Length; i++)
                if (!ReferenceEquals(_types[i], other._types[i])) return false;
            return true;
        }

        public override bool Equals(object? obj) => obj is ShapeKey other && Equals(other);

        public override int GetHashCode()
        {
            var hash = new HashCode();
            hash.Add((byte)_kind);
            hash.Add(System.Runtime.CompilerServices.RuntimeHelpers.GetHashCode(_head));
            hash.Add(_name, StringComparer.Ordinal);
            hash.Add(_types.Length);
            foreach (IlType t in _types) hash.Add(System.Runtime.CompilerServices.RuntimeHelpers.GetHashCode(t));
            return hash.ToHashCode();
        }
    }
}

/// <summary>A custom attribute: its constructor and its arguments as typed values (ECMA-335 II.23.3). A writer encodes the
/// blob from these alone; it never resolves an assembly to learn an argument's type.</summary>
/// <param name="Constructor">The attribute's constructor.</param>
/// <param name="FixedArguments">One value per constructor parameter, in order.</param>
/// <param name="NamedArguments">The named arguments, in order.</param>
public sealed record IlAttribute(IlMethod Constructor, ImmutableArray<IlAttributeValue> FixedArguments, ImmutableArray<IlAttributeNamedArgument> NamedArguments);

/// <summary>A named argument of a custom attribute.</summary>
/// <param name="IsField">A field; false for a property.</param>
/// <param name="Name">The field's or the property's name.</param>
/// <param name="Value">Its value, which states its type.</param>
public sealed record IlAttributeNamedArgument(bool IsField, string Name, IlAttributeValue Value);

/// <summary>A custom-attribute argument: a value with the type the blob must state for it.</summary>
public abstract record IlAttributeValue;

/// <summary>A built-in value: a boolean, a character, an integer, a float or a string (null allowed for a string).</summary>
/// <param name="Kind">The built-in type; never <see cref="IlPrimitive.Void"/>, <see cref="IlPrimitive.Object"/>,
/// <see cref="IlPrimitive.IntPtr"/> or <see cref="IlPrimitive.UIntPtr"/>.</param>
/// <param name="Value">The value, boxed as the CLR type <paramref name="Kind"/> names.</param>
public sealed record IlAttributePrimitive(IlPrimitive Kind, object? Value) : IlAttributeValue;

/// <summary>An enumeration value. It carries the enumeration's underlying type, so no writer loads the enumeration's
/// assembly to encode it (Mono.Cecil would).</summary>
/// <param name="EnumType">The enumeration.</param>
/// <param name="Underlying">Its underlying integer type.</param>
/// <param name="Value">The value, widened.</param>
public sealed record IlAttributeEnum(IlNamedType EnumType, IlPrimitive Underlying, long Value) : IlAttributeValue
{
    /// <summary>The enumeration's name as an attribute blob spells it (ECMA-335 II.23.3, a SerString of the type's
    /// canonical name): the full name, '+' between a nested type and its encloser, and for a type of another assembly
    /// ", " and that assembly's display name. The one spelling both writers write.</summary>
    public string SerializedTypeName => EnumType switch
    {
        IlTypeRef reference => $"{reference.FullName}, {TopLevel(reference).Assembly.DisplayName}",
        _ => EnumType.FullName,
    };

    private static IlTypeRef TopLevel(IlTypeRef type)
    {
        while (type.Enclosing is { } enclosing) type = enclosing;
        return type;
    }
}

/// <summary>An array value (<c>string[]</c>, <c>char[]</c>, an array of an enumeration).</summary>
/// <param name="Element">The element type: a prototype value of it (its own value is not read), so an enumeration
/// element states its underlying type the same way a scalar does.</param>
/// <param name="Elements">The elements; a default array is the null array.</param>
public sealed record IlAttributeArray(IlAttributeValue Element, ImmutableArray<IlAttributeValue> Elements) : IlAttributeValue;

/// <summary>
/// A module that passed <see cref="IlModuleValidator"/> and is never changed again: the one thing a writer
/// (<see cref="IIlWriter"/>) accepts, made only by <see cref="IlModule.Finish"/>. It states the module read-only; the
/// types, fields and methods it lists refuse every change, so what a writer reads is what was checked. A writer that
/// needs to intern does so in its own tables.
/// </summary>
public sealed class IlFinishedModule
{
    private readonly IlModule _module;

    internal IlFinishedModule(IlModule module, IReadOnlyList<IlDocument> documents) => (_module, Documents) = (module, documents);

    /// <summary>The assembly's simple name.</summary>
    public string AssemblyName => _module.AssemblyName;

    /// <summary>The module's name in its Module row.</summary>
    public string ModuleName => _module.ModuleName;

    /// <summary>The assembly's version.</summary>
    public Version AssemblyVersion => _module.AssemblyVersion;

    /// <summary>Launched or loaded.</summary>
    public IlModuleKind Kind => _module.Kind;

    /// <summary>The assembly that defines the built-in types (<see cref="IlModule.CoreLibrary"/>).</summary>
    public IlAssemblyRef? CoreLibrary => _module.CoreLibrary;

    /// <summary>The method a launch starts at; null for a library.</summary>
    public IlMethodDef? EntryPoint => _module.EntryPoint;

    /// <summary>The PDB's file name as the debug directory names it (<see cref="IlModule.PdbFileName"/>).</summary>
    public string PdbFileName => _module.PdbFileName;

    /// <summary>The import scope every local scope names (<see cref="IlModule.ImportScope"/>); null for an empty root.</summary>
    public IlImportScope? ImportScope => _module.ImportScope;

    /// <summary>The top-level types, in the order they are written.</summary>
    public IReadOnlyList<IlTypeDef> Types => _module.Types;

    /// <summary>The assembly's custom attributes, in order.</summary>
    public IReadOnlyList<IlAttribute> AssemblyAttributes => _module.AssemblyAttributes;

    /// <summary>The assembly's strong name, or null.</summary>
    public StrongName? StrongName => _module.StrongName;

    /// <summary>The files the assembly carries, in order.</summary>
    public IReadOnlyList<AssemblyResource> Resources => _module.Resources;

    /// <summary>The source documents the bodies' sequence points name, in first-use order: what the PDB lists, as the C# compiler's does. A document the module
    /// holds and no point names is a source file whose statements have no code (a library text whose one statement is CONTINUE).</summary>
    public IReadOnlyList<IlDocument> Documents { get; }

    /// <summary>The assemblies referenced, in first-use order.</summary>
    public IReadOnlyCollection<IlAssemblyRef> AssemblyReferences => _module.AssemblyReferences;
}

/// <summary>
/// The writer seam. A writer serializes one
/// <see cref="IlFinishedModule"/> to a PE image and, when asked, a portable PDB that the image's debug directory names
/// <see cref="IlFinishedModule.PdbFileName"/>. It writes exactly what the module states: every instruction in the form
/// given (<see cref="IlBody"/>), every body under the header form given (<see cref="IlBody.TinyHeader"/>), every definition
/// in the order given, the max stack given, the exception clauses and local scopes in the order given. It chooses
/// nothing. The module has passed <see cref="IlModuleValidator"/>, so a writer refuses only what its own library forces
/// (an <see cref="IlModelException"/>, never an omission). Two writers given one module produce assemblies that decode to
/// the same metadata and IL (the differential, <c>CilWriterDifferentialTests</c>); only heap order and identifiers may
/// differ. The output is deterministic: one module gives the same bytes on every run.
/// </summary>
public interface IIlWriter
{
    /// <summary>Write <paramref name="module"/>.</summary>
    /// <param name="module">The finished module.</param>
    /// <param name="pe">Receives the PE image.</param>
    /// <param name="pdb">Receives the portable PDB; null for none (the image then has no debug directory).</param>
    void Write(IlFinishedModule module, Stream pe, Stream? pdb);
}
