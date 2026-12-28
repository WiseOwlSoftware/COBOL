// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;

namespace WiseOwl.Cobol.Backend.Cil.Model;

// The type, member and reference vocabulary of the writer seam.
// Nothing here is a type of System.Reflection.Metadata or of Mono.Cecil, and nothing here is a row number or a token:
// a writer assigns those. Identity is the reference: every reference object is made by IlModule's interning factories,
// so one referenced assembly, type, signature shape or member is one object, and a writer that caches its handle per
// object (ReferenceEqualityComparer) writes one metadata row for it.

/// <summary>An assembly the module references: its identity, never its file.</summary>
/// <param name="Name">The simple name.</param>
/// <param name="Version">The version.</param>
/// <param name="PublicKeyToken">The public key token; empty for an assembly with no strong name.</param>
public sealed record IlAssemblyRef(string Name, Version Version, ImmutableArray<byte> PublicKeyToken)
{
    /// <summary>The display name custom-attribute blobs spell an enum's assembly by (ECMA-335 II.23.3, a
    /// SERIALIZATION_TYPE_ENUM's type name is assembly-qualified when the enum lies in another assembly).</summary>
    public string DisplayName => PublicKeyToken.IsDefaultOrEmpty
        ? $"{Name}, Version={Version}, Culture=neutral, PublicKeyToken=null"
        : $"{Name}, Version={Version}, Culture=neutral, PublicKeyToken={Convert.ToHexStringLower(PublicKeyToken.AsSpan())}";
}

/// <summary>The built-in types a signature spells with one element-type byte (ECMA-335 II.23.1.16).</summary>
public enum IlPrimitive : byte
{
#pragma warning disable CS1591 // the members are the CLR's built-in types
    Void, Boolean, Char, SByte, Byte, Int16, UInt16, Int32, UInt32, Int64, UInt64, Single, Double, String, Object, IntPtr, UIntPtr,
#pragma warning restore CS1591
}

/// <summary>A type as a signature names it.</summary>
public abstract class IlType
{
    private protected IlType() { }

    /// <summary>Whether a value of the type is a value type on the evaluation stack; a signature writes a named type as
    /// VALUETYPE or CLASS by it, so a reference must state it (no writer resolves an assembly to learn it).</summary>
    public abstract bool IsValueType { get; }
}

/// <summary>A built-in type; one instance per <see cref="IlPrimitive"/> (<see cref="Of"/>).</summary>
public sealed class IlPrimitiveType : IlType
{
    private static readonly ImmutableArray<IlPrimitiveType> s_all = [.. Enum.GetValues<IlPrimitive>().Select(static k => new IlPrimitiveType(k))];
    private IlPrimitiveType(IlPrimitive kind) => Kind = kind;

    /// <summary>Which built-in type.</summary>
    public IlPrimitive Kind { get; }

    /// <inheritdoc/>
    public override bool IsValueType => Kind is not (IlPrimitive.String or IlPrimitive.Object or IlPrimitive.Void);

    /// <summary>The type's name in namespace <c>System</c> of the core library (<c>Int32</c>, <c>String</c>): what a TypeRef
    /// names when an instruction, a clause or a member's parent names the built-in type as a token
    /// (<see cref="IlModule.CoreLibrary"/>). The one spelling both writers write.</summary>
    public string ClrName => Kind.ToString();

    /// <summary>The namespace of every built-in type.</summary>
    public const string ClrNamespace = "System";

    /// <summary>Whether <paramref name="name"/> is a built-in type's <see cref="ClrName"/>.</summary>
    public static bool IsClrName(string name) => Enum.TryParse(name, ignoreCase: false, out IlPrimitive kind) && Enum.IsDefined(kind) && kind.ToString() == name;

    /// <summary>The one instance for <paramref name="kind"/>.</summary>
    public static IlPrimitiveType Of(IlPrimitive kind) => s_all[(int)kind];

    /// <inheritdoc/>
    public override string ToString() => Kind.ToString();
}

/// <summary>A type with a name: one this module defines (<see cref="IlTypeDef"/>) or one it references (<see cref="IlTypeRef"/>).</summary>
public abstract class IlNamedType : IlType
{
    private protected IlNamedType() { }

    /// <summary>The namespace; empty for none and for a nested type.</summary>
    public abstract string Namespace { get; }

    /// <summary>The name, with its generic arity suffix (<c>Func`2</c>).</summary>
    public abstract string Name { get; }

    /// <summary>The namespace-qualified name (<c>System.Func`2</c>), with a nested type's encloser first (<c>Outer+Inner</c>).</summary>
    public abstract string FullName { get; }
}

/// <summary>A type of another assembly. Made by <see cref="IlModule.TypeRef(IlAssemblyRef, string, string, bool)"/>.</summary>
public sealed class IlTypeRef : IlNamedType
{
    internal IlTypeRef(IlAssemblyRef assembly, IlTypeRef? enclosing, string @namespace, string name, bool isValueType)
    {
        Assembly = assembly;
        Enclosing = enclosing;
        Namespace = @namespace;
        Name = name;
        IsValueType = isValueType;
    }

    /// <summary>The assembly that defines it.</summary>
    public IlAssemblyRef Assembly { get; }

    /// <summary>For a nested type, the type that encloses it (its resolution scope); else null.</summary>
    public IlTypeRef? Enclosing { get; }

    /// <inheritdoc/>
    public override string Namespace { get; }

    /// <inheritdoc/>
    public override string Name { get; }

    /// <inheritdoc/>
    public override bool IsValueType { get; }

    /// <inheritdoc/>
    public override string FullName => field ??= Enclosing is { } e ? $"{e.FullName}+{Name}" : Namespace.Length == 0 ? Name : $"{Namespace}.{Name}";

    /// <inheritdoc/>
    public override string ToString() => $"[{Assembly.Name}]{FullName}";
}

/// <summary>A one-dimensional, zero-based array (<c>T[]</c>). Made by <see cref="IlModule.ArrayOf"/>.</summary>
public sealed class IlArrayType : IlType
{
    internal IlArrayType(IlType element) => Element = element;

    /// <summary>The element type.</summary>
    public IlType Element { get; }

    /// <inheritdoc/>
    public override bool IsValueType => false;

    /// <inheritdoc/>
    public override string ToString() => $"{Element}[]";
}

/// <summary>A managed pointer (<c>ref T</c>) in a signature. Made by <see cref="IlModule.ByRef"/>.</summary>
public sealed class IlByRefType : IlType
{
    internal IlByRefType(IlType element) => Element = element;

    /// <summary>The type pointed to.</summary>
    public IlType Element { get; }

    /// <inheritdoc/>
    public override bool IsValueType => false;

    /// <inheritdoc/>
    public override string ToString() => $"{Element}&";
}

/// <summary>A type with a custom modifier (ECMA-335 II.7.1.1, II.23.2.7): <c>modreq(M) T</c> or <c>modopt(M) T</c>. An
/// init-only setter returns <c>modreq(IsExternalInit) void</c>, and a member reference must repeat the modifier to
/// bind. Made by <see cref="IlModule.Modified"/>.</summary>
public sealed class IlModifiedType : IlType
{
    internal IlModifiedType(IlType element, IlNamedType modifier, bool required)
    {
        Element = element;
        Modifier = modifier;
        Required = required;
    }

    /// <summary>The type modified.</summary>
    public IlType Element { get; }

    /// <summary>The modifier type.</summary>
    public IlNamedType Modifier { get; }

    /// <summary>A required modifier (<c>modreq</c>); false for an optional one (<c>modopt</c>).</summary>
    public bool Required { get; }

    /// <inheritdoc/>
    public override bool IsValueType => Element.IsValueType;

    /// <inheritdoc/>
    public override string ToString() => $"{Element} {(Required ? "modreq" : "modopt")}({Modifier})";
}

/// <summary>A generic type instantiated (<c>Func&lt;object, ICobolProgram&gt;</c>). Made by <see cref="IlModule.Generic"/>.</summary>
public sealed class IlGenericInstanceType : IlType
{
    internal IlGenericInstanceType(IlNamedType definition, ImmutableArray<IlType> arguments)
    {
        Definition = definition;
        Arguments = arguments;
    }

    /// <summary>The generic type definition.</summary>
    public IlNamedType Definition { get; }

    /// <summary>The type arguments, in order.</summary>
    public ImmutableArray<IlType> Arguments { get; }

    /// <inheritdoc/>
    public override bool IsValueType => Definition.IsValueType;

    /// <inheritdoc/>
    public override string ToString() => $"{Definition}<{string.Join(", ", Arguments)}>";
}

/// <summary>A generic parameter by position, as an open signature names it: <c>!n</c> of the declaring type or
/// <c>!!n</c> of the method. One instance per position (<see cref="OfType"/>, <see cref="OfMethod"/>).</summary>
public sealed class IlGenericParameterType : IlType
{
    private static readonly ImmutableArray<IlGenericParameterType> s_type = [.. Enumerable.Range(0, 8).Select(static i => new IlGenericParameterType(i, false))];
    private static readonly ImmutableArray<IlGenericParameterType> s_method = [.. Enumerable.Range(0, 8).Select(static i => new IlGenericParameterType(i, true))];
    private IlGenericParameterType(int index, bool ofMethod) { Index = index; OfMethodDefinition = ofMethod; }

    /// <summary>The zero-based position.</summary>
    public int Index { get; }

    /// <summary>True for a method's parameter (<c>!!n</c>), false for the declaring type's (<c>!n</c>).</summary>
    public bool OfMethodDefinition { get; }

    /// <inheritdoc/>
    public override bool IsValueType => false;

    /// <summary>The declaring type's parameter <paramref name="index"/>.</summary>
    public static IlGenericParameterType OfType(int index) => s_type[index];

    /// <summary>The method's parameter <paramref name="index"/>.</summary>
    public static IlGenericParameterType OfMethod(int index) => s_method[index];

    /// <inheritdoc/>
    public override string ToString() => (OfMethodDefinition ? "!!" : "!") + Index;
}

/// <summary>A method's signature (ECMA-335 II.23.2.1): the default managed calling convention, with or without <c>this</c>.</summary>
/// <param name="HasThis">An instance method.</param>
/// <param name="ReturnType">The return type (<see cref="IlPrimitive.Void"/> for none).</param>
/// <param name="Parameters">The parameter types, in order, without <c>this</c>.</param>
/// <param name="GenericArity">The method's own generic parameter count; 0 for a method that is not generic.</param>
public sealed record IlMethodSignature(bool HasThis, IlType ReturnType, ImmutableArray<IlType> Parameters, int GenericArity = 0)
{
    /// <summary>Whether the method returns a value.</summary>
    public bool ReturnsValue => Unmodified(ReturnType) is not IlPrimitiveType { Kind: IlPrimitive.Void };

    private static IlType Unmodified(IlType type)
    {
        while (type is IlModifiedType modified) type = modified.Element;
        return type;
    }
}

/// <summary>A method an instruction or an attribute names: a definition of this module (<see cref="IlMethodDef"/>), a
/// member of another type (<see cref="IlMethodRef"/>) or a generic method instantiated (<see cref="IlMethodInstance"/>).</summary>
public abstract class IlMethod
{
    private protected IlMethod() { }

    /// <summary>The name.</summary>
    public abstract string Name { get; }

    /// <summary>The signature as the definition states it (open, for a member of a generic type or a generic method): a
    /// call site's stack effect is read from it.</summary>
    public abstract IlMethodSignature Signature { get; }
}

/// <summary>A method of another type. Made by <see cref="IlModule.MethodRef"/>.</summary>
public sealed class IlMethodRef : IlMethod
{
    internal IlMethodRef(IlType declaringType, string name, IlMethodSignature signature)
    {
        DeclaringType = declaringType;
        Name = name;
        Signature = signature;
    }

    /// <summary>The type that declares it: a named type, or a generic instance or an array (whose members are
    /// referenced through a type specification).</summary>
    public IlType DeclaringType { get; }

    /// <inheritdoc/>
    public override string Name { get; }

    /// <inheritdoc/>
    public override IlMethodSignature Signature { get; }

    /// <inheritdoc/>
    public override string ToString() => $"{DeclaringType}::{Name}";
}

/// <summary>A generic method with its type arguments (<c>Array.Empty&lt;CobolArg&gt;</c>). Made by <see cref="IlModule.MethodInstance"/>.</summary>
public sealed class IlMethodInstance : IlMethod
{
    internal IlMethodInstance(IlMethod definition, ImmutableArray<IlType> arguments)
    {
        Definition = definition;
        Arguments = arguments;
    }

    /// <summary>The generic method: a reference or a definition, never itself an instance.</summary>
    public IlMethod Definition { get; }

    /// <summary>The type arguments, in order.</summary>
    public ImmutableArray<IlType> Arguments { get; }

    /// <inheritdoc/>
    public override string Name => Definition.Name;

    /// <inheritdoc/>
    public override IlMethodSignature Signature => Definition.Signature;

    /// <inheritdoc/>
    public override string ToString() => $"{Definition}<{string.Join(", ", Arguments)}>";
}

/// <summary>A field an instruction names: a definition of this module (<see cref="IlFieldDef"/>) or a field of another
/// type (<see cref="IlFieldRef"/>).</summary>
public abstract class IlField
{
    private protected IlField() { }

    /// <summary>The name.</summary>
    public abstract string Name { get; }

    /// <summary>The field's type.</summary>
    public abstract IlType FieldType { get; }
}

/// <summary>A field of another type. Made by <see cref="IlModule.FieldRef"/>.</summary>
public sealed class IlFieldRef : IlField
{
    internal IlFieldRef(IlType declaringType, string name, IlType fieldType)
    {
        DeclaringType = declaringType;
        Name = name;
        FieldType = fieldType;
    }

    /// <summary>The type that declares it.</summary>
    public IlType DeclaringType { get; }

    /// <inheritdoc/>
    public override string Name { get; }

    /// <inheritdoc/>
    public override IlType FieldType { get; }

    /// <inheritdoc/>
    public override string ToString() => $"{DeclaringType}::{Name}";
}

/// <summary>A type this module defines. Its members are written in the order they were added; a writer never reorders
/// them (the System.Reflection.Metadata writer plans its rows from this order, Mono.Cecil keeps it).</summary>
public sealed class IlTypeDef : IlNamedType
{
    private readonly List<IlFieldDef> _fields = [];
    private readonly List<IlMethodDef> _methods = [];
    private readonly List<IlTypeDef> _nested = [];
    private readonly List<IlType> _interfaces = [];
    private readonly List<IlAttribute> _attributes = [];
    private readonly List<IlMethodOverride> _overrides = [];
    private readonly List<IlPropertyDef> _properties = [];

    internal IlTypeDef(IlModule module, IlTypeDef? declaringType, string @namespace, string name, TypeAttributes flags, IlType? baseType, bool isValueType)
    {
        Module = module;
        DeclaringType = declaringType;
        Namespace = @namespace;
        Name = name;
        Flags = flags;
        _baseType = baseType;
        IsValueType = isValueType;
    }

    /// <summary>The module that defines it; its changes stop when that module is finished (<see cref="IlModule.Finish"/>).</summary>
    internal IlModule Module { get; }

    /// <summary>For a nested type, the type that encloses it; else null.</summary>
    public IlTypeDef? DeclaringType { get; }

    /// <inheritdoc/>
    public override string Namespace { get; }

    /// <inheritdoc/>
    public override string Name { get; }

    /// <inheritdoc/>
    public override string FullName => field ??= DeclaringType is { } d ? $"{d.FullName}+{Name}" : Namespace.Length == 0 ? Name : $"{Namespace}.{Name}";

    /// <summary>The TypeDef flags (ECMA-335 II.23.1.15).</summary>
    public TypeAttributes Flags { get; }

    /// <summary>The base type; null for an interface. A type defined with none may be given its base afterwards, once, so a class may derive from a type the module
    /// defines after it.</summary>
    public IlType? BaseType
    {
        get => _baseType;
        set
        {
            Module.ThrowIfFinished();
            if (_baseType is not null) throw new IlModelException($"{FullName} already derives from {_baseType}");
            _baseType = value;
        }
    }

    private IlType? _baseType;

    /// <inheritdoc/>
    public override bool IsValueType { get; }

    /// <summary>The interfaces it implements, in declaration order.</summary>
    public IReadOnlyList<IlType> Interfaces => _interfaces;

    /// <summary>The custom attributes of the implementation of the interface <paramref name="index"/> of <see cref="Interfaces"/>: the parent of each is its InterfaceImpl row
    /// (ECMA-335 II.22.23).</summary>
    public IReadOnlyList<IlAttribute> InterfaceAttributes(int index) => _interfaceAttributes[index];

    private readonly List<List<IlAttribute>> _interfaceAttributes = [];

    /// <summary>Its fields, in declaration order.</summary>
    public IReadOnlyList<IlFieldDef> Fields => _fields;

    /// <summary>Its methods, constructors included, in declaration order.</summary>
    public IReadOnlyList<IlMethodDef> Methods => _methods;

    /// <summary>The types nested in it, in declaration order.</summary>
    public IReadOnlyList<IlTypeDef> NestedTypes => _nested;

    /// <summary>Its custom attributes, in declaration order.</summary>
    public IReadOnlyList<IlAttribute> Attributes => _attributes;

    /// <summary>Its explicit overrides (MethodImpl rows, ECMA-335 II.22.27), in declaration order.</summary>
    public IReadOnlyList<IlMethodOverride> Overrides => _overrides;

    /// <summary>Its properties (Property rows, ECMA-335 II.22.34), in declaration order.</summary>
    public IReadOnlyList<IlPropertyDef> Properties => _properties;

    /// <summary>Define a property: the Property row named <paramref name="name"/> whose getter is <paramref name="getter"/>, a parameterless method of this type, and whose
    /// setter, when it has one, is <paramref name="setter"/>, a method of this type that takes one value of the property's type and returns nothing (their MethodSemantics rows,
    /// ECMA-335 II.22.28). The property's type and whether it is an instance property are the getter's return type and <c>HasThis</c> (II.23.2.5).</summary>
    public IlPropertyDef DefineProperty(string name, IlMethodDef getter, IlMethodDef? setter = null)
    {
        Module.ThrowIfFinished();
        if (!ReferenceEquals(getter.DeclaringType, this)) throw new IlModelException($"the getter {getter} of the property {FullName}::{name} is not a method of {FullName}");
        if (getter.Signature.Parameters.Length != 0) throw new IlModelException($"the getter {getter} of the property {FullName}::{name} takes parameters: an indexer is no property this model states");
        if (setter is not null)
        {
            if (!ReferenceEquals(setter.DeclaringType, this)) throw new IlModelException($"the setter {setter} of the property {FullName}::{name} is not a method of {FullName}");
            if (setter.Signature.Parameters is not [var value] || !value.Equals(getter.Signature.ReturnType) || !setter.Signature.ReturnType.Equals(IlPrimitiveType.Of(IlPrimitive.Void))
                || setter.Signature.HasThis != getter.Signature.HasThis)
                throw new IlModelException($"the setter {setter} of the property {FullName}::{name} does not take one value of the getter's type and return nothing, on the getter's instance");
        }
        var property = new IlPropertyDef(this, name, getter, setter);
        _properties.Add(property);
        return property;
    }

    /// <summary>Declare that it implements <paramref name="interfaceType"/>.</summary>
    public void AddInterface(IlType interfaceType)
    {
        Module.ThrowIfFinished();
        _interfaces.Add(interfaceType);
        _interfaceAttributes.Add([]);
    }

    /// <summary>Attach a custom attribute to the implementation of the interface <paramref name="index"/> of <see cref="Interfaces"/>.</summary>
    public void AddInterfaceAttribute(int index, IlAttribute attribute)
    {
        Module.ThrowIfFinished();
        _interfaceAttributes[index].Add(attribute);
    }

    /// <summary>Attach a custom attribute.</summary>
    public void AddAttribute(IlAttribute attribute)
    {
        Module.ThrowIfFinished();
        _attributes.Add(attribute);
    }

    /// <summary>Define a field.</summary>
    public IlFieldDef DefineField(string name, FieldAttributes flags, IlType fieldType)
    {
        Module.ThrowIfFinished();
        var field = new IlFieldDef(this, name, flags, fieldType);
        _fields.Add(field);
        return field;
    }

    /// <summary>Define a method; its body is set afterwards (<see cref="IlMethodDef.Body"/>), so a body can name the
    /// method itself and methods defined after it.</summary>
    /// <param name="name">The name (<c>.ctor</c> and <c>.cctor</c> for constructors).</param>
    /// <param name="flags">The MethodDef flags.</param>
    /// <param name="signature">The signature.</param>
    /// <param name="parameterNames">One name per parameter of <paramref name="signature"/>.</param>
    /// <param name="implFlags">The implementation flags (IL, managed, by default).</param>
    public IlMethodDef DefineMethod(string name, MethodAttributes flags, IlMethodSignature signature,
        ImmutableArray<string> parameterNames, MethodImplAttributes implFlags = MethodImplAttributes.IL)
    {
        Module.ThrowIfFinished();
        if (parameterNames.Length != signature.Parameters.Length)
            throw new IlModelException($"{FullName}::{name} declares {signature.Parameters.Length} parameters and {parameterNames.Length} names");
        if (signature.HasThis == flags.HasFlag(MethodAttributes.Static))
            throw new IlModelException($"{FullName}::{name}: the signature's HasThis and the Static flag disagree");
        var method = new IlMethodDef(this, name, flags, implFlags, signature, parameterNames);
        _methods.Add(method);
        return method;
    }

    /// <summary>Define a type nested in this one.</summary>
    public IlTypeDef DefineNestedType(string name, TypeAttributes flags, IlType? baseType, bool isValueType = false)
    {
        Module.ThrowIfFinished();
        var nested = new IlTypeDef(Module, this, "", name, flags, baseType, isValueType);
        _nested.Add(nested);
        return nested;
    }

    /// <summary>Declare that <paramref name="body"/>, a method of this type, implements <paramref name="declaration"/>
    /// (an explicit interface implementation).</summary>
    public void AddOverride(IlMethodDef body, IlMethod declaration)
    {
        Module.ThrowIfFinished();
        if (!ReferenceEquals(body.DeclaringType, this))
            throw new IlModelException($"{body} is not a method of {FullName}");
        _overrides.Add(new IlMethodOverride(body, declaration));
    }

    /// <inheritdoc/>
    public override string ToString() => FullName;
}

/// <summary>An explicit override: <paramref name="Body"/> implements <paramref name="Declaration"/>.</summary>
public sealed record IlMethodOverride(IlMethodDef Body, IlMethod Declaration);

/// <summary>A field this module defines.</summary>
public sealed class IlFieldDef : IlField
{
    private readonly List<IlAttribute> _attributes = [];

    internal IlFieldDef(IlTypeDef declaringType, string name, FieldAttributes flags, IlType fieldType)
    {
        DeclaringType = declaringType;
        Name = name;
        Flags = flags;
        FieldType = fieldType;
    }

    /// <summary>The type that declares it.</summary>
    public IlTypeDef DeclaringType { get; }

    /// <inheritdoc/>
    public override string Name { get; }

    /// <summary>The Field flags (ECMA-335 II.23.1.5).</summary>
    public FieldAttributes Flags { get; }

    /// <inheritdoc/>
    public override IlType FieldType { get; }

    /// <summary>Its custom attributes.</summary>
    public IReadOnlyList<IlAttribute> Attributes => _attributes;

    /// <summary>Attach a custom attribute.</summary>
    public void AddAttribute(IlAttribute attribute)
    {
        DeclaringType.Module.ThrowIfFinished();
        _attributes.Add(attribute);
    }

    /// <inheritdoc/>
    public override string ToString() => $"{DeclaringType}::{Name}";
}

/// <summary>A method this module defines.</summary>
public sealed class IlMethodDef : IlMethod
{
    private readonly List<IlAttribute> _attributes = [];
    private readonly List<IlAttribute> _returnAttributes = [];
    private readonly List<IlAttribute>[] _parameterAttributes;
    private IlBody? _body;

    internal IlMethodDef(IlTypeDef declaringType, string name, MethodAttributes flags, MethodImplAttributes implFlags,
        IlMethodSignature signature, ImmutableArray<string> parameterNames)
    {
        DeclaringType = declaringType;
        Name = name;
        Flags = flags;
        ImplFlags = implFlags;
        Signature = signature;
        ParameterNames = parameterNames;
        _parameterAttributes = [.. parameterNames.Select(_ => new List<IlAttribute>())];
    }

    /// <summary>The type that declares it.</summary>
    public IlTypeDef DeclaringType { get; }

    /// <inheritdoc/>
    public override string Name { get; }

    /// <summary>The MethodDef flags (ECMA-335 II.23.1.10).</summary>
    public MethodAttributes Flags { get; }

    /// <summary>The implementation flags (ECMA-335 II.23.1.11).</summary>
    public MethodImplAttributes ImplFlags { get; }

    /// <inheritdoc/>
    public override IlMethodSignature Signature { get; }

    /// <summary>The parameters' names, one per parameter of <see cref="Signature"/> (a Param row each, sequence 1 onward).</summary>
    public ImmutableArray<string> ParameterNames { get; }

    /// <summary>Its custom attributes.</summary>
    public IReadOnlyList<IlAttribute> Attributes => _attributes;

    /// <summary>The finished body (<see cref="IlBodyBuilder.Build"/>); null for an abstract method. Set once.</summary>
    public IlBody? Body
    {
        get => _body;
        set
        {
            DeclaringType.Module.ThrowIfFinished();
            if (_body is not null) throw new IlModelException($"{this} already has a body");
            if (value is not null && Flags.HasFlag(MethodAttributes.Abstract)) throw new IlModelException($"{this} is abstract and takes no body");
            _body = value;
        }
    }

    /// <summary>Attach a custom attribute.</summary>
    public void AddAttribute(IlAttribute attribute)
    {
        DeclaringType.Module.ThrowIfFinished();
        _attributes.Add(attribute);
    }

    /// <summary>The custom attributes of its return value: the parent of each is the Param row of sequence 0 (ECMA-335 II.22.33), which the method has exactly when
    /// this list is not empty.</summary>
    public IReadOnlyList<IlAttribute> ReturnAttributes => _returnAttributes;

    /// <summary>Attach a custom attribute to its return value.</summary>
    public void AddReturnAttribute(IlAttribute attribute)
    {
        DeclaringType.Module.ThrowIfFinished();
        _returnAttributes.Add(attribute);
    }

    /// <summary>The custom attributes of parameter <paramref name="index"/> (0-based; the Param row of sequence <paramref name="index"/> + 1 is their parent).</summary>
    public IReadOnlyList<IlAttribute> ParameterAttributes(int index) => _parameterAttributes[index];

    /// <summary>Attach a custom attribute to parameter <paramref name="index"/> (0-based).</summary>
    public void AddParameterAttribute(int index, IlAttribute attribute)
    {
        DeclaringType.Module.ThrowIfFinished();
        _parameterAttributes[index].Add(attribute);
    }

    /// <inheritdoc/>
    public override string ToString() => $"{DeclaringType}::{Name}";
}

/// <summary>A property a type defines (<see cref="IlTypeDef.DefineProperty"/>): its name, its getter, whose return type is the property's type, and its setter if it has one.</summary>
public sealed class IlPropertyDef
{
    internal IlPropertyDef(IlTypeDef declaringType, string name, IlMethodDef getter, IlMethodDef? setter) =>
        (DeclaringType, Name, Getter, Setter) = (declaringType, name, getter, setter);

    /// <summary>The type that defines it.</summary>
    public IlTypeDef DeclaringType { get; }

    /// <summary>The name.</summary>
    public string Name { get; }

    /// <summary>The getter, a parameterless method of <see cref="DeclaringType"/>.</summary>
    public IlMethodDef Getter { get; }

    /// <summary>The setter, a method of <see cref="DeclaringType"/> taking one value of <see cref="PropertyType"/>; null for a read-only property.</summary>
    public IlMethodDef? Setter { get; }

    /// <summary>The property's type: the getter's return type.</summary>
    public IlType PropertyType => Getter.Signature.ReturnType;

    /// <summary>Its custom attributes, in order.</summary>
    public IReadOnlyList<IlAttribute> Attributes => _attributes;

    private readonly List<IlAttribute> _attributes = [];

    /// <summary>Attach a custom attribute.</summary>
    public void AddAttribute(IlAttribute attribute)
    {
        DeclaringType.Module.ThrowIfFinished();
        _attributes.Add(attribute);
    }

    /// <summary>Whether it is an instance property: the getter's <c>HasThis</c>.</summary>
    public bool HasThis => Getter.Signature.HasThis;

    /// <inheritdoc/>
    public override string ToString() => $"{DeclaringType}::{Name}";
}
