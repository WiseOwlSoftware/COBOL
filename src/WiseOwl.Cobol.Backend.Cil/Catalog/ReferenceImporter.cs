// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Catalog;

/// <summary>
/// ⛔ THE ONE WAY A LOWERED MODULE NAMES A TYPE OR MEMBER IT DOES NOT DEFINE (kb/Work PB6834): from an entry of the
/// generated catalogue <see cref="RuntimeMembers"/>, by its canonical signature text (<see cref="SignatureReader"/>). No
/// reflection object is read: a lowering holds <see cref="TypeEntry"/> and <see cref="MemberEntry"/> values, a runtime member's
/// entry exists only when the runtime marks it <c>[GeneratedCodeCallable]</c> (so a member removed or re-shaped there stops the
/// compiler's build), and a base-library member's only when the manifest names a member the references define.
/// <para><b>Assembly identity.</b> A reference names the REFERENCE assembly the compiled program binds against
/// (<see cref="AssemblyPackager.ReferenceAssemblyPaths"/>, and the runtime at <see cref="AssemblyPackager.RuntimePath"/>) by the
/// simple name its entry states (the generator compiled against the same reference assemblies). An assembly of the external repository
/// (<c>BackendOptions.RepositoryReferences</c>, DESIGN-external-repository §10.2) is named at the identity its own file states, as Roslyn
/// references it. An assembly with no path is refused loudly.</para>
/// </summary>
internal sealed class ReferenceImporter
{
    private const string CoreLibraryReference = "System.Runtime";

    private readonly IlModule _module;
    private readonly Dictionary<string, string> _referencePaths;
    private readonly Dictionary<string, IlAssemblyRef> _assemblies = [];
    private readonly Dictionary<string, IlType> _types = [];

    /// <summary>Each member's shape, read once from its signature text: a program names the same few members thousands of times, and the shape is a function of the
    /// text and this module (every reference it holds is the module's interned one), so a second reading would only make the same references again (kb/Work PB7254).</summary>
    private readonly Dictionary<string, SignatureReader.MemberShape> _members = new(StringComparer.Ordinal);

    /// <summary>An importer into <paramref name="module"/>; it names the module's core library. <paramref name="repositoryAssemblies"/> are the external repository's
    /// assemblies the module names a type of, by simple name (<see cref="ReferencedAssemblyCatalog.AssemblyName"/>) to file.</summary>
    public ReferenceImporter(IlModule module, IReadOnlyDictionary<string, string>? repositoryAssemblies = null)
    {
        _module = module;
        _referencePaths = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);   // not a COBOL word: an assembly's simple name
        foreach (string path in AssemblyPackager.ReferenceAssemblyPaths)
            _referencePaths[Path.GetFileNameWithoutExtension(path)] = path;
        _referencePaths[Path.GetFileNameWithoutExtension(AssemblyPackager.RuntimePath)] = AssemblyPackager.RuntimePath;
        foreach ((string name, string path) in repositoryAssemblies ?? new Dictionary<string, string>())
            if (!_referencePaths.TryAdd(name, path))
                throw new IlModelException($"the external repository's assembly {path} has the simple name {name}, which a framework or runtime assembly has");
        module.CoreLibrary = AssemblyOf(CoreLibraryReference);
    }

    /// <summary>The file of each assembly the module may reference, by its simple name: the framework's reference assemblies, the runtime and the external
    /// repository's assemblies.</summary>
    public IReadOnlyDictionary<string, string> AssemblyPaths => _referencePaths;

    /// <summary>The module's reference to <paramref name="type"/>; a generic definition is instantiated over <paramref name="arguments"/>,
    /// exactly as many as the arity its text states (none for a non-generic type), else <see cref="IlModelException"/>.</summary>
    public IlType Type(TypeEntry type, params IlType[] arguments)
    {
        IlType definition = Definition(type);
        return Instantiate(definition, [.. arguments], type.Signature);
    }

    /// <summary>The module's reference to the named type <paramref name="type"/>: its definition, never a constructed generic.</summary>
    public IlNamedType Named(TypeEntry type) => Named(Definition(type));

    /// <summary>The module's reference to <paramref name="method"/> (a method or constructor): of a member of a generic type,
    /// over <paramref name="declaringArguments"/>; of a generic method, instantiated over <paramref name="methodArguments"/>.</summary>
    public IlMethod Method(MemberEntry method, ImmutableArray<IlType> declaringArguments = default, ImmutableArray<IlType> methodArguments = default)
    {
        SignatureReader.MemberShape shape = Shape(method);
        if (shape.Signature is null) throw new IlModelException($"{method.Signature} is a field, not a method");
        IlType declaring = Instantiate(shape.Declaring, declaringArguments, method.Signature);
        IlMethod made = _module.MethodRef(declaring, shape.Name, shape.Signature);
        return methodArguments.IsDefaultOrEmpty ? made : _module.MethodInstance(made, methodArguments);
    }

    /// <summary>The module's reference to the field <paramref name="field"/> (of a generic type, over <paramref name="declaringArguments"/>).</summary>
    public IlFieldRef Field(MemberEntry field, ImmutableArray<IlType> declaringArguments = default)
    {
        SignatureReader.MemberShape shape = Shape(field);
        if (shape.FieldType is null) throw new IlModelException($"{field.Signature} is a method, not a field");
        IlType declaring = Instantiate(shape.Declaring, declaringArguments, field.Signature);
        return _module.FieldRef(declaring, shape.Name, shape.FieldType);
    }

    /// <summary>The signature of <paramref name="method"/> as its definition states it.</summary>
    public IlMethodSignature Signature(MemberEntry method) =>
        Shape(method).Signature ?? throw new IlModelException($"{method.Signature} is a field, not a method");

    /// <summary>The reference to the assembly named <paramref name="simpleName"/>, at the identity of its reference assembly.</summary>
    internal IlAssemblyRef AssemblyOf(string simpleName)
    {
        if (_assemblies.TryGetValue(simpleName, out IlAssemblyRef? made)) return made;
        if (!_referencePaths.TryGetValue(simpleName, out string? path))
            throw new IlModelException($"no reference assembly names the types of {simpleName}: a compiled program cannot bind to it");
        AssemblyName name = AssemblyName.GetAssemblyName(path);
        made = _module.AssemblyRef(name.Name ?? simpleName, name.Version ?? new Version(0, 0, 0, 0), [.. name.GetPublicKeyToken() ?? []]);
        _assemblies.Add(simpleName, made);
        return made;
    }

    private SignatureReader.MemberShape Shape(MemberEntry member) => Shape(member.Signature);

    /// <summary>The shape of the member whose canonical signature text is <paramref name="signature"/> (a catalogue entry's, or a member another assembly's
    /// metadata states), read once per module.</summary>
    internal SignatureReader.MemberShape Shape(string signature)
    {
        if (!_members.TryGetValue(signature, out SignatureReader.MemberShape? shape))
            _members.Add(signature, shape = SignatureReader.Member(this, _module, signature));
        return shape;
    }

    private IlType Definition(TypeEntry type)
    {
        if (!_types.TryGetValue(type.Signature, out IlType? definition))
            _types.Add(type.Signature, definition = SignatureReader.Type(this, _module, type.Signature));
        return definition;
    }

    /// <summary>⛔ <paramref name="definition"/> over <paramref name="arguments"/>, which must be exactly as many as the arity the entry's
    /// text states (the <c>`n</c> suffixes of the type and of every type that encloses it; none for a non-generic type). A short or
    /// missing list would make a reference whose parent is the open definition, which the module validator cannot tell from a
    /// legal one when the signature names no <c>!n</c>, and the program would fail only when it ran (kb/Work PB6850).</summary>
    private IlType Instantiate(IlType definition, ImmutableArray<IlType> arguments, string entry)
    {
        int given = arguments.IsDefault ? 0 : arguments.Length;
        int arity = definition is IlNamedType named ? GenericArity(named) : 0;   // a primitive (object, string) is never generic
        if (given != arity)
            throw new IlModelException($"{entry}: its declaring type {definition} takes {arity} type argument(s) and {given} were given");
        return arity == 0 ? definition : _module.Generic(Named(definition), arguments);
    }

    /// <summary>The number of generic parameters of <paramref name="type"/>'s definition: the sum of the arity suffixes (<c>Func`2</c>) of
    /// its name and of each enclosing type's (a nested type carries its enclosers' generic parameters too).</summary>
    internal static int GenericArity(IlNamedType type)
    {
        int arity = 0;
        for (IlTypeRef? t = type as IlTypeRef; t is not null; t = t.Enclosing)
        {
            int tick = t.Name.LastIndexOf('`');
            if (tick >= 0) arity += int.Parse(t.Name.AsSpan(tick + 1), NumberStyles.None, CultureInfo.InvariantCulture);
        }
        return arity;
    }

    private static IlNamedType Named(IlType type) => type as IlNamedType ?? throw new IlModelException($"{type} is not a named type");
}
