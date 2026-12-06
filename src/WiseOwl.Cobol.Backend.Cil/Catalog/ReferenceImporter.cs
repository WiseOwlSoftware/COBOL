// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Catalog;

/// <summary>
/// ⛔ THE ONE WAY A LOWERED MODULE NAMES A TYPE OR MEMBER IT DOES NOT DEFINE (kb/Work PB6834): from the reflection object
/// of the member in the runtime and base class library the COMPILER ITSELF runs on. The compiler references
/// <c>WiseOwl.Cobol.Runtime</c>, so <c>typeof</c> and <c>nameof</c> anchor every name, and the signature written into the
/// module is the member's own, read here, never restated: a parameter list, a custom modifier (an init-only setter's
/// <c>modreq(IsExternalInit)</c>), and a by-reference <c>in</c> parameter cannot drift from the
/// library (a default argument value is read from the same reflection object where a call is lowered), and a member the library no longer has fails where it is asked for.
/// <para><b>Assembly identity.</b> A reference names the REFERENCE assembly the compiled program binds against
/// (<see cref="AssemblyPackager.ReferenceAssemblyPaths"/>, and the runtime at <see cref="AssemblyPackager.RuntimePath"/>),
/// not the implementation assembly this process loaded: a type of <c>System.Private.CoreLib</c> is named through
/// <c>System.Runtime</c>, and a type of any other assembly through the reference assembly of the same simple name. An
/// assembly with neither is refused loudly.</para>
/// </summary>
internal sealed class ReferenceImporter
{
    private const string CoreLibraryReference = "System.Runtime";

    private readonly IlModule _module;
    private readonly Dictionary<string, string> _referencePaths;
    private readonly Dictionary<Assembly, IlAssemblyRef> _assemblies = [];
    private readonly Dictionary<Type, IlType> _types = [];
    private readonly Dictionary<MethodBase, IlMethod> _methods = [];

    /// <summary>An importer into <paramref name="module"/>; it names the module's core library.</summary>
    public ReferenceImporter(IlModule module)
    {
        _module = module;
        _referencePaths = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);   // not a COBOL word: an assembly's simple name
        foreach (string path in AssemblyPackager.ReferenceAssemblyPaths)
            _referencePaths[Path.GetFileNameWithoutExtension(path)] = path;
        _referencePaths[Path.GetFileNameWithoutExtension(AssemblyPackager.RuntimePath)] = AssemblyPackager.RuntimePath;
        module.CoreLibrary = AssemblyOf(typeof(object).Assembly);
    }

    /// <summary>The module's reference to <paramref name="type"/>.</summary>
    public IlType Type(Type type)
    {
        if (_types.TryGetValue(type, out IlType? made)) return made;
        made = Make(type);
        _types.Add(type, made);
        return made;
    }

    /// <summary>The module's reference to the named type <paramref name="type"/> (a class, struct, interface or enumeration
    /// that is not a constructed generic).</summary>
    public IlTypeRef Named(Type type) =>
        Type(type) as IlTypeRef ?? throw new IlModelException($"{type} is not a named type");

    /// <summary>The module's reference to <paramref name="method"/> (a method or constructor; a constructed generic
    /// method is its definition instantiated).</summary>
    public IlMethod Method(MethodBase method)
    {
        if (_methods.TryGetValue(method, out IlMethod? made)) return made;
        if (method is MethodInfo { IsGenericMethod: true, IsGenericMethodDefinition: false } constructed)
            made = _module.MethodInstance(Method(constructed.GetGenericMethodDefinition()),
                [.. constructed.GetGenericArguments().Select(Type)]);
        else
        {
            Type declaring = method.DeclaringType ?? throw new IlModelException($"{method} has no declaring type");
            // The signature a member reference carries is the DEFINITION's: over a constructed generic type it is written
            // in the type's own parameters (ECMA-335 II.22.25: the reference's parent is the TypeSpec), which the definition's reflection object states.
            MethodBase definition = declaring.IsConstructedGenericType
                ? MethodBase.GetMethodFromHandle(method.MethodHandle, declaring.GetGenericTypeDefinition().TypeHandle)
                  ?? throw new IlModelException($"{method} has no definition")
                : method;
            made = _module.MethodRef(Type(declaring), method.Name, Signature(definition));
        }
        _methods.Add(method, made);
        return made;
    }

    /// <summary>The module's reference to <paramref name="field"/>.</summary>
    public IlFieldRef Field(FieldInfo field) =>
        _module.FieldRef(Type(field.DeclaringType ?? throw new IlModelException($"{field} has no declaring type")), field.Name,
            Type(field.FieldType));

    /// <summary>The signature of <paramref name="method"/> as its metadata states it.</summary>
    public IlMethodSignature Signature(MethodBase method)
    {
        IlType returns = method is MethodInfo info
            ? Modified(Type(info.ReturnType), info.ReturnParameter)
            : IlPrimitiveType.Of(IlPrimitive.Void);
        var parameters = method.GetParameters().Select(p => Modified(Type(p.ParameterType), p)).ToImmutableArray();
        return new IlMethodSignature(!method.IsStatic, returns, parameters,
            method.IsGenericMethodDefinition ? method.GetGenericArguments().Length : 0);
    }

    private IlType Modified(IlType type, ParameterInfo parameter)
    {
        // Reflection lists the modifiers outermost last; the signature writes them before the type they modify.
        foreach (Type optional in parameter.GetOptionalCustomModifiers()) type = _module.Modified(type, Named(optional), required: false);
        foreach (Type required in parameter.GetRequiredCustomModifiers()) type = _module.Modified(type, Named(required), required: true);
        return type;
    }

    private IlType Make(Type type)
    {
        if (type.IsByRef) return _module.ByRef(Type(type.GetElementType()!));
        if (type.IsSZArray) return _module.ArrayOf(Type(type.GetElementType()!));
        if (type.IsArray || type.IsPointer || type.IsFunctionPointer)
            throw new IlModelException($"the seam states no {type} (a multi-dimensional array or a pointer type)");
        if (type.IsGenericParameter)
            return type.DeclaringMethod is null
                ? IlGenericParameterType.OfType(type.GenericParameterPosition)
                : IlGenericParameterType.OfMethod(type.GenericParameterPosition);
        if (type.IsConstructedGenericType)
            return _module.Generic(Named(type.GetGenericTypeDefinition()), [.. type.GetGenericArguments().Select(Type)]);
        if (Primitive(type) is { } primitive) return IlPrimitiveType.Of(primitive);
        if (type.DeclaringType is { } enclosing) return _module.TypeRef(Named(enclosing), type.Name, type.IsValueType);
        return _module.TypeRef(AssemblyOf(type.Assembly), type.Namespace ?? "", type.Name, type.IsValueType);
    }

    private static IlPrimitive? Primitive(Type type) =>
        type == typeof(void) ? IlPrimitive.Void
        : type == typeof(bool) ? IlPrimitive.Boolean
        : type == typeof(char) ? IlPrimitive.Char
        : type == typeof(sbyte) ? IlPrimitive.SByte
        : type == typeof(byte) ? IlPrimitive.Byte
        : type == typeof(short) ? IlPrimitive.Int16
        : type == typeof(ushort) ? IlPrimitive.UInt16
        : type == typeof(int) ? IlPrimitive.Int32
        : type == typeof(uint) ? IlPrimitive.UInt32
        : type == typeof(long) ? IlPrimitive.Int64
        : type == typeof(ulong) ? IlPrimitive.UInt64
        : type == typeof(float) ? IlPrimitive.Single
        : type == typeof(double) ? IlPrimitive.Double
        : type == typeof(string) ? IlPrimitive.String
        : type == typeof(object) ? IlPrimitive.Object
        : type == typeof(nint) ? IlPrimitive.IntPtr
        : type == typeof(nuint) ? IlPrimitive.UIntPtr
        : null;

    private IlAssemblyRef AssemblyOf(Assembly assembly)
    {
        if (_assemblies.TryGetValue(assembly, out IlAssemblyRef? made)) return made;
        string loaded = assembly.GetName().Name ?? "";
        string simple = ReferenceEquals(assembly, typeof(object).Assembly) ? CoreLibraryReference : loaded;
        if (!_referencePaths.TryGetValue(simple, out string? path))
            throw new IlModelException($"no reference assembly names the types of {loaded}: a compiled program cannot bind to it");
        AssemblyName name = AssemblyName.GetAssemblyName(path);
        made = _module.AssemblyRef(name.Name ?? simple, name.Version ?? new Version(0, 0, 0, 0), [.. name.GetPublicKeyToken() ?? []]);
        _assemblies.Add(assembly, made);
        return made;
    }
}
