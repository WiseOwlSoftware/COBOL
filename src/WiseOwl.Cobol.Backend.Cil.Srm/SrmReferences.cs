// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>
/// THE HANDLES AND SIGNATURES OF ONE WRITE (kb/Work PB6834; DESIGN-backend-abstraction section 3.5). Definitions get the
/// rows <see cref="SrmRowPlan"/> assigned before anything is written; every reference gets ONE row, cached per seam object
/// (the seam interns them, so identity is the reference): one AssemblyRef per <see cref="IlAssemblyRef"/>, one TypeRef per
/// <see cref="IlTypeRef"/> and per built-in type named as a token, one TypeSpec per composed type, one MemberRef per <see cref="IlMethodRef"/> or
/// <see cref="IlFieldRef"/>, one MethodSpec per <see cref="IlMethodInstance"/>, one StandAloneSig per distinct local
/// signature. A type the metadata cannot state where the seam puts it throws <see cref="IlModelException"/>.
/// </summary>
internal sealed class SrmReferences
{
    private readonly MetadataBuilder _md;
    private readonly SrmRowPlan _plan;
    private readonly Dictionary<IlAssemblyRef, AssemblyReferenceHandle> _assemblies;
    private readonly IlModule _module;
    private readonly Dictionary<IlPrimitive, TypeReferenceHandle> _primitiveRefs = [];
    private readonly Dictionary<IlTypeRef, TypeReferenceHandle> _typeRefs = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<IlType, TypeSpecificationHandle> _typeSpecs = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<object, MemberReferenceHandle> _memberRefs = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<IlMethodInstance, MethodSpecificationHandle> _methodSpecs = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<BlobHandle, StandaloneSignatureHandle> _standalone = [];

    /// <summary>The references of a write over <paramref name="md"/>; the module's assembly references are added now, in
    /// the seam's order.</summary>
    public SrmReferences(MetadataBuilder md, IlModule module, SrmRowPlan plan)
    {
        _md = md;
        _module = module;
        _plan = plan;
        _assemblies = new Dictionary<IlAssemblyRef, AssemblyReferenceHandle>(ReferenceEqualityComparer.Instance);
        foreach (IlAssemblyRef assembly in module.AssemblyReferences)
        {
            BlobHandle token = assembly.PublicKeyToken.IsDefaultOrEmpty ? default : md.GetOrAddBlob(assembly.PublicKeyToken);
            _assemblies.Add(assembly, md.AddAssemblyReference(md.GetOrAddString(assembly.Name), assembly.Version, default, token, default, default));
        }
    }

    /// <summary>The token of a type an instruction, a clause, an <c>extends</c>, an interface or a member's parent names:
    /// its TypeDef, its TypeRef, or a TypeSpec for a composed type (ECMA-335 II.23.2.14).</summary>
    public EntityHandle Type(IlType type) => type switch
    {
        IlTypeDef def => _plan.TypeOf(def),
        IlTypeRef reference => TypeRef(reference),
        IlArrayType or IlGenericInstanceType or IlGenericParameterType => TypeSpec(type),
        IlPrimitiveType primitive => PrimitiveRef(primitive),
        IlByRefType or IlModifiedType => throw new IlModelException($"{type} is not a type a token can name (ECMA-335 II.23.2.14)"),
        _ => throw new IlModelException($"the SRM writer has no encoding for the type {type} ({type.GetType().Name})"),
    };

    private TypeReferenceHandle TypeRef(IlTypeRef type)
    {
        if (_typeRefs.TryGetValue(type, out TypeReferenceHandle handle)) return handle;
        EntityHandle scope = type.Enclosing is { } enclosing
            ? TypeRef(enclosing)
            : _assemblies.TryGetValue(type.Assembly, out AssemblyReferenceHandle assembly)
                ? assembly
                : throw new IlModelException($"{type} names the assembly {type.Assembly.Name}, which is not a reference of this module");
        handle = _md.AddTypeReference(scope, String(type.Namespace), _md.GetOrAddString(type.Name));
        _typeRefs.Add(type, handle);
        return handle;
    }

    /// <summary>A built-in type named as a token: a TypeRef into <see cref="IlModule.CoreLibrary"/>, namespace System, the
    /// type's CLR name (ECMA-335 II.23.2.14 has no TypeSpec form for one); one row per built-in type.</summary>
    private TypeReferenceHandle PrimitiveRef(IlPrimitiveType primitive)
    {
        if (_primitiveRefs.TryGetValue(primitive.Kind, out TypeReferenceHandle handle)) return handle;
        IlAssemblyRef core = _module.CoreLibrary
            ?? throw new IlModelException($"the built-in type {primitive} is named as a token, and the module states no core library (IlModule.CoreLibrary)");
        if (!_assemblies.TryGetValue(core, out AssemblyReferenceHandle scope))
            throw new IlModelException($"the core library {core.Name} is not a reference of this module");
        handle = _md.AddTypeReference(scope, _md.GetOrAddString("System"), _md.GetOrAddString(primitive.Kind.ToString()));
        _primitiveRefs.Add(primitive.Kind, handle);
        return handle;
    }

    private TypeSpecificationHandle TypeSpec(IlType type)
    {
        if (_typeSpecs.TryGetValue(type, out TypeSpecificationHandle handle)) return handle;
        var blob = new BlobBuilder();
        Encode(new BlobEncoder(blob).TypeSpecificationSignature(), type);
        handle = _md.AddTypeSpecification(_md.GetOrAddBlob(blob));
        _typeSpecs.Add(type, handle);
        return handle;
    }

    /// <summary>The token of a method: its MethodDef, a MemberRef, or a MethodSpec.</summary>
    public EntityHandle Method(IlMethod method) => method switch
    {
        IlMethodDef def => _plan.MethodOf(def),
        IlMethodRef reference => MemberRef(reference, reference.DeclaringType, reference.Name, () => MethodSignature(reference.Signature)),
        IlMethodInstance instance => MethodSpec(instance),
        _ => throw new IlModelException($"the SRM writer has no encoding for the method {method} ({method.GetType().Name})"),
    };

    /// <summary>The token of a method a MethodImpl or a custom attribute names: a MethodDef or a MemberRef, never an instance.</summary>
    public EntityHandle MethodDefOrRef(IlMethod method) => method is IlMethodInstance
        ? throw new IlModelException($"{method} is a generic method instance, which a MethodImpl or a custom attribute cannot name (ECMA-335 II.22.27, II.22.10)")
        : Method(method);

    /// <summary>The token of a field: its FieldDef or a MemberRef.</summary>
    public EntityHandle Field(IlField field) => field switch
    {
        IlFieldDef def => _plan.FieldOf(def),
        IlFieldRef reference => MemberRef(reference, reference.DeclaringType, reference.Name, () => FieldSignature(reference.FieldType)),
        _ => throw new IlModelException($"the SRM writer has no encoding for the field {field} ({field.GetType().Name})"),
    };

    private MemberReferenceHandle MemberRef(object member, IlType parent, string name, Func<BlobHandle> signature)
    {
        if (_memberRefs.TryGetValue(member, out MemberReferenceHandle handle)) return handle;
        handle = _md.AddMemberReference(Type(parent), _md.GetOrAddString(name), signature());
        _memberRefs.Add(member, handle);
        return handle;
    }

    private MethodSpecificationHandle MethodSpec(IlMethodInstance instance)
    {
        if (_methodSpecs.TryGetValue(instance, out MethodSpecificationHandle handle)) return handle;
        var blob = new BlobBuilder();
        GenericTypeArgumentsEncoder arguments = new BlobEncoder(blob).MethodSpecificationSignature(instance.Arguments.Length);
        foreach (IlType argument in instance.Arguments) Encode(arguments.AddArgument(), argument);
        handle = _md.AddMethodSpecification(MethodDefOrRef(instance.Definition), _md.GetOrAddBlob(blob));
        _methodSpecs.Add(instance, handle);
        return handle;
    }

    /// <summary>A method signature (ECMA-335 II.23.2.1, II.23.2.2).</summary>
    public BlobHandle MethodSignature(IlMethodSignature signature)
    {
        if (signature.Parameters.IsDefault) throw new IlModelException("a method signature with a default parameter list");
        var blob = new BlobBuilder();
        new BlobEncoder(blob)
            .MethodSignature(SignatureCallingConvention.Default, signature.GenericArity, signature.HasThis)
            .Parameters(signature.Parameters.Length,
                returnType => EncodeReturn(returnType, signature.ReturnType),
                parameters =>
                {
                    foreach (IlType parameter in signature.Parameters) EncodeParameter(parameters.AddParameter(), parameter);
                });
        return _md.GetOrAddBlob(blob);
    }

    /// <summary>A field signature (ECMA-335 II.23.2.4).</summary>
    public BlobHandle FieldSignature(IlType fieldType)
    {
        var blob = new BlobBuilder();
        FieldTypeEncoder encoder = new BlobEncoder(blob).Field();
        IlType type = Modifiers(fieldType, encoder.CustomModifiers());
        if (type is IlByRefType byRef) Encode(encoder.Type(isByRef: true), byRef.Element);
        else Encode(encoder.Type(), type);
        return _md.GetOrAddBlob(blob);
    }

    /// <summary>The StandAloneSig of a body's locals (ECMA-335 II.23.2.6); one row per distinct signature.</summary>
    public StandaloneSignatureHandle LocalsSignature(IReadOnlyList<IlLocal> locals)
    {
        var blob = new BlobBuilder();
        LocalVariablesEncoder encoder = new BlobEncoder(blob).LocalVariableSignature(locals.Count);
        for (int slot = 0; slot < locals.Count; slot++)
        {
            IlLocal local = locals[slot];
            if (local.Index != slot) throw new IlModelException($"local {local.Index} is listed at slot {slot}");
            LocalVariableTypeEncoder variable = encoder.AddVariable();
            IlType type = Modifiers(local.Type, variable.CustomModifiers());
            if (type is IlByRefType byRef) Encode(variable.Type(isByRef: true, isPinned: local.Pinned), byRef.Element);
            else Encode(variable.Type(isByRef: false, isPinned: local.Pinned), type);
        }
        BlobHandle handle = _md.GetOrAddBlob(blob);
        if (!_standalone.TryGetValue(handle, out StandaloneSignatureHandle signature))
            _standalone.Add(handle, signature = _md.AddStandaloneSignature(handle));
        return signature;
    }

    private void EncodeReturn(ReturnTypeEncoder encoder, IlType returnType)
    {
        IlType type = Modifiers(returnType, encoder.CustomModifiers());
        switch (type)
        {
            case IlPrimitiveType { Kind: IlPrimitive.Void }: encoder.Void(); break;
            case IlByRefType byRef: Encode(encoder.Type(isByRef: true), byRef.Element); break;
            default: Encode(encoder.Type(), type); break;
        }
    }

    private void EncodeParameter(ParameterTypeEncoder encoder, IlType parameterType)
    {
        IlType type = Modifiers(parameterType, encoder.CustomModifiers());
        if (type is IlByRefType byRef) Encode(encoder.Type(isByRef: true), byRef.Element);
        else Encode(encoder.Type(), type);
    }

    /// <summary>Writes the custom modifiers that wrap <paramref name="type"/>, outermost first (ECMA-335 II.23.2.7), and
    /// returns the type under them.</summary>
    private IlType Modifiers(IlType type, CustomModifiersEncoder encoder)
    {
        while (type is IlModifiedType modified)
        {
            encoder = encoder.AddModifier(Type(modified.Modifier), isOptional: !modified.Required);
            type = modified.Element;
        }
        return type;
    }

    /// <summary>A type inside a signature (ECMA-335 II.23.2.12).</summary>
    public void Encode(SignatureTypeEncoder encoder, IlType type)
    {
        switch (type)
        {
            case IlModifiedType:
                Encode(encoder, Modifiers(type, encoder.CustomModifiers()));
                break;
            case IlPrimitiveType primitive:
                encoder.PrimitiveType(PrimitiveCode(primitive.Kind));
                break;
            case IlTypeDef or IlTypeRef:
                encoder.Type(Type(type), type.IsValueType);
                break;
            case IlArrayType array:
                Encode(encoder.SZArray(), array.Element);
                break;
            case IlGenericInstanceType instance:
                GenericTypeArgumentsEncoder arguments = encoder.GenericInstantiation(Type(instance.Definition), instance.Arguments.Length, instance.IsValueType);
                foreach (IlType argument in instance.Arguments) Encode(arguments.AddArgument(), argument);
                break;
            case IlGenericParameterType parameter when parameter.OfMethodDefinition:
                encoder.GenericMethodTypeParameter(parameter.Index);
                break;
            case IlGenericParameterType parameter:
                encoder.GenericTypeParameter(parameter.Index);
                break;
            case IlByRefType:
                throw new IlModelException($"{type} stands inside a signature where only a parameter, a return, a local or a field may be a managed pointer (ECMA-335 II.23.2.12)");
            default:
                throw new IlModelException($"the SRM writer has no encoding for the type {type} ({type.GetType().Name})");
        }
    }

    private static PrimitiveTypeCode PrimitiveCode(IlPrimitive kind) => kind switch
    {
        IlPrimitive.Boolean => PrimitiveTypeCode.Boolean,
        IlPrimitive.Char => PrimitiveTypeCode.Char,
        IlPrimitive.SByte => PrimitiveTypeCode.SByte,
        IlPrimitive.Byte => PrimitiveTypeCode.Byte,
        IlPrimitive.Int16 => PrimitiveTypeCode.Int16,
        IlPrimitive.UInt16 => PrimitiveTypeCode.UInt16,
        IlPrimitive.Int32 => PrimitiveTypeCode.Int32,
        IlPrimitive.UInt32 => PrimitiveTypeCode.UInt32,
        IlPrimitive.Int64 => PrimitiveTypeCode.Int64,
        IlPrimitive.UInt64 => PrimitiveTypeCode.UInt64,
        IlPrimitive.Single => PrimitiveTypeCode.Single,
        IlPrimitive.Double => PrimitiveTypeCode.Double,
        IlPrimitive.String => PrimitiveTypeCode.String,
        IlPrimitive.Object => PrimitiveTypeCode.Object,
        IlPrimitive.IntPtr => PrimitiveTypeCode.IntPtr,
        IlPrimitive.UIntPtr => PrimitiveTypeCode.UIntPtr,
        _ => throw new IlModelException($"{kind} stands in a signature where only a return type may be void"),
    };

    private StringHandle String(string value) => value.Length == 0 ? default : _md.GetOrAddString(value);
}
