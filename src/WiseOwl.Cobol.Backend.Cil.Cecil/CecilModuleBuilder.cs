// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics;
using Mono.Cecil;
using Mono.Cecil.Cil;
using Mono.Collections.Generic;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Backend;
using CecilFieldAttributes = Mono.Cecil.FieldAttributes;
using CecilMethodAttributes = Mono.Cecil.MethodAttributes;
using CecilMethodImplAttributes = Mono.Cecil.MethodImplAttributes;
using CecilTypeAttributes = Mono.Cecil.TypeAttributes;

namespace WiseOwl.Cobol.Backend.Cil.Cecil;

/// <summary>
/// One <see cref="IlFinishedModule"/> as a Mono.Cecil <see cref="ModuleDefinition"/>.
/// Every seam object maps to one Cecil object, cached by reference, so one seam reference is one Cecil
/// reference and one metadata row. References are built by hand (a <see cref="TypeReference"/> bound to its
/// <see cref="AssemblyNameReference"/>); nothing is imported from a <see cref="System.Type"/> and nothing is resolved.
/// Every instruction keeps the form the seam chose: no <c>OptimizeMacros</c>, no <c>SimplifyMacros</c>.
/// </summary>
internal sealed class CecilModuleBuilder
{
    private readonly IlFinishedModule _source;
    private readonly ModuleDefinition _module;
    private readonly Dictionary<IlAssemblyRef, AssemblyNameReference> _assemblies = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<IlType, TypeReference> _types = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<IlPrimitive, TypeReference> _primitiveTokens = [];
    private readonly Dictionary<IlMethod, MethodReference> _methods = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<IlField, FieldReference> _fields = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<IlDocument, Document> _documents = new(ReferenceEqualityComparer.Instance);
    private readonly List<(IlMethodDef Seam, MethodDefinition Cecil)> _bodies = [];
    private readonly TypeReference _typeParameterOwner;
    private readonly MethodReference _methodParameterOwner;

    /// <summary>The import scope every local scope names (<see cref="IlFinishedModule.ImportScope"/>): the innermost of the
    /// module's chain, each scope's parent its encloser's object, so Cecil writes the chain's rows root first as the System.Reflection.Metadata
    /// writer does (Cecil writes a scope's parent before it, and one row per distinct parent and imports). Made on first use.</summary>
    private ImportDebugInformation? _methodImport;

    private CecilModuleBuilder(IlFinishedModule source)
    {
        _source = source;
        var name = new AssemblyNameDefinition(source.AssemblyName, source.AssemblyVersion)
        {
            HashAlgorithm = AssemblyHashAlgorithm.SHA1,
            Attributes = 0,
            Culture = "",
        };
        if (source.StrongName is { } strong) name.PublicKey = [.. strong.PublicKey];   // for which the writer leaves the signature its room
        AssemblyDefinition assembly = AssemblyDefinition.CreateAssembly(name, source.ModuleName, new ModuleParameters
        {
            Kind = source.Kind == IlModuleKind.ConsoleApplication ? ModuleKind.Console : ModuleKind.Dll,
            Runtime = TargetRuntime.Net_4_0,
            Architecture = TargetArchitecture.I386,
            AssemblyResolver = NoLoadAssemblyResolver.Instance,
        });
        _module = assembly.MainModule;

        // The assembly references in the seam's order, before anything can add one.
        foreach (IlAssemblyRef reference in source.AssemblyReferences) Assembly(reference);
        PinBuiltInTypes();

        // Owners for the positional generic parameters (!n, !!n) a signature names: never written, they exist only so
        // each GenericParameter has a position (Cecil writes a var or MVAR and the position, nothing of the owner).
        _typeParameterOwner = new TypeReference("", "<generic parameters>", _module, null);
        _methodParameterOwner = new MethodReference("<generic parameters>", Primitive(IlPrimitive.Void));
    }

    /// <summary>The Cecil module for <paramref name="source"/>, and the methods whose bodies the writer checks after
    /// writing (<see cref="CecilWriter"/>).</summary>
    public static (ModuleDefinition Module, IReadOnlyList<(IlMethodDef Seam, MethodDefinition Cecil)> Bodies) Build(IlFinishedModule source)
    {
        var builder = new CecilModuleBuilder(source);
        builder.BuildAll();
        return (builder._module, builder._bodies);
    }

    /// <summary>
    /// Cecil spells a built-in type in a signature by its element-type byte only through its <see cref="TypeSystem"/>,
    /// whose types carry that byte; and the type system, on first use, adds an <c>mscorlib</c> reference when the module
    /// references no core library. A built-in type in a signature writes no scope, so the scope is pinned to a stand-in
    /// that is removed before anything is written: the type system never adds a row the seam did not state. A built-in
    /// type named as a token is a TypeRef into <see cref="IlModule.CoreLibrary"/> (<see cref="PrimitiveToken"/>), never
    /// one of these.
    /// </summary>
    private void PinBuiltInTypes()
    {
        if (_module.Assembly.Name.Name is "mscorlib" or "System.Runtime" or "System.Private.CoreLib" or "netstandard")
            throw new IlModelException($"the assembly name {_module.Assembly.Name.Name} is a core library's; Mono.Cecil would read built-in types from it");
        var standIn = new AssemblyNameReference("mscorlib", new Version(4, 0, 0, 0));
        _module.AssemblyReferences.Add(standIn);
        _ = _module.TypeSystem.Object;
        _module.AssemblyReferences.Remove(standIn);
    }

    private void BuildAll()
    {
        foreach (AssemblyResource resource in _source.Resources)
            _module.Resources.Add(new EmbeddedResource(resource.Name, ManifestResourceAttributes.Public, [.. resource.Content]));

        // Pass 1: every type definition, so any signature can name any of them.
        var definitions = new List<(IlTypeDef Seam, TypeDefinition Cecil)>();
        foreach (IlTypeDef type in _source.Types) _module.Types.Add(DefineType(type, definitions));

        // Pass 2: base types, interfaces, fields and method signatures, so any body can name any member.
        foreach ((IlTypeDef seam, TypeDefinition cecil) in definitions) DefineMembers(seam, cecil);

        // Pass 3: bodies, overrides and attributes.
        foreach ((IlMethodDef seam, MethodDefinition cecil) in _bodies) DefineBody(seam, cecil);
        foreach ((IlTypeDef seam, TypeDefinition cecil) in definitions)
        {
            foreach (IlMethodOverride over in seam.Overrides)
                ((MethodDefinition)Method(over.Body)).Overrides.Add(Method(over.Declaration));
            AddAttributes(cecil.CustomAttributes, seam.Attributes);
            for (int i = 0; i < seam.Interfaces.Count; i++) AddAttributes(cecil.Interfaces[i].CustomAttributes, seam.InterfaceAttributes(i));
            for (int i = 0; i < seam.Properties.Count; i++) AddAttributes(cecil.Properties[i].CustomAttributes, seam.Properties[i].Attributes);
            foreach (IlFieldDef field in seam.Fields) AddAttributes(((FieldDefinition)Field(field)).CustomAttributes, field.Attributes);
            foreach (IlMethodDef method in seam.Methods)
            {
                var cecilMethod = (MethodDefinition)Method(method);
                AddAttributes(cecilMethod.CustomAttributes, method.Attributes);
                AddAttributes(cecilMethod.MethodReturnType.CustomAttributes, method.ReturnAttributes);
                for (int p = 0; p < method.ParameterNames.Length; p++) AddAttributes(cecilMethod.Parameters[p].CustomAttributes, method.ParameterAttributes(p));
            }
        }
        AddAttributes(_module.Assembly.CustomAttributes, _source.AssemblyAttributes);

        if (_source.EntryPoint is { } entry) _module.EntryPoint = (MethodDefinition)Method(entry);
    }

    private TypeDefinition DefineType(IlTypeDef seam, List<(IlTypeDef, TypeDefinition)> definitions)
    {
        var cecil = new TypeDefinition(seam.Namespace, seam.Name, (CecilTypeAttributes)seam.Flags);
        _types.Add(seam, cecil);
        definitions.Add((seam, cecil));
        foreach (IlTypeDef nested in seam.NestedTypes) cecil.NestedTypes.Add(DefineType(nested, definitions));
        return cecil;
    }

    private void DefineMembers(IlTypeDef seam, TypeDefinition cecil)
    {
        if (seam.BaseType is { } baseType) cecil.BaseType = TokenType(baseType);
        foreach (IlType face in seam.Interfaces) cecil.Interfaces.Add(new InterfaceImplementation(TokenType(face)));
        foreach (IlFieldDef field in seam.Fields)
        {
            var cecilField = new FieldDefinition(field.Name, (CecilFieldAttributes)field.Flags, Type(field.FieldType));
            cecil.Fields.Add(cecilField);
            _fields.Add(field, cecilField);
        }
        foreach (IlMethodDef method in seam.Methods)
        {
            var cecilMethod = new MethodDefinition(method.Name, (CecilMethodAttributes)method.Flags, Type(method.Signature.ReturnType))
            {
                ImplAttributes = (CecilMethodImplAttributes)method.ImplFlags,
                HasThis = method.Signature.HasThis,
            };
            for (int i = 0; i < method.Signature.Parameters.Length; i++)
                cecilMethod.Parameters.Add(new ParameterDefinition(method.ParameterNames[i], ParameterAttributes.None, Type(method.Signature.Parameters[i])));
            cecil.Methods.Add(cecilMethod);
            _methods.Add(method, cecilMethod);

            // Cecil writes a body exactly when its flags allow one (MethodDefinition.HasBody), the rule IlModuleValidator
            // holds the seam to.
            if (method.Body is not null) _bodies.Add((method, cecilMethod));
        }
        foreach (IlPropertyDef property in seam.Properties)
        {
            var getter = (MethodDefinition)Method(property.Getter);
            cecil.Properties.Add(new PropertyDefinition(property.Name, Mono.Cecil.PropertyAttributes.None, getter.ReturnType)
            {
                HasThis = property.HasThis, GetMethod = getter, SetMethod = property.Setter is { } setter ? (MethodDefinition)Method(setter) : null,
            });
        }
    }

    // ---- references ----------------------------------------------------------------------------------------------

    private AssemblyNameReference Assembly(IlAssemblyRef seam)
    {
        if (!_assemblies.TryGetValue(seam, out AssemblyNameReference? cecil))
        {
            cecil = new AssemblyNameReference(seam.Name, seam.Version)
            {
                PublicKeyToken = seam.PublicKeyToken.IsDefaultOrEmpty ? [] : seam.PublicKeyToken.ToArray(),
                Culture = "",
            };
            _module.AssemblyReferences.Add(cecil);
            _assemblies.Add(seam, cecil);
        }
        return cecil;
    }

    /// <summary>The type as a signature spells it: a built-in type is its element-type byte.</summary>
    private TypeReference Type(IlType seam) => seam is IlPrimitiveType primitive ? Primitive(primitive.Kind) : Composite(seam);

    /// <summary>The type as a token names it (an instruction's operand, a catch type, a base type, an interface, a
    /// member's parent): a built-in type is a TypeRef into the core library (<see cref="IlModule.CoreLibrary"/>;
    /// ECMA-335 II.23.2.14 has no TypeSpec for one).</summary>
    private TypeReference TokenType(IlType seam) => seam is IlPrimitiveType primitive ? PrimitiveToken(primitive.Kind) : Composite(seam);

    private TypeReference Primitive(IlPrimitive kind)
    {
        TypeSystem system = _module.TypeSystem;
        return kind switch
        {
            IlPrimitive.Void => system.Void,
            IlPrimitive.Boolean => system.Boolean,
            IlPrimitive.Char => system.Char,
            IlPrimitive.SByte => system.SByte,
            IlPrimitive.Byte => system.Byte,
            IlPrimitive.Int16 => system.Int16,
            IlPrimitive.UInt16 => system.UInt16,
            IlPrimitive.Int32 => system.Int32,
            IlPrimitive.UInt32 => system.UInt32,
            IlPrimitive.Int64 => system.Int64,
            IlPrimitive.UInt64 => system.UInt64,
            IlPrimitive.Single => system.Single,
            IlPrimitive.Double => system.Double,
            IlPrimitive.String => system.String,
            IlPrimitive.Object => system.Object,
            IlPrimitive.IntPtr => system.IntPtr,
            IlPrimitive.UIntPtr => system.UIntPtr,
            _ => throw new UnreachableException($"IlModuleValidator admits no built-in type {kind}"),
        };
    }

    private TypeReference PrimitiveToken(IlPrimitive kind)
    {
        if (!_primitiveTokens.TryGetValue(kind, out TypeReference? reference))
        {
            IlAssemblyRef coreLibrary = _source.CoreLibrary!;
            IlPrimitiveType primitive = IlPrimitiveType.Of(kind);
            reference = new TypeReference(IlPrimitiveType.ClrNamespace, primitive.ClrName, _module, Assembly(coreLibrary), primitive.IsValueType);
            _primitiveTokens.Add(kind, reference);
        }
        return reference;
    }

    private TypeReference Composite(IlType seam)
    {
        if (_types.TryGetValue(seam, out TypeReference? cecil)) return cecil;
        cecil = seam switch
        {
            IlTypeRef r => new TypeReference(r.Namespace, r.Name, _module, Assembly(r.Assembly), r.IsValueType)
            {
                DeclaringType = r.Enclosing is null ? null : Composite(r.Enclosing),
            },
            IlArrayType a => new ArrayType(Type(a.Element)),
            IlByRefType b => new ByReferenceType(Type(b.Element)),
            IlModifiedType m => m.Required
                ? new RequiredModifierType(TokenType(m.Modifier), Type(m.Element))
                : new OptionalModifierType(TokenType(m.Modifier), Type(m.Element)),
            IlGenericInstanceType g => GenericInstance(g),
            IlGenericParameterType p => GenericParameter(p),
            _ => throw new UnreachableException($"IlModuleValidator admits no type {seam} here"),
        };
        _types.Add(seam, cecil);
        return cecil;
    }

    private GenericInstanceType GenericInstance(IlGenericInstanceType seam)
    {
        var cecil = new GenericInstanceType(Composite(seam.Definition));
        foreach (IlType argument in seam.Arguments) cecil.GenericArguments.Add(Type(argument));
        return cecil;
    }

    private GenericParameter GenericParameter(IlGenericParameterType seam)
    {
        Collection<GenericParameter> owned = seam.OfMethodDefinition ? _methodParameterOwner.GenericParameters : _typeParameterOwner.GenericParameters;
        IGenericParameterProvider owner = seam.OfMethodDefinition ? _methodParameterOwner : _typeParameterOwner;
        while (owned.Count <= seam.Index) owned.Add(new GenericParameter(owner));
        return owned[seam.Index];
    }

    private MethodReference Method(IlMethod seam)
    {
        if (_methods.TryGetValue(seam, out MethodReference? cecil)) return cecil;
        switch (seam)
        {
            case IlMethodRef r:
            {
                var reference = new MethodReference(r.Name, Type(r.Signature.ReturnType), TokenType(r.DeclaringType))
                {
                    HasThis = r.Signature.HasThis,
                };
                for (int i = 0; i < r.Signature.GenericArity; i++) reference.GenericParameters.Add(new GenericParameter(reference));
                foreach (IlType parameter in r.Signature.Parameters) reference.Parameters.Add(new ParameterDefinition(Type(parameter)));
                cecil = reference;
                break;
            }
            case IlMethodInstance m:
            {
                var instance = new GenericInstanceMethod(Method(m.Definition));
                foreach (IlType argument in m.Arguments) instance.GenericArguments.Add(Type(argument));
                cecil = instance;
                break;
            }
            default:
                throw new UnreachableException($"IlModuleValidator admits no method {seam} here");
        }
        _methods.Add(seam, cecil);
        return cecil;
    }

    private FieldReference Field(IlField seam)
    {
        if (_fields.TryGetValue(seam, out FieldReference? cecil)) return cecil;
        cecil = seam switch
        {
            IlFieldRef r => new FieldReference(r.Name, Type(r.FieldType), TokenType(r.DeclaringType)),
            _ => throw new UnreachableException($"IlModuleValidator admits no field {seam} here"),
        };
        _fields.Add(seam, cecil);
        return cecil;
    }

    private void AddAttributes(Collection<CustomAttribute> target, IReadOnlyList<IlAttribute> attributes)
    {
        foreach (IlAttribute attribute in attributes)
            target.Add(new CustomAttribute(Method(attribute.Constructor), IlAttributeBlob.Encode(attribute)));
    }

    private Document Document(IlDocument seam)
    {
        if (!_documents.TryGetValue(seam, out Document? cecil))
        {
            cecil = new Document(seam.Name) { LanguageGuid = IlDocument.CobolLanguage };
            _documents.Add(seam, cecil);
        }
        return cecil;
    }

    // ---- bodies --------------------------------------------------------------------------------------------------

    private void DefineBody(IlMethodDef seam, MethodDefinition method)
    {
        IlBody body = seam.Body!;
        MethodBody cecil = method.Body;
        cecil.InitLocals = body.InitLocals;

        var variables = new VariableDefinition[body.Locals.Length];
        for (int i = 0; i < body.Locals.Length; i++)
        {
            IlLocal local = body.Locals[i];
            TypeReference type = Type(local.Type);
            variables[i] = new VariableDefinition(local.Pinned ? new PinnedType(type) : type);
            cecil.Variables.Add(variables[i]);
        }

        // Placeholders first, one per instruction, so a branch can name any instruction; then each takes its final form.
        ImmutableArray<IlInstruction> code = body.Instructions;
        var instructions = new Instruction[code.Length];
        for (int i = 0; i < code.Length; i++) instructions[i] = Instruction.Create(OpCodes.Nop);
        for (int i = 0; i < code.Length; i++)
        {
            OpCode op = CecilOpCodes.Of(code[i].Op);
            instructions[i].OpCode = op;
            instructions[i].Operand = Operand(method, body, i, op, variables, instructions);
            cecil.Instructions.Add(instructions[i]);
        }

        foreach (IlExceptionRegion region in body.Regions)
        {
            var handler = new ExceptionHandler(region.Kind switch
            {
                IlRegionKind.Catch => ExceptionHandlerType.Catch,
                IlRegionKind.Filter => ExceptionHandlerType.Filter,
                IlRegionKind.Finally => ExceptionHandlerType.Finally,
                _ => throw new UnreachableException($"IlModuleValidator admits no {region.Kind} clause"),
            })
            {
                TryStart = instructions[region.TryStart],
                TryEnd = At(instructions, region.TryEnd),
                HandlerStart = instructions[region.HandlerStart],
                HandlerEnd = At(instructions, region.HandlerEnd),
                FilterStart = region.Kind == IlRegionKind.Filter ? instructions[region.FilterStart] : null,
                CatchType = region.CatchType is null ? null : TokenType(region.CatchType),
            };
            cecil.ExceptionHandlers.Add(handler);
        }

        // A method whose DebugInformation is never touched is skipped by Cecil's portable PDB writer, and a module none of whose methods holds a
        // point or scope then gets no MethodDebugInformation table, where the portable PDB format (Portable PDB 1.1, MethodDebugInformation table:
        // "the table has exactly the same number of rows as the MethodDef table") and System.Reflection.Metadata's GetSequencePoints require one row
        // per MethodDef.
        _ = method.DebugInformation;

        foreach (IlSequencePoint point in body.SequencePoints)
        {
            method.DebugInformation.SequencePoints.Add(new SequencePoint(instructions[point.Instruction], Document(point.Document))
            {
                StartLine = point.StartLine,
                StartColumn = point.StartColumn,
                EndLine = point.EndLine,
                EndColumn = point.EndColumn,
            });
        }

        if (!body.Scopes.IsEmpty) method.DebugInformation.Scope = Scopes(body, instructions, variables, _methodImport ??= ImportScopes());
    }

    /// <summary>The body's local scopes as Cecil's tree. Cecil writes the tree in pre-order with children in the order
    /// added, which is the seam's list order (start ascending, then length descending): each scope's parent precedes it
    /// (IlModuleValidator). Every scope, nested ones included, names the module's one import scope, as the System.Reflection.Metadata
    /// writer's LocalScope rows do and as Roslyn writes them.</summary>
    private static ScopeDebugInformation Scopes(IlBody body, Instruction[] instructions, VariableDefinition[] variables,
        ImportDebugInformation import)
    {
        var scopes = new ScopeDebugInformation[body.Scopes.Length];
        for (int i = 0; i < body.Scopes.Length; i++)
        {
            IlLocalScope scope = body.Scopes[i];
            var cecil = new ScopeDebugInformation(instructions[scope.Start], At(instructions, scope.End)) { Import = import };
            foreach (IlLocal local in scope.Locals) cecil.Variables.Add(new VariableDebugInformation(variables[local.Index], local.Name!));
            scopes[i] = cecil;
            if (i > 0) scopes[scope.Parent].Scopes.Add(cecil);
        }
        return scopes[0];
    }

    /// <summary>The module's import scopes as Cecil's chain, each with its imports: a namespace import as <c>ImportNamespace</c>, an alias as
    /// <c>DefineTypeAlias</c> (the format's <c>AliasType</c>) of the type's token; an empty root when the module states none.</summary>
    private ImportDebugInformation ImportScopes()
    {
        if (_source.ImportScope is not { } innermost) return new ImportDebugInformation();
        ImportDebugInformation? parent = null;
        foreach (IlImportScope scope in innermost.FromRoot())
        {
            var made = new ImportDebugInformation { Parent = parent };
            foreach (IlImport import in scope.Imports)
                made.Targets.Add(import switch
                {
                    IlNamespaceImport n => new ImportTarget(ImportTargetKind.ImportNamespace) { Namespace = n.Namespace },
                    IlTypeAliasImport a => new ImportTarget(ImportTargetKind.DefineTypeAlias) { Alias = a.Alias, Type = TokenType(a.Type) },
                    _ => throw new IlModelException($"an import of no known kind: {import}"),
                });
            parent = made;
        }
        return parent!;
    }

    /// <summary>The instruction at an exclusive end: null for the body's end, as Cecil states it.</summary>
    private static Instruction? At(Instruction[] instructions, int index) => index == instructions.Length ? null : instructions[index];

    private object? Operand(MethodDefinition method, IlBody body, int index, OpCode op, VariableDefinition[] variables, Instruction[] instructions)
    {
        IlInstruction ins = body.Instructions[index];
        switch (op.OperandType)
        {
            case OperandType.InlineNone:
                return null;
            case OperandType.ShortInlineI:
                return (sbyte)ins.Value;
            case OperandType.InlineI:
                return (int)ins.Value;
            case OperandType.InlineI8:
                return ins.Value;
            case OperandType.ShortInlineR:
                return BitConverter.Int32BitsToSingle((int)ins.Value);
            case OperandType.InlineR:
                return BitConverter.Int64BitsToDouble(ins.Value);
            case OperandType.ShortInlineVar:
            case OperandType.InlineVar:
                return variables[ins.Value];
            case OperandType.ShortInlineArg:
            case OperandType.InlineArg:
                return method.HasThis && ins.Value == 0 ? method.Body.ThisParameter : method.Parameters[(int)ins.Value - (method.HasThis ? 1 : 0)];
            case OperandType.ShortInlineBrTarget:
            case OperandType.InlineBrTarget:
                // Mono.Cecil truncates an over-long short displacement silently; IlModuleValidator
                // has held every short branch to a displacement that fits.
                return instructions[ins.Value];
            case OperandType.InlineSwitch:
                return ((ImmutableArray<int>)ins.Reference!).Select(target => instructions[target]).ToArray();
            case OperandType.InlineString:
                return (string)ins.Reference!;
            case OperandType.InlineType:
                return TokenType((IlType)ins.Reference!);
            case OperandType.InlineMethod:
                return Method((IlMethod)ins.Reference!);
            case OperandType.InlineField:
                return Field((IlField)ins.Reference!);
            case OperandType.InlineTok:
                return ins.Reference switch
                {
                    IlType tokenType => TokenType(tokenType),
                    IlMethod member => Method(member),
                    IlField tokenField => Field(tokenField),
                    _ => throw new UnreachableException($"IlModuleValidator admits no {ins.Op} token {ins.Reference}"),
                };
            default:
                throw new UnreachableException($"the seam has no {ins.Op} operand of Mono.Cecil's kind {op.OperandType}");
        }
    }
}
