// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;

namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>
/// The one copy of the rules for what a writer may not write. Whether the writers must refuse a model
/// is a fact about the <see cref="IlModule"/>, not about a library, so every rule that can be
/// decided from the model lives here, and it runs in exactly one place: <see cref="IlModule.Finish"/>, the only way to the
/// <see cref="IlFinishedModule"/> an <see cref="IIlWriter"/> accepts. The two writers therefore refuse the same modules
/// with the same message; a writer keeps only a refusal its own library forces (a fact about that library), and names why.
/// <para>The rules: the module's entry point and core library; every definition, reference and signature the module names
/// (each from this module, each type where the metadata can state it: <c>void</c> only as a return, a managed pointer
/// only at the top of a parameter, return, local or field, a token never a managed pointer or a modified type, a built-in
/// type never spelled as a TypeRef into the core library, a generic parameter only inside a reference whose parent type or
/// method binds it, a generic method named by an instruction only as an instance); every type definition (a base type
/// exactly when it is no interface, a value type exactly when its base is the core library's <c>System.ValueType</c> or
/// <c>System.Enum</c>); every body (ECMA-335 II.25.4, III.1.2: offsets that are the forms' sizes, operands that fit their
/// forms, branch and switch targets in the body, macro forms that state their own operand, clauses in bounds and ordered
/// inner first, max stack); every body's debug data (the portable PDB's limits on sequence points; local scopes in its
/// order, root first, each inside its parent, naming named locals of the body); every custom attribute (ECMA-335 II.23.3);
/// and, last, every type the runtime's loader must accept (<see cref="IlTypeLoadRules"/>: abstract methods only in an abstract class, every inherited abstract
/// method overridden, every interface method mapped to an implementation, every MethodImpl row well formed).
/// <see cref="IlBodyBuilder.Build"/> produces bodies that satisfy the body rules; the rules are checked here as well
/// because a finished <see cref="IlBody"/> is a datum a writer receives, and only this check stands between it and an
/// image.</para>
/// </summary>
public static class IlModuleValidator
{
    /// <summary>Throw <see cref="IlModelException"/> naming the first rule <paramref name="module"/> breaks.
    /// <see cref="IlModule.Finish"/> is its one caller, and states the documents this returns (<see cref="IlFinishedModule.Documents"/>).</summary>
    internal static IReadOnlyList<IlDocument> Validate(IlModule module)
    {
        var walk = new Walk(module);
        walk.Run();
        return walk.Pointed;
    }

    private sealed class Walk(IlModule module)
    {
        private readonly HashSet<IlTypeDef> _types = new(ReferenceEqualityComparer.Instance);
        private readonly HashSet<IlMethodDef> _methods = new(ReferenceEqualityComparer.Instance);
        private readonly HashSet<IlFieldDef> _fields = new(ReferenceEqualityComparer.Instance);
        private readonly HashSet<IlAssemblyRef> _assemblies = new(module.AssemblyReferences, ReferenceEqualityComparer.Instance);
        private readonly HashSet<IlDocument> _documents = new(module.Documents, ReferenceEqualityComparer.Instance);
        private readonly HashSet<IlDocument> _pointed = new(ReferenceEqualityComparer.Instance);

        /// <summary>The generic parameters bound where a type is being checked: none in a definition (the module defines no
        /// generic), and inside a reference's signature those of its parent type (<c>!n</c>) and its method (<c>!!n</c>).</summary>
        private (int Type, int Method) _bound;

        /// <summary>The types, methods and fields an instruction names that are already checked. The check of an operand is a function of the
        /// reference alone (an instruction checks under the definition's bound, which binds nothing), so a reference named again passes again,
        /// and a large body names the same few references thousands of times.</summary>
        private readonly HashSet<object> _operands = new(ReferenceEqualityComparer.Instance);

        /// <summary>The kinds of place a rule is checked at (<see cref="Where"/>).</summary>
        private enum Place { BaseType, Interface, Field, Declaration, Method, Return, Parameter, Parent, Instance, Local, CatchClause, Attribute, Instruction, ImportAlias }

        /// <summary>Where a rule is checked, as a message names it. It is spelled only when a rule is broken: the walk visits every operand of
        /// every body, and spelling each place before its check cost more than the checks.</summary>
        private readonly struct Where(Place kind, object subject, int index = 0)
        {
            public override string ToString() => kind switch
            {
                Place.BaseType => $"the base type of {subject}",
                Place.Interface => $"an interface of {subject}",
                Place.Field => $"the field {subject}",
                Place.Declaration => $"the declaration {subject} implements",
                Place.Method => $"the method {subject}",
                Place.Return => $"the return of the method {subject}",
                Place.Parameter => $"parameter {index} of the method {subject}",
                Place.Parent => $"the parent of {subject}",
                Place.Instance => $"the instance {subject}",
                Place.Local => $"local {index} of {subject}",
                Place.CatchClause => $"a catch clause of {subject}",
                Place.Attribute => $"the attribute {subject}",
                Place.Instruction => $"{subject}: instruction {index} ({((IlMethodDef)subject).Body!.Instructions[index].Op})",
                Place.ImportAlias => $"the type the import alias {subject} names",
                _ => throw new InvalidOperationException($"no spelling for the place {kind}"),
            };
        }

        public void Run()
        {
            foreach (IlTypeDef type in module.Types) Collect(type);

            if (module.CoreLibrary is { } core && !_assemblies.Contains(core))
                throw new IlModelException($"the core library {core.Name} is not a reference of this module");
            if ((module.Kind == IlModuleKind.ConsoleApplication) != (module.EntryPoint is not null))
                throw new IlModelException(module.Kind == IlModuleKind.ConsoleApplication
                    ? $"the console application {module.AssemblyName} has no entry point"
                    : $"the library {module.AssemblyName} has an entry point");
            if (module.EntryPoint is { } entry && !_methods.Contains(entry))
                throw new IlModelException($"the entry point {entry} is not a method of this module");

            foreach (IlTypeDef type in module.Types) TypeDefinition(type);
            foreach (IlAttribute attribute in module.AssemblyAttributes) Attribute(attribute);
            if (module.ImportScope is { } importScope)
                foreach (IlImportScope scope in importScope.FromRoot())
                    foreach (IlImport import in scope.Imports)
                        ImportOf(import);

            // last, over definitions and references the walk has checked: whether the runtime would load each type
            IlTypeLoadRules.Check(module);
        }

        /// <summary>The documents the checked points name, in the module's order.</summary>
        public IReadOnlyList<IlDocument> Pointed => [.. module.Documents.Where(_pointed.Contains)];

        /// <summary>An import of an import scope: a namespace by a name, an alias by a name and a type the PE names by a token
        /// (Portable PDB v1.0, Imports blob: <c>AliasType</c> names a TypeDefOrRefOrSpec).</summary>
        private void ImportOf(IlImport import)
        {
            switch (import)
            {
                case IlNamespaceImport { Namespace.Length: 0 }:
                    throw new IlModelException("an import scope imports the namespace with no name");
                case IlNamespaceImport:
                    return;
                case IlTypeAliasImport { Alias.Length: 0 } alias:
                    throw new IlModelException($"an import scope names {alias.Type} by an empty alias");
                case IlTypeAliasImport alias:
                    Token(alias.Type, new Where(Place.ImportAlias, alias.Alias));
                    return;
                default:
                    throw new IlModelException($"an import of no known kind: {import}");
            }
        }

        private void Collect(IlTypeDef type)
        {
            _types.Add(type);
            foreach (IlFieldDef field in type.Fields) _fields.Add(field);
            foreach (IlMethodDef method in type.Methods) _methods.Add(method);
            foreach (IlTypeDef nested in type.NestedTypes) Collect(nested);
        }

        // ---- definitions ------------------------------------------------------------------------------------------

        private void TypeDefinition(IlTypeDef type)
        {
            bool isInterface = type.Flags.HasFlag(TypeAttributes.Interface);
            if ((type.BaseType is null) != isInterface)
                throw new IlModelException(isInterface
                    ? $"the interface {type} has the base type {type.BaseType}; an interface has none (ECMA-335 II.22.37)"
                    : $"{type} has no base type, and only an interface has none (ECMA-335 II.22.37)");
            if (type.BaseType is { } baseType) Token(baseType, new Where(Place.BaseType, type));
            // A value type's base is the core library's System.ValueType or System.Enum (ECMA-335 II.13): the base is
            // compared by reference against the core library, never by its spelling, and a base spelled so in another
            // assembly is refused (Mono.Cecil would take it for a value type by the spelling).
            bool coreValueBase = type.BaseType is IlTypeRef { Enclosing: null, Namespace: "System", Name: "ValueType" or "Enum" } core
                && module.CoreLibrary is { } coreLibrary && ReferenceEquals(core.Assembly, coreLibrary);
            if (!coreValueBase && type.BaseType is IlNamedType { FullName: "System.ValueType" or "System.Enum" } spelled)
                throw new IlModelException($"the base type of {type} is {spelled}, spelled as the core library's and not the core library's own");
            if (type.IsValueType != coreValueBase)
                throw new IlModelException($"{type} is stated {(type.IsValueType ? "a value type" : "a reference type")} and its base type {type.BaseType?.ToString() ?? "(none)"} says otherwise");
            for (int i = 0; i < type.Interfaces.Count; i++)
            {
                Token(type.Interfaces[i], new Where(Place.Interface, type));
                foreach (IlAttribute attribute in type.InterfaceAttributes(i)) Attribute(attribute);
            }
            foreach (IlAttribute attribute in type.Attributes) Attribute(attribute);
            foreach (IlFieldDef field in type.Fields)
            {
                Slot(field.FieldType, new Where(Place.Field, field));
                foreach (IlAttribute attribute in field.Attributes) Attribute(attribute);
            }
            foreach (IlMethodDef method in type.Methods) MethodDefinition(method);
            var propertyNames = new HashSet<string>(StringComparer.Ordinal);
            foreach (IlPropertyDef property in type.Properties)
            {
                if (!propertyNames.Add(property.Name)) throw new IlModelException($"{type} defines the property {property.Name} twice");
                foreach (IlAttribute attribute in property.Attributes) Attribute(attribute);
            }
            foreach (IlMethodOverride over in type.Overrides)
            {
                if (over.Declaration is IlMethodInstance)
                    throw new IlModelException($"{over.Declaration} is a generic method instance, which a MethodImpl cannot name as its declaration (ECMA-335 II.22.27)");
                Method(over.Declaration, new Where(Place.Declaration, over.Body));
            }
            foreach (IlTypeDef nested in type.NestedTypes) TypeDefinition(nested);
        }

        private void MethodDefinition(IlMethodDef method)
        {
            if (method.Signature.GenericArity != 0)
                throw new IlModelException($"{method} is a generic method definition, and the seam names no generic parameter to define");
            Signature(method.Signature, method);
            foreach (IlAttribute attribute in method.Attributes) Attribute(attribute);
            foreach (IlAttribute attribute in method.ReturnAttributes) Attribute(attribute);
            for (int p = 0; p < method.ParameterNames.Length; p++)
                foreach (IlAttribute attribute in method.ParameterAttributes(p)) Attribute(attribute);
            // ECMA-335 II.22.26: a method has a body unless it is abstract, a P/Invoke, an internal call, unmanaged, or
            // native or runtime code.
            MethodImplAttributes codeType = method.ImplFlags & MethodImplAttributes.CodeTypeMask;
            bool needsBody = !method.Flags.HasFlag(MethodAttributes.Abstract) && !method.Flags.HasFlag(MethodAttributes.PinvokeImpl)
                && !method.ImplFlags.HasFlag(MethodImplAttributes.InternalCall) && !method.ImplFlags.HasFlag(MethodImplAttributes.Unmanaged)
                && codeType is not (MethodImplAttributes.Native or MethodImplAttributes.Runtime);
            if (needsBody != method.Body is not null)
                throw new IlModelException(method.Body is null
                    ? $"{method} has no body, and its flags state an IL body"
                    : $"{method} has a body, and its flags state it has none");
            if (method.Body is { } body) Body(method, body);
        }

        // ---- references and signatures ----------------------------------------------------------------------------

        /// <summary>A type a token names (an instruction's operand, a clause's catch type, an <c>extends</c>, an interface,
        /// a member's parent; ECMA-335 II.23.2.14).</summary>
        private void Token(IlType type, Where where)
        {
            switch (type)
            {
                case IlPrimitiveType primitive:
                    if (module.CoreLibrary is null)
                        throw new IlModelException($"the built-in type {primitive} is named as a token in {where}, and the module states no core library");
                    break;
                case IlByRefType or IlModifiedType:
                    throw new IlModelException($"{type} is named as a token in {where}; a token names no managed pointer or modified type (ECMA-335 II.23.2.14)");
                default:
                    Inner(type, where);
                    break;
            }
        }

        /// <summary>A parameter, local or field type: custom modifiers, then at most one managed pointer, then a type.</summary>
        private void Slot(IlType type, Where where)
        {
            while (type is IlModifiedType modified)
            {
                Modifier(modified, where);
                type = modified.Element;
            }
            if (type is IlByRefType byRef) type = byRef.Element;
            if (type is IlPrimitiveType { Kind: IlPrimitive.Void })
                throw new IlModelException($"void is the type of {where}; only a return type may be void");
            Inner(type, where);
        }

        /// <summary>The signature of <paramref name="method"/> (a definition or a reference), named in a message as the method.</summary>
        private void Signature(IlMethodSignature signature, IlMethod method)
        {
            var where = new Where(Place.Method, method);
            if (signature.Parameters.IsDefault)
                throw new IlModelException($"{where} has a signature with a default parameter list");
            IlType returnType = signature.ReturnType;
            while (returnType is IlModifiedType modified)
            {
                Modifier(modified, where);
                returnType = modified.Element;
            }
            if (returnType is not IlPrimitiveType { Kind: IlPrimitive.Void }) Slot(returnType, new Where(Place.Return, method));
            for (int i = 0; i < signature.Parameters.Length; i++) Slot(signature.Parameters[i], new Where(Place.Parameter, method, i));
        }

        private void Modifier(IlModifiedType modified, Where where)
        {
            if (modified.Modifier is IlTypeDef def) Definition(def, where);
            else Inner(modified.Modifier, where);
        }

        /// <summary>A type inside a signature, below any top-level modifier or managed pointer (ECMA-335 II.23.2.12).</summary>
        private void Inner(IlType type, Where where)
        {
            switch (type)
            {
                case IlPrimitiveType { Kind: IlPrimitive.Void }:
                    throw new IlModelException($"void stands inside a type in {where}; only a return type may be void");
                case IlPrimitiveType:
                    break;
                case IlGenericParameterType parameter:
                    int bound = parameter.OfMethodDefinition ? _bound.Method : _bound.Type;
                    if (parameter.Index >= bound)
                        throw new IlModelException($"{where} names the generic parameter {parameter}, which {(bound == 0 ? "nothing binds there: the module defines no generic" : $"is beyond the {bound} bound there")}");
                    break;
                case IlTypeDef def:
                    Definition(def, where);
                    break;
                case IlTypeRef reference:
                    IlTypeRef top = reference;
                    while (top.Enclosing is { } enclosing) top = enclosing;
                    if (!_assemblies.Contains(top.Assembly))
                        throw new IlModelException($"{reference} in {where} names the assembly {top.Assembly.Name}, which is not a reference of this module");
                    if (reference is { Enclosing: null, Namespace: IlPrimitiveType.ClrNamespace } && IlPrimitiveType.IsClrName(reference.Name)
                        && module.CoreLibrary is { } coreLibrary && ReferenceEquals(reference.Assembly, coreLibrary))
                        throw new IlModelException($"{reference} in {where} spells a built-in type as a TypeRef into the core library; a signature states it by its element type and a token by IlPrimitiveType");
                    break;
                case IlArrayType array:
                    Inner(array.Element, where);
                    break;
                case IlGenericInstanceType instance:
                    Inner(instance.Definition, where);
                    foreach (IlType argument in instance.Arguments) Inner(argument, where);
                    break;
                case IlModifiedType modified:
                    Modifier(modified, where);
                    Inner(modified.Element, where);
                    break;
                case IlByRefType:
                    throw new IlModelException($"{type} stands inside a type in {where}; a managed pointer stands only at the top of a parameter, return, local or field (ECMA-335 II.23.2.12)");
                default:
                    throw new IlModelException($"{where} names {type} ({type.GetType().Name}), a type the IL model does not define");
            }
        }

        private void Definition(IlTypeDef type, Where where)
        {
            if (!_types.Contains(type)) throw new IlModelException($"{type} in {where} is not a type of this module");
        }

        private void Method(IlMethod method, Where where)
        {
            switch (method)
            {
                case IlMethodDef def:
                    if (!_methods.Contains(def)) throw new IlModelException($"{def} in {where} is not a method of this module");
                    break;
                case IlMethodRef reference:
                    Token(reference.DeclaringType, new Where(Place.Parent, reference));
                    (int, int) outside = Bind(ArityOf(reference.DeclaringType), reference.Signature.GenericArity);
                    try { Signature(reference.Signature, reference); }
                    finally { _bound = outside; }
                    break;
                case IlMethodInstance instance:
                    Method(instance.Definition, where);
                    foreach (IlType argument in instance.Arguments) Inner(argument, new Where(Place.Instance, instance));
                    break;
                default:
                    throw new IlModelException($"{where} names {method} ({method.GetType().Name}), a method the IL model does not define");
            }
        }

        /// <summary>Enter the generic parameters a reference binds; the caller restores the returned bound (the definition's none) when its check ends.</summary>
        private (int, int) Bind(int typeArity, int methodArity)
        {
            (int, int) outside = _bound;
            _bound = (typeArity, methodArity);
            return outside;
        }

        /// <summary>The generic parameters a member's parent binds: its type arguments when it is an instance.</summary>
        private static int ArityOf(IlType parent) => parent is IlGenericInstanceType instance ? instance.Arguments.Length : 0;

        /// <summary>A method an instruction or an attribute calls: a generic one only as an instance (ECMA-335 II.22.29).</summary>
        private void Callable(IlMethod method, Where where)
        {
            if (method is IlMethodRef { Signature.GenericArity: > 0 })
                throw new IlModelException($"{where} names the generic method {method} without its type arguments; it calls an instance (IlModule.MethodInstance)");
            Method(method, where);
        }

        private void Field(IlField field, Where where)
        {
            switch (field)
            {
                case IlFieldDef def:
                    if (!_fields.Contains(def)) throw new IlModelException($"{def} in {where} is not a field of this module");
                    break;
                case IlFieldRef reference:
                    Token(reference.DeclaringType, new Where(Place.Parent, reference));
                    (int, int) outside = Bind(ArityOf(reference.DeclaringType), 0);
                    try { Slot(reference.FieldType, new Where(Place.Field, reference)); }
                    finally { _bound = outside; }
                    break;
                default:
                    throw new IlModelException($"{where} names {field} ({field.GetType().Name}), a field the IL model does not define");
            }
        }

        // ---- bodies -----------------------------------------------------------------------------------------------

        private void Body(IlMethodDef method, IlBody body)
        {
            ImmutableArray<IlInstruction> code = body.Instructions;
            int n = code.Length;
            if (n == 0) throw new IlModelException($"{method}: a method body with no instruction");
            if (body.MaxStack is < 0 or > ushort.MaxValue) throw new IlModelException($"{method}: a max stack of {body.MaxStack}");

            for (int slot = 0; slot < body.Locals.Length; slot++)
            {
                IlLocal local = body.Locals[slot];
                if (local.Index != slot) throw new IlModelException($"{method}: the local at slot {slot} is listed as local {local.Index}");
                Slot(local.Type, new Where(Place.Local, method, slot));
            }

            if (body.OffsetOf(0) != 0) throw new IlModelException($"{method}: the first instruction is at offset {body.OffsetOf(0)}");
            for (int i = 0; i < n; i++)
            {
                IlInstruction ins = code[i];
                IlOpInfo info = IlOpInfo.Of(ins.Op);
                int switchTargets = info.Operand == IlOperandKind.Switch && ins.Reference is ImmutableArray<int> table ? table.Length : 0;
                int size = IlOpInfo.OpcodeSize(ins.Op) + IlOpInfo.OperandSize(ins.Op, switchTargets);
                if (body.EndOffsetOf(i) - body.OffsetOf(i) != size)
                    throw new IlModelException($"{method}: instruction {i} ({ins.Op}) spans offsets {body.OffsetOf(i)} to {body.EndOffsetOf(i)}, and its form takes {size} bytes");
                Operand(method, body, i, ins, info);
            }
            if (body.CodeSize != body.OffsetOf(n)) throw new IlModelException($"{method}: a code size of {body.CodeSize} for instructions ending at {body.OffsetOf(n)}");

            Regions(method, body);
            SequencePoints(method, body);
            Scopes(method, body);
        }

        private void Operand(IlMethodDef method, IlBody body, int index, IlInstruction ins, IlOpInfo info)
        {
            var at = new Where(Place.Instruction, method, index);
            int width = IlOpInfo.OperandSize(ins.Op);
            switch (info.Operand)
            {
                case IlOperandKind.None:
                    if (Implied(ins.Op) is { } implied ? implied != ins.Value : ins.Value != 0 || ins.Reference is not null)
                        throw new IlModelException($"{at} carries the operand {ins.Value}, which its form does not state");
                    break;
                case IlOperandKind.Local:
                    Fit(at, ins.Value, 0, width == 1 ? byte.MaxValue : ushort.MaxValue - 1);
                    if (ins.Value >= body.Locals.Length) throw new IlModelException($"{at} names local {ins.Value} of {body.Locals.Length}");
                    break;
                case IlOperandKind.Argument:
                    Fit(at, ins.Value, 0, width == 1 ? byte.MaxValue : ushort.MaxValue - 1);
                    int arguments = method.Signature.Parameters.Length + (method.Signature.HasThis ? 1 : 0);
                    if (ins.Value >= arguments) throw new IlModelException($"{at} names argument {ins.Value} of {arguments}");
                    break;
                case IlOperandKind.Int32:
                    Fit(at, ins.Value, width == 1 ? sbyte.MinValue : int.MinValue, width == 1 ? sbyte.MaxValue : int.MaxValue);
                    break;
                case IlOperandKind.Float32:
                    Fit(at, ins.Value, int.MinValue, int.MaxValue);
                    break;
                case IlOperandKind.Int64 or IlOperandKind.Float64:
                    break;
                case IlOperandKind.String:
                    if (ins.Reference is not string) throw new IlModelException($"{at} names no string");
                    break;
                case IlOperandKind.Type:
                    IlType type = ins.Reference as IlType ?? throw new IlModelException($"{at} names no type");
                    if (_operands.Add(type)) Token(type, at);
                    break;
                case IlOperandKind.Method:
                    IlMethod called = ins.Reference as IlMethod ?? throw new IlModelException($"{at} names no method");
                    if (_operands.Add(called)) Callable(called, at);
                    break;
                case IlOperandKind.Field:
                    IlField field = ins.Reference as IlField ?? throw new IlModelException($"{at} names no field");
                    if (_operands.Add(field)) Field(field, at);
                    break;
                case IlOperandKind.Token:
                    if (ins.Reference is not (IlType or IlMethod or IlField)) throw new IlModelException($"{at} names no type, method or field");
                    if (_operands.Add(ins.Reference))
                        switch (ins.Reference)
                        {
                            case IlType t: Token(t, at); break;
                            case IlMethod m: Callable(m, at); break;
                            case IlField f: Field(f, at); break;
                        }
                    break;
                case IlOperandKind.Branch:
                    {
                        int displacement = Target(at, body, ins.Value) - body.EndOffsetOf(index);
                        if (width == 1 && displacement is < sbyte.MinValue or > sbyte.MaxValue)
                            throw new IlModelException($"{at} is a short branch over {displacement} bytes");
                        break;
                    }
                case IlOperandKind.Switch:
                    if (ins.Reference is not ImmutableArray<int> { IsDefault: false } targets)
                        throw new IlModelException($"{at} carries no jump table");
                    foreach (int target in targets) Target(at, body, target);
                    break;
                default:
                    throw new IlModelException($"{at} has a {info.Operand} operand, which the IL model does not define");
            }
        }

        private static int Target(Where at, IlBody body, long target) =>
            target >= 0 && target < body.Instructions.Length
                ? body.OffsetOf((int)target)
                : throw new IlModelException($"{at} branches to instruction {target} of {body.Instructions.Length}");

        private static void Fit(Where at, long value, long min, long max)
        {
            if (value < min || value > max) throw new IlModelException($"{at} cannot hold the operand {value} ({min} to {max})");
        }

        /// <summary>The operand a macro form states by its opcode (<c>ldloc.2</c> states 2, <c>ldc.i4.m1</c> states -1);
        /// null for a form that states none. The difference is taken over int: an <see cref="IlOp"/> difference is the
        /// enum's unsigned underlying type.</summary>
        private static long? Implied(IlOp op) => op switch
        {
            >= IlOp.Ldarg_0 and <= IlOp.Ldarg_3 => (int)op - (int)IlOp.Ldarg_0,
            >= IlOp.Ldloc_0 and <= IlOp.Ldloc_3 => (int)op - (int)IlOp.Ldloc_0,
            >= IlOp.Stloc_0 and <= IlOp.Stloc_3 => (int)op - (int)IlOp.Stloc_0,
            >= IlOp.Ldc_I4_M1 and <= IlOp.Ldc_I4_8 => (int)op - (int)IlOp.Ldc_I4_0,
            _ => null,
        };

        /// <summary>The clauses: in bounds, a catch exactly when it names a type, and inner before outer (ECMA-335 I.12.4.2.5).</summary>
        private void Regions(IlMethodDef method, IlBody body)
        {
            int n = body.Instructions.Length;
            ImmutableArray<IlExceptionRegion> regions = body.Regions;
            for (int i = 0; i < regions.Length; i++)
            {
                IlExceptionRegion r = regions[i];
                if (r.Kind is not (IlRegionKind.Catch or IlRegionKind.Filter or IlRegionKind.Finally))
                    throw new IlModelException($"{method}: a {r.Kind} clause, a kind the IL model does not define");
                if (!(0 <= r.TryStart && r.TryStart < r.TryEnd && r.TryEnd <= r.HandlerStart && r.HandlerStart < r.HandlerEnd && r.HandlerEnd <= n)
                    || (r.Kind == IlRegionKind.Filter && !(r.TryEnd <= r.FilterStart && r.FilterStart < r.HandlerStart)))
                    throw new IlModelException($"{method}: a {r.Kind} clause's bounds are out of order: try [{r.TryStart},{r.TryEnd}) filter {r.FilterStart} handler [{r.HandlerStart},{r.HandlerEnd}) in {n} instructions");
                if (r.Kind == IlRegionKind.Catch)
                    Token(r.CatchType ?? throw new IlModelException($"{method}: a catch clause with no catch type"), new Where(Place.CatchClause, method));
                else if (r.CatchType is not null)
                    throw new IlModelException($"{method}: a {r.Kind} clause with a catch type");
                for (int j = 0; j < i; j++)
                    if (Encloses(regions[j], r) && !Same(r, regions[j]))
                        throw new IlModelException($"{method}: clause {j} encloses clause {i} and precedes it; an inner clause comes first");
            }

            static bool Encloses(IlExceptionRegion outer, IlExceptionRegion inner) =>
                (outer.TryStart <= inner.TryStart && inner.HandlerEnd <= outer.TryEnd)
                || (outer.HandlerStart <= inner.TryStart && inner.HandlerEnd <= outer.HandlerEnd);

            static bool Same(IlExceptionRegion a, IlExceptionRegion b) => a.TryStart == b.TryStart && a.TryEnd == b.TryEnd;
        }

        /// <summary>The sequence points, as the portable PDB can hold them: ascending, in the body, in a document of this
        /// module; a hidden point at the hidden line with columns 0; a visible one at lines 1 to 0x1FFFFFFF, columns
        /// below 0x10000, ending after it starts.</summary>
        private void SequencePoints(IlMethodDef method, IlBody body)
        {
            int previous = -1;
            foreach (IlSequencePoint point in body.SequencePoints)
            {
                if (point.Instruction < 0 || point.Instruction >= body.Instructions.Length)
                    throw new IlModelException($"{method}: a sequence point at instruction {point.Instruction} of {body.Instructions.Length}");
                if (point.Instruction <= previous)
                    throw new IlModelException($"{method}: sequence points at instructions {previous} and {point.Instruction} are not ascending");
                previous = point.Instruction;
                if (point.Document is null || !_documents.Contains(point.Document))
                    throw new IlModelException($"{method}: a sequence point names the document {point.Document?.Name ?? "(none)"}, which is not a document of this module");
                _pointed.Add(point.Document);
                bool valid = point.IsHidden
                    ? point.EndLine == IlSequencePoint.HiddenLine && point.StartColumn == 0 && point.EndColumn == 0
                    : point.StartLine is >= 1 and < 0x20000000 && point.EndLine is >= 1 and < 0x20000000
                        && point.EndLine != IlSequencePoint.HiddenLine && point.EndLine >= point.StartLine
                        && point.StartColumn is >= 0 and < 0x10000 && point.EndColumn is >= 0 and < 0x10000
                        && (point.EndLine != point.StartLine || point.EndColumn > point.StartColumn);
                if (!valid)
                    throw new IlModelException($"{method}: the sequence point ({point.StartLine},{point.StartColumn})-({point.EndLine},{point.EndColumn}) is not one a portable PDB can hold");
            }
        }

        /// <summary>The local scopes in portable PDB order (start ascending, then length descending), the root first and
        /// alone without a parent, each inside its parent, each listing named locals of the body.</summary>
        private static void Scopes(IlMethodDef method, IlBody body)
        {
            ImmutableArray<IlLocalScope> scopes = body.Scopes;
            int n = body.Instructions.Length;
            for (int i = 0; i < scopes.Length; i++)
            {
                IlLocalScope scope = scopes[i];
                if (scope.Start < 0 || scope.End > n || scope.Start >= scope.End)
                    throw new IlModelException($"{method}: the local scope [{scope.Start},{scope.End}) is not a range of its {n} instructions");
                if (i > 0)
                {
                    IlLocalScope previous = scopes[i - 1];
                    if (scope.Start < previous.Start || (scope.Start == previous.Start && scope.End > previous.End))
                        throw new IlModelException($"{method}: the local scope [{scope.Start},{scope.End}) follows [{previous.Start},{previous.End}); the portable PDB holds scopes by start ascending, then length descending");
                }
                if ((i == 0) != (scope.Parent < 0) || scope.Parent >= i)
                    throw new IlModelException($"{method}: local scope {i} names the parent {scope.Parent}; the root is first and every parent precedes its child");
                if (i > 0 && (scope.Start < scopes[scope.Parent].Start || scope.End > scopes[scope.Parent].End))
                    throw new IlModelException($"{method}: the local scope [{scope.Start},{scope.End}) lies outside its parent");
                foreach (IlLocal local in scope.Locals)
                {
                    if (local.Index < 0 || local.Index >= body.Locals.Length || !ReferenceEquals(body.Locals[local.Index], local))
                        throw new IlModelException($"{method}: a local scope names local {local.Index}, which is not a local of the body");
                    if (local.Name is null)
                        throw new IlModelException($"{method}: a local scope lists the unnamed local {local.Index}");
                }
            }
        }

        // ---- custom attributes (ECMA-335 II.23.3) -----------------------------------------------------------------

        private void Attribute(IlAttribute attribute)
        {
            IlMethod constructor = attribute.Constructor;
            if (constructor is IlMethodInstance)
                throw new IlModelException($"the attribute constructor {constructor} is a generic method instance (ECMA-335 II.22.10)");
            Callable(constructor, new Where(Place.Attribute, constructor));
            ImmutableArray<IlType> parameters = constructor.Signature.Parameters;
            int given = attribute.FixedArguments.IsDefault ? 0 : attribute.FixedArguments.Length;
            if (given != parameters.Length)
                throw new IlModelException($"the attribute {constructor} takes {parameters.Length} arguments and is given {given}");
            for (int i = 0; i < parameters.Length; i++)
            {
                IlAttributeValue value = attribute.FixedArguments[i];
                Value(value, constructor);
                bool agrees = (parameters[i], value) switch
                {
                    (IlPrimitiveType { Kind: IlPrimitive.Object }, _) or (IlArrayType { Element: IlPrimitiveType { Kind: IlPrimitive.Object } }, _) =>
                        throw new IlModelException($"argument {i} of the attribute {constructor} is an object parameter; the seam states no boxed value"),
                    (IlPrimitiveType p, IlAttributePrimitive v) => p.Kind == v.Kind,
                    (IlNamedType p, IlAttributeEnum v) => ReferenceEquals(p, v.EnumType),
                    (IlArrayType p, IlAttributeArray v) => (p.Element, v.Element) switch
                    {
                        (IlPrimitiveType e, IlAttributePrimitive pv) => e.Kind == pv.Kind,
                        (IlNamedType e, IlAttributeEnum ev) => ReferenceEquals(e, ev.EnumType),
                        _ => false,
                    },
                    _ => false,
                };
                if (!agrees)
                    throw new IlModelException($"argument {i} of the attribute {constructor} is a {value} for a parameter of type {parameters[i]}");
            }
            int namedCount = attribute.NamedArguments.IsDefault ? 0 : attribute.NamedArguments.Length;
            if (namedCount > ushort.MaxValue)
                throw new IlModelException($"the attribute {constructor} has {namedCount} named arguments; a blob holds at most 65,535");
            for (int i = 0; i < namedCount; i++)
            {
                IlAttributeNamedArgument argument = attribute.NamedArguments[i];
                if (string.IsNullOrEmpty(argument.Name)) throw new IlModelException($"named argument {i} of the attribute {constructor} has no name");
                SerString(argument.Name, constructor);
                Value(argument.Value, constructor);
            }
        }

        /// <summary>A SerString's UTF-8 length is a compressed integer (ECMA-335 II.23.2, II.23.3): at most 0x1FFFFFFF.</summary>
        private static void SerString(string text, IlMethod constructor)
        {
            if (System.Text.Encoding.UTF8.GetByteCount(text) > 0x1FFFFFFF)
                throw new IlModelException($"the attribute {constructor} has a string longer than a blob's compressed length can state");
        }

        private void Value(IlAttributeValue value, IlMethod constructor)
        {
            switch (value)
            {
                case IlAttributePrimitive primitive:
                    Type? expected = primitive.Kind switch
                    {
                        IlPrimitive.Boolean => typeof(bool),
                        IlPrimitive.Char => typeof(char),
                        IlPrimitive.SByte => typeof(sbyte),
                        IlPrimitive.Byte => typeof(byte),
                        IlPrimitive.Int16 => typeof(short),
                        IlPrimitive.UInt16 => typeof(ushort),
                        IlPrimitive.Int32 => typeof(int),
                        IlPrimitive.UInt32 => typeof(uint),
                        IlPrimitive.Int64 => typeof(long),
                        IlPrimitive.UInt64 => typeof(ulong),
                        IlPrimitive.Single => typeof(float),
                        IlPrimitive.Double => typeof(double),
                        IlPrimitive.String => typeof(string),
                        _ => null,
                    };
                    if (expected is null)
                        throw new IlModelException($"the attribute {constructor} has a {primitive.Kind} value, a type no attribute blob states");
                    if (primitive.Value is null ? expected != typeof(string) : primitive.Value.GetType() != expected)
                        throw new IlModelException($"the attribute {constructor} has a {primitive.Kind} value boxed as {primitive.Value?.GetType().Name ?? "null"}");
                    if (primitive.Value is string text) SerString(text, constructor);
                    break;
                case IlAttributeEnum e:
                    Inner(e.EnumType, new Where(Place.Attribute, constructor));
                    SerString(e.SerializedTypeName, constructor);
                    bool fits = e.Underlying switch
                    {
                        IlPrimitive.SByte => e.Value is >= sbyte.MinValue and <= sbyte.MaxValue,
                        IlPrimitive.Byte => e.Value is >= byte.MinValue and <= byte.MaxValue,
                        IlPrimitive.Int16 => e.Value is >= short.MinValue and <= short.MaxValue,
                        IlPrimitive.UInt16 => e.Value is >= ushort.MinValue and <= ushort.MaxValue,
                        IlPrimitive.Int32 => e.Value is >= int.MinValue and <= int.MaxValue,
                        IlPrimitive.UInt32 => e.Value is >= uint.MinValue and <= uint.MaxValue,
                        IlPrimitive.Int64 or IlPrimitive.UInt64 => true,
                        _ => throw new IlModelException($"the attribute {constructor} has an enumeration {e.EnumType} over {e.Underlying}, which is not an integer type"),
                    };
                    if (!fits) throw new IlModelException($"the attribute {constructor} has the {e.EnumType} value {e.Value}, which its underlying type {e.Underlying} cannot hold");
                    break;
                case IlAttributeArray array:
                    if (array.Element is IlAttributeArray)
                        throw new IlModelException($"the attribute {constructor} has an array of arrays, which ECMA-335 II.23.3 cannot state");
                    Value(array.Element, constructor);
                    if (!array.Elements.IsDefault)
                        foreach (IlAttributeValue element in array.Elements)
                        {
                            bool same = (array.Element, element) switch
                            {
                                (IlAttributePrimitive p, IlAttributePrimitive v) => p.Kind == v.Kind,
                                (IlAttributeEnum p, IlAttributeEnum v) => ReferenceEquals(p.EnumType, v.EnumType) && p.Underlying == v.Underlying,
                                _ => false,
                            };
                            if (!same) throw new IlModelException($"the attribute {constructor} has an array of {array.Element} holding the element {element}");
                            Value(element, constructor);
                        }
                    break;
                default:
                    throw new IlModelException($"the attribute {constructor} has the value {value}, a kind the IL model does not define");
            }
        }
    }
}
