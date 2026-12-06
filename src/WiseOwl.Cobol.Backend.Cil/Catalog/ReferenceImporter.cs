// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Catalog;

/// <summary>
/// ⛔ THE ONE WAY A LOWERED MODULE NAMES A TYPE OR MEMBER IT DOES NOT DEFINE (kb/Work PB6834, PB6850): from an entry of the
/// generated catalogue <see cref="RuntimeMembers"/>, by its canonical signature text (<see cref="SignatureReader"/>). No
/// reflection object is read: a lowering holds <see cref="TypeEntry"/> and <see cref="MemberEntry"/> values, a runtime member's
/// entry exists only when the runtime marks it <c>[GeneratedCodeCallable]</c> (so a member removed or re-shaped there stops the
/// compiler's build), and a base-library member's only when the manifest names a member the references define.
/// <para><b>Assembly identity.</b> A reference names the REFERENCE assembly the compiled program binds against
/// (<see cref="AssemblyPackager.ReferenceAssemblyPaths"/>, and the runtime at <see cref="AssemblyPackager.RuntimePath"/>) by the
/// simple name its entry states (the generator compiled against the same reference assemblies). An assembly with no path is
/// refused loudly.</para>
/// </summary>
internal sealed class ReferenceImporter
{
    private const string CoreLibraryReference = "System.Runtime";

    private readonly IlModule _module;
    private readonly Dictionary<string, string> _referencePaths;
    private readonly Dictionary<string, IlAssemblyRef> _assemblies = [];
    private readonly Dictionary<string, IlType> _types = [];

    /// <summary>An importer into <paramref name="module"/>; it names the module's core library.</summary>
    public ReferenceImporter(IlModule module)
    {
        _module = module;
        _referencePaths = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);   // not a COBOL word: an assembly's simple name
        foreach (string path in AssemblyPackager.ReferenceAssemblyPaths)
            _referencePaths[Path.GetFileNameWithoutExtension(path)] = path;
        _referencePaths[Path.GetFileNameWithoutExtension(AssemblyPackager.RuntimePath)] = AssemblyPackager.RuntimePath;
        module.CoreLibrary = AssemblyOf(CoreLibraryReference);
    }

    /// <summary>The module's reference to <paramref name="type"/>; a generic definition is instantiated over <paramref name="arguments"/>.</summary>
    public IlType Type(TypeEntry type, params IlType[] arguments)
    {
        if (!_types.TryGetValue(type.Signature, out IlType? definition))
            _types.Add(type.Signature, definition = SignatureReader.Type(this, _module, type.Signature));
        return arguments.Length == 0 ? definition : _module.Generic(Named(definition), [.. arguments]);
    }

    /// <summary>The module's reference to the named type <paramref name="type"/> (not a constructed generic).</summary>
    public IlNamedType Named(TypeEntry type) => Named(Type(type));

    /// <summary>The module's reference to <paramref name="method"/> (a method or constructor): of a member of a generic type,
    /// over <paramref name="declaringArguments"/>; of a generic method, instantiated over <paramref name="methodArguments"/>.</summary>
    public IlMethod Method(MemberEntry method, ImmutableArray<IlType> declaringArguments = default, ImmutableArray<IlType> methodArguments = default)
    {
        SignatureReader.MemberShape shape = Shape(method);
        if (shape.Signature is null) throw new IlModelException($"{method.Signature} is a field, not a method");
        IlType declaring = declaringArguments.IsDefaultOrEmpty ? shape.Declaring : _module.Generic(Named(shape.Declaring), declaringArguments);
        IlMethod made = _module.MethodRef(declaring, shape.Name, shape.Signature);
        return methodArguments.IsDefaultOrEmpty ? made : _module.MethodInstance(made, methodArguments);
    }

    /// <summary>The module's reference to the field <paramref name="field"/> (of a generic type, over <paramref name="declaringArguments"/>).</summary>
    public IlFieldRef Field(MemberEntry field, ImmutableArray<IlType> declaringArguments = default)
    {
        SignatureReader.MemberShape shape = Shape(field);
        if (shape.FieldType is null) throw new IlModelException($"{field.Signature} is a method, not a field");
        IlType declaring = declaringArguments.IsDefaultOrEmpty ? shape.Declaring : _module.Generic(Named(shape.Declaring), declaringArguments);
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

    private SignatureReader.MemberShape Shape(MemberEntry member) => SignatureReader.Member(this, _module, member.Signature);

    private static IlNamedType Named(IlType type) => type as IlNamedType ?? throw new IlModelException($"{type} is not a named type");
}
