// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Mono.Cecil;
using Mono.Cecil.Cil;
using Mono.Collections.Generic;
using WiseOwl.Cobol.Backend.Cil.Model;
using CecilFieldAttributes = Mono.Cecil.FieldAttributes;
using CecilMethodAttributes = Mono.Cecil.MethodAttributes;
using CecilMethodImplAttributes = Mono.Cecil.MethodImplAttributes;
using CecilTypeAttributes = Mono.Cecil.TypeAttributes;

namespace WiseOwl.Cobol.Backend.Cil.Cecil;

/// <summary>
/// ONE <see cref="IlModule"/> AS A MONO.CECIL <see cref="ModuleDefinition"/> (kb/Work PB6834; DESIGN-backend-abstraction
/// section 3.5). Every seam object maps to one Cecil object, cached by reference, so one seam reference is one Cecil
/// reference and one metadata row. References are built by hand (a <see cref="TypeReference"/> bound to its
/// <see cref="AssemblyNameReference"/>); nothing is imported from a <see cref="System.Type"/> and nothing is resolved.
/// Every instruction keeps the form the seam chose: no <c>OptimizeMacros</c>, no <c>SimplifyMacros</c>.
/// </summary>
internal sealed class CecilModuleBuilder
{
    private readonly IlModule _source;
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

    /// <summary>The module's one import scope: no parent and no imports (COBOL has none). Every method's root local scope
    /// names it, as the System.Reflection.Metadata writer's do, so the PDB holds one ImportScope row; Cecil writes one row
    /// per distinct (parent, imports), and every root shares this object.</summary>
    private readonly ImportDebugInformation _rootImport = new();

    private CecilModuleBuilder(IlModule source)
    {
        _source = source;
        var name = new AssemblyNameDefinition(source.AssemblyName, source.AssemblyVersion)
        {
            HashAlgorithm = AssemblyHashAlgorithm.SHA1,
            Attributes = 0,
            Culture = "",
        };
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
        // each GenericParameter has a position (Cecil writes a VAR or MVAR and the position, nothing of the owner).
        _typeParameterOwner = new TypeReference("", "<generic parameters>", _module, null);
        _methodParameterOwner = new MethodReference("<generic parameters>", Primitive(IlPrimitive.Void));
    }

    /// <summary>The Cecil module for <paramref name="source"/>, and the methods whose bodies the writer checks after
    /// writing (<see cref="CecilWriter"/>).</summary>
    public static (ModuleDefinition Module, IReadOnlyList<(IlMethodDef Seam, MethodDefinition Cecil)> Bodies) Build(IlModule source)
    {
        var builder = new CecilModuleBuilder(source);
        builder.BuildAll();
        return (builder._module, builder._bodies);
    }

    /// <summary>
    /// Cecil spells a built-in type in a signature by its element-type byte only through its <see cref="TypeSystem"/>,
    /// whose types carry that byte; and the type system, on first use, adds an <c>mscorlib</c> reference when the module
    /// references no core library. A built-in type in a SIGNATURE writes no scope, so the scope is pinned to a stand-in
    /// that is removed before anything is written: the type system never adds a row the seam did not state. A built-in
    /// type named as a TOKEN is a TypeRef into <see cref="IlModule.CoreLibrary"/> (<see cref="PrimitiveToken"/>), never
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
            foreach (IlFieldDef field in seam.Fields) AddAttributes(((FieldDefinition)Field(field)).CustomAttributes, field.Attributes);
            foreach (IlMethodDef method in seam.Methods) AddAttributes(((MethodDefinition)Method(method)).CustomAttributes, method.Attributes);
        }
        AddAttributes(_module.Assembly.CustomAttributes, _source.AssemblyAttributes);

        switch (_source.Kind, _source.EntryPoint)
        {
            case (IlModuleKind.ConsoleApplication, null):
                throw new IlModelException($"the console application {_source.AssemblyName} has no entry point");
            case (IlModuleKind.Library, not null):
                throw new IlModelException($"the library {_source.AssemblyName} states an entry point");
            case (_, { } entry):
                _module.EntryPoint = (MethodDefinition)Method(entry);
                break;
        }

        foreach (IlDocument document in _source.Documents)
            if (!_documents.ContainsKey(document))
                throw new IlModelException($"the document {document.Name} is named by no sequence point; Mono.Cecil writes only the documents a point names");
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
        if (cecil.IsValueType != seam.IsValueType)
            throw new IlModelException($"{seam} is stated {(seam.IsValueType ? "a value type" : "a reference type")} and its base type {seam.BaseType} says otherwise");
        foreach (IlType face in seam.Interfaces) cecil.Interfaces.Add(new InterfaceImplementation(TokenType(face)));
        foreach (IlFieldDef field in seam.Fields)
        {
            var cecilField = new FieldDefinition(field.Name, (CecilFieldAttributes)field.Flags, Type(field.FieldType));
            cecil.Fields.Add(cecilField);
            _fields.Add(field, cecilField);
        }
        foreach (IlMethodDef method in seam.Methods)
        {
            if (method.Signature.GenericArity != 0)
                throw new IlModelException($"{method} is a generic method definition; the seam names no generic parameters to define");
            var cecilMethod = new MethodDefinition(method.Name, (CecilMethodAttributes)method.Flags, Type(method.Signature.ReturnType))
            {
                ImplAttributes = (CecilMethodImplAttributes)method.ImplFlags,
                HasThis = method.Signature.HasThis,
            };
            for (int i = 0; i < method.Signature.Parameters.Length; i++)
                cecilMethod.Parameters.Add(new ParameterDefinition(method.ParameterNames[i], ParameterAttributes.None, Type(method.Signature.Parameters[i])));
            cecil.Methods.Add(cecilMethod);
            _methods.Add(method, cecilMethod);

            // Cecil writes a body exactly when the flags allow one; the seam must agree, or a body would be dropped or an
            // empty one invented.
            if (cecilMethod.HasBody != method.Body is not null)
                throw new IlModelException(method.Body is null
                    ? $"{method} has no body and its flags require one"
                    : $"{method} has a body and its flags allow none");
            if (method.Body is not null) _bodies.Add((method, cecilMethod));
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

    /// <summary>The type as a SIGNATURE spells it: a built-in type is its element-type byte.</summary>
    private TypeReference Type(IlType seam) => seam is IlPrimitiveType primitive ? Primitive(primitive.Kind) : Composite(seam);

    /// <summary>The type as a TOKEN names it (an instruction's operand, a catch type, a base type, an interface, a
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
            _ => throw new IlModelException($"the Cecil writer has no built-in type {kind}"),
        };
    }

    private TypeReference PrimitiveToken(IlPrimitive kind)
    {
        if (!_primitiveTokens.TryGetValue(kind, out TypeReference? reference))
        {
            IlAssemblyRef coreLibrary = _source.CoreLibrary
                ?? throw new IlModelException($"the built-in type {kind} is named as a token and the module states no core library");
            bool isValueType = kind is not (IlPrimitive.String or IlPrimitive.Object);
            reference = new TypeReference("System", kind.ToString(), _module, Assembly(coreLibrary), isValueType);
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
            IlTypeDef d => throw new IlModelException($"{d} is not a type definition of this module"),
            _ => throw new IlModelException($"the Cecil writer cannot state the type {seam}"),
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
            case IlMethodDef d:
                throw new IlModelException($"{d} is not a method definition of this module");
            default:
                throw new IlModelException($"the Cecil writer cannot state the method {seam}");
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
            IlFieldDef d => throw new IlModelException($"{d} is not a field definition of this module"),
            _ => throw new IlModelException($"the Cecil writer cannot state the field {seam}"),
        };
        _fields.Add(seam, cecil);
        return cecil;
    }

    private void AddAttributes(Collection<CustomAttribute> target, IReadOnlyList<IlAttribute> attributes)
    {
        foreach (IlAttribute attribute in attributes)
            target.Add(new CustomAttribute(Method(attribute.Constructor), CecilAttributeBlob.Encode(attribute)));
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
            if (local.Index != i) throw new IlModelException($"{seam}: local {i} states the slot {local.Index}");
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
            instructions[i].Operand = Operand(seam, method, body, i, op, variables, instructions);
            cecil.Instructions.Add(instructions[i]);
        }

        foreach (IlExceptionRegion region in body.Regions)
        {
            var handler = new ExceptionHandler(region.Kind switch
            {
                IlRegionKind.Catch => ExceptionHandlerType.Catch,
                IlRegionKind.Filter => ExceptionHandlerType.Filter,
                IlRegionKind.Finally => ExceptionHandlerType.Finally,
                IlRegionKind.Fault => ExceptionHandlerType.Fault,
                _ => throw new IlModelException($"{seam}: the Cecil writer has no exception clause kind {region.Kind}"),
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

        if (!body.Scopes.IsEmpty) method.DebugInformation.Scope = Scopes(seam, body, instructions, variables, _rootImport);
    }

    /// <summary>The body's local scopes as Cecil's tree. Cecil writes the tree in pre-order with children in the order
    /// added, which is the seam's list order (start ascending, then length descending): each scope's parent precedes it.</summary>
    private static ScopeDebugInformation Scopes(IlMethodDef seam, IlBody body, Instruction[] instructions, VariableDefinition[] variables,
        ImportDebugInformation import)
    {
        var scopes = new ScopeDebugInformation[body.Scopes.Length];
        for (int i = 0; i < body.Scopes.Length; i++)
        {
            IlLocalScope scope = body.Scopes[i];
            if ((i == 0) != (scope.Parent < 0) || scope.Parent >= i)
                throw new IlModelException($"{seam}: local scope {i} names the parent {scope.Parent}; the root is first and every parent precedes its child");
            if (scope.Start < 0 || scope.Start >= instructions.Length || scope.End > instructions.Length)
                throw new IlModelException($"{seam}: the local scope [{scope.Start},{scope.End}) lies outside the body");
            var cecil = new ScopeDebugInformation(instructions[scope.Start], At(instructions, scope.End));
            foreach (IlLocal local in scope.Locals)
            {
                if (local.Name is null) throw new IlModelException($"{seam}: local {local.Index} is in a scope and has no name");
                if (local.Index < 0 || local.Index >= variables.Length) throw new IlModelException($"{seam}: a scope names local {local.Index}, which the body does not declare");
                cecil.Variables.Add(new VariableDebugInformation(variables[local.Index], local.Name));
            }
            scopes[i] = cecil;
            if (i > 0) scopes[scope.Parent].Scopes.Add(cecil);
        }
        scopes[0].Import = import;
        return scopes[0];
    }

    /// <summary>The instruction at an exclusive end: null for the body's end, as Cecil states it.</summary>
    private static Instruction? At(Instruction[] instructions, int index) => index == instructions.Length ? null : instructions[index];

    private object? Operand(IlMethodDef seam, MethodDefinition method, IlBody body, int index, OpCode op,
        VariableDefinition[] variables, Instruction[] instructions)
    {
        IlInstruction ins = body.Instructions[index];
        switch (op.OperandType)
        {
            case OperandType.InlineNone:
                return null;
            case OperandType.ShortInlineI:
                return (sbyte)Checked(seam, index, ins.Value, sbyte.MinValue, sbyte.MaxValue);
            case OperandType.InlineI:
                return (int)Checked(seam, index, ins.Value, int.MinValue, int.MaxValue);
            case OperandType.InlineI8:
                return ins.Value;
            case OperandType.ShortInlineR:
                return BitConverter.Int32BitsToSingle((int)Checked(seam, index, ins.Value, int.MinValue, int.MaxValue));
            case OperandType.InlineR:
                return BitConverter.Int64BitsToDouble(ins.Value);
            case OperandType.ShortInlineVar:
            case OperandType.InlineVar:
            {
                long slot = Checked(seam, index, ins.Value, 0, op.OperandType == OperandType.ShortInlineVar ? byte.MaxValue : ushort.MaxValue - 1);
                return slot < variables.Length ? variables[slot] : throw new IlModelException($"{seam}: instruction {index} names local {slot} of {variables.Length}");
            }
            case OperandType.ShortInlineArg:
            case OperandType.InlineArg:
            {
                long argument = Checked(seam, index, ins.Value, 0, op.OperandType == OperandType.ShortInlineArg ? byte.MaxValue : ushort.MaxValue - 1);
                if (method.HasThis && argument == 0) return method.Body.ThisParameter;
                int parameter = (int)argument - (method.HasThis ? 1 : 0);
                return parameter < method.Parameters.Count
                    ? method.Parameters[parameter]
                    : throw new IlModelException($"{seam}: instruction {index} names argument {argument}");
            }
            case OperandType.ShortInlineBrTarget:
            case OperandType.InlineBrTarget:
            {
                long target = ins.Value;
                if (target < 0 || target >= instructions.Length)
                    throw new IlModelException($"{seam}: instruction {index} branches to instruction {target} of {instructions.Length}");
                if (op.OperandType == OperandType.ShortInlineBrTarget)
                {
                    // Mono.Cecil truncates an over-long short displacement silently (D1 re-run section 2.4); the seam
                    // chose the form, and a displacement that does not fit it is a seam defect stated here, not written.
                    int displacement = body.OffsetOf((int)target) - body.EndOffsetOf(index);
                    if (displacement is < sbyte.MinValue or > sbyte.MaxValue)
                        throw new IlModelException($"{seam}: the short branch at instruction {index} spans {displacement} bytes");
                }
                return instructions[target];
            }
            case OperandType.InlineSwitch:
            {
                if (ins.Reference is not ImmutableArray<int> targets)
                    throw new IlModelException($"{seam}: the switch at instruction {index} carries no jump table");
                var cecilTargets = new Instruction[targets.Length];
                for (int t = 0; t < targets.Length; t++)
                {
                    if (targets[t] < 0 || targets[t] >= instructions.Length)
                        throw new IlModelException($"{seam}: the switch at instruction {index} jumps to instruction {targets[t]} of {instructions.Length}");
                    cecilTargets[t] = instructions[targets[t]];
                }
                return cecilTargets;
            }
            case OperandType.InlineString:
                return ins.Reference as string ?? throw new IlModelException($"{seam}: instruction {index} ({ins.Op}) carries no string");
            case OperandType.InlineType:
                return ins.Reference is IlType type ? TokenType(type) : throw new IlModelException($"{seam}: instruction {index} ({ins.Op}) carries no type");
            case OperandType.InlineMethod:
                return ins.Reference is IlMethod called ? Method(called) : throw new IlModelException($"{seam}: instruction {index} ({ins.Op}) carries no method");
            case OperandType.InlineField:
                return ins.Reference is IlField field ? Field(field) : throw new IlModelException($"{seam}: instruction {index} ({ins.Op}) carries no field");
            case OperandType.InlineTok:
                return ins.Reference switch
                {
                    IlType tokenType => TokenType(tokenType),
                    IlMethod member => Method(member),
                    IlField tokenField => Field(tokenField),
                    _ => throw new IlModelException($"{seam}: instruction {index} ({ins.Op}) carries no token"),
                };
            default:
                throw new IlModelException($"{seam}: the Cecil writer cannot state the operand of {ins.Op} ({op.OperandType})");
        }
    }

    private static long Checked(IlMethodDef seam, int index, long value, long min, long max) =>
        value >= min && value <= max
            ? value
            : throw new IlModelException($"{seam}: the operand {value} of instruction {index} does not fit its form ({min} to {max})");
}
