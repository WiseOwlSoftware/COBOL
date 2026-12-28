// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>The expressions of one body, printed as IL: an arm per expression node of the tree, each leaving its value on the stack. An expression holds no statement (a lambda's body
/// is a method of its own, <see cref="IlLambdaHost"/>), so the statements' emitter (<see cref="IlBodyEmitter"/>) calls this one and never the reverse; what an expression reads
/// or writes is a place's (<see cref="IlPlaceEmitter"/>, which this class owns). The rule it carries beside the arms' own:
/// <list type="bullet">
/// <item><b>An identity conversion of a float or a double narrows</b>: C# compiles <c>(double)x</c> of a <c>double</c> to <c>conv.r8</c> (and <c>(float)</c> to
/// <c>conv.r4</c>), which drops the extra precision the CLI lets an intermediate hold (ECMA-335 I.12.1.3); every other identity is no instruction.</item>
/// </list>
/// </summary>
internal sealed class IlExprEmitter : IEmitExprVisitor<Unit>
{
    private readonly IlBodyFrame _frame;
    private readonly IlReferences _refs;
    private readonly IlBodyBuilder _il;
    private readonly IlClosureScope _closures;
    private readonly IlLambdaHost _lambdas;

    /// <summary>The expressions of the body <paramref name="frame"/> is of, whose lambdas' methods <paramref name="lambdas"/> defines.</summary>
    public IlExprEmitter(IlBodyFrame frame, IlClosureScope closures, IlLambdaHost lambdas)
    {
        (_frame, _refs, _il, _closures, _lambdas) = (frame, frame.Refs, frame.Il, closures, lambdas);
        Places = new IlPlaceEmitter(frame, closures, this);
    }

    /// <summary>The operations on the body's places.</summary>
    public IlPlaceEmitter Places { get; }

    /// <summary>Push the value of <paramref name="expression"/> (nothing for a void call).</summary>
    public void Push(EmitExpr expression) => expression.Accept(this);

    /// <summary>Evaluate <paramref name="expression"/> for its effect: a store stores without keeping its value, and any other value is popped.</summary>
    public void PushDiscarded(EmitExpr expression)
    {
        if (expression is Store store)
        {
            Places.Store(store.Place, store.Value, keep: false);
            return;
        }
        if (expression is PostIncrement increment)
        {
            Places.Increment(increment, keep: false);
            return;
        }
        Push(expression);
        if (!EmitTypeText.Is(expression.Type, Primitive.Void)) _il.Emit(IlOp.Pop);
    }

    public Unit Visit(Constant n)
    {
        PushConstant(n.ConstantType, n.Value);
        return default;
    }

    private void PushConstant(EmitType type, object? value)
    {
        switch (value)
        {
            case null when !_refs.Type(type).IsValueType:
                _il.Emit(IlOp.Ldnull);
                return;
            // null of a nullable value type is its default (C#: the HasValue-false Nullable<T>, which Roslyn builds in a temporary: ldloca, initobj, ldloc)
            case null when type is GenericInstance { Definition: RuntimeType { Type: { Namespace: "System", Name: "Nullable`1" } } }:
                Visit(new DefaultValue(type));
                return;
            case null:
                throw new IlModelException($"a null constant of the value type {EmitTypeText.Format(type)}");
            case string s:
                _il.Emit(IlOp.Ldstr, s);
                return;
            case bool b:
                _il.Emit(IlOp.Ldc_I4, b ? 1 : 0);
                return;
            case char c:
                _il.Emit(IlOp.Ldc_I4, c);
                return;
            case sbyte or byte or short or ushort or int:
                _il.Emit(IlOp.Ldc_I4, Convert.ToInt32(value, System.Globalization.CultureInfo.InvariantCulture));
                return;
            case uint u:
                _il.Emit(IlOp.Ldc_I4, unchecked((int)u));
                return;
            case long l:
                _il.Emit(IlOp.Ldc_I8, l);
                return;
            case ulong ul:
                _il.Emit(IlOp.Ldc_I8, unchecked((long)ul));
                return;
            case float f:
                _il.Emit(IlOp.Ldc_R4, f);
                return;
            case double d:
                _il.Emit(IlOp.Ldc_R8, d);
                return;
            default:
                throw new IlModelException($"the IL emitter pushes no constant of {value.GetType().Name} ({EmitTypeText.Format(type)})");
        }
    }

    public Unit Visit(DefaultValue n)
    {
        IlType type = _refs.Type(n.ValueType);
        if (!type.IsValueType) _il.Emit(IlOp.Ldnull);
        else if (n.ValueType is PrimitiveType { Kind: var kind } && Zero(kind)) { }
        else PushZeroed(type);
        return default;

        bool Zero(Primitive p)
        {
            switch (p)
            {
                case Primitive.Boolean or Primitive.Char or Primitive.SByte or Primitive.Byte or Primitive.Int16 or Primitive.UInt16 or Primitive.Int32 or Primitive.UInt32:
                    _il.Emit(IlOp.Ldc_I4, 0);
                    return true;
                case Primitive.Int64 or Primitive.UInt64:
                    _il.Emit(IlOp.Ldc_I8, 0L);
                    return true;
                case Primitive.Single:
                    _il.Emit(IlOp.Ldc_R4, 0f);
                    return true;
                case Primitive.Double:
                    _il.Emit(IlOp.Ldc_R8, 0d);
                    return true;
                default:
                    return false;
            }
        }
    }

    /// <summary>Push a struct of <paramref name="type"/> whose every field is its default, through a temporary (ECMA-335 III.4.5).</summary>
    private void PushZeroed(IlType type)
    {
        IlLocal temporary = _il.DeclareLocal(type);
        _il.Emit(IlOp.Ldloca, temporary);
        _il.Emit(IlOp.Initobj, type);
        _il.Emit(IlOp.Ldloc, temporary);
    }

    public Unit Visit(Load n)
    {
        Places.Load(n.Place);
        return default;
    }

    public Unit Visit(AddressOf n)
    {
        if (n is { Declares: true, Place: LocalPlace { Local: var declared } }) Places.Declare(declared);
        Places.AddressOf(n.Place);
        return default;
    }

    public Unit Visit(Store n)
    {
        Places.Store(n.Place, n.Value, keep: true);
        return default;
    }

    public Unit Visit(Call n)
    {
        MethodRef definition = n.Target.Definition;
        bool viaCall = definition.IsStatic;
        if (n.IsBaseCall)
        {
            // a base call: `this`, then `call` of the implementation the direct base class has (IlReferences.BaseMethod), never a virtual dispatch (ECMA-335 III.3.19)
            if (definition.IsStatic || n.Receiver is not Load { Place: ThisPlace { SelfType: ModuleType enclosing } } self)
                throw new IlModelException($"the base call of {definition.Name} has no receiver this (rule B17)");
            Push(self);
            Arguments(definition, n.Args);
            _il.Emit(IlOp.Call, _refs.BaseMethod(enclosing, n.Target));
            return default;
        }
        if (n.Receiver is { } receiver)
        {
            if (definition.IsStatic) throw new IlModelException($"a receiver for the static method {definition.Name}");
            if (receiver.Type is ByRefType { Element: var referenced } && !_frame.IsValueType(referenced))
            {
                // a by-ref to a reference is read through (ldind.ref) to the object the method runs on, as C# calls through a ref or in variable of a class type
                Push(receiver);
                _il.Emit(IlOp.Ldind_Ref);
            }
            else if (_frame.IsValueType(receiver.Type) || receiver.Type is ByRefType)
            {
                Places.AddressOfValue(receiver);
                viaCall = true;
            }
            else
            {
                Push(receiver);
                // C# calls a method of its own class through `this` directly unless the method is a virtual slot an override may replace; any other instance
                // call is callvirt, which also tests the receiver for null.
                viaCall = receiver is Load { Place: ThisPlace } && definition.DeclaringType is ModuleType && !_refs.IsOverridable(n.Target);
            }
        }
        else if (!definition.IsStatic) throw new IlModelException($"no receiver for the instance method {definition.Name}");
        Arguments(definition, n.Args);
        _il.Emit(viaCall ? IlOp.Call : IlOp.Callvirt, _refs.Method(n.Target));
        return default;
    }

    /// <summary>The arguments, positionally against the signature. A <c>params</c> argument given as its elements (<see cref="ArrayInit"/>) is the array; one of a
    /// <c>ReadOnlySpan&lt;T&gt;</c> parameter is converted to the span by its implicit operator (C# 13's params collections lower the same way when no inline array is used).</summary>
    private void Arguments(MethodRef method, ImmutableArray<EmitExpr> args) => Arguments(method.Name, method.ParameterTypes, method.Defaults, method.IsParams, args);

    /// <summary>The arguments of a construction by <paramref name="ctor"/> (<see cref="New"/>, an <see cref="ObjectInit"/>'s, a constructor's base call), by the one rule a method's
    /// take: an argument left out (<see cref="OmittedArgument"/>) is its parameter's declared default, wherever the construction stands.</summary>
    private void ConstructorArguments(CtorRef ctor, ImmutableArray<EmitExpr> args) =>
        Arguments("the constructor of " + EmitTypeText.Format(ctor.DeclaringType), ctor.ParameterTypes, ctor.Defaults, ctor.IsParams, args);

    private void Arguments(string callee, ImmutableArray<EmitType> parameterTypes, ImmutableArray<ParameterDefault> defaults, bool isParams, ImmutableArray<EmitExpr> args)
    {
        if (args.Length != parameterTypes.Length)
            throw new IlModelException($"{callee} takes {parameterTypes.Length} argument(s) and the call passes {args.Length}");
        for (int i = 0; i < args.Length; i++)
        {
            if (args[i] is OmittedArgument omitted) { PushDefault(omitted, defaults, i, callee); continue; }
            Push(args[i]);
            if (isParams && i == args.Length - 1 && args[i] is ArrayInit elements
                && parameterTypes[i] is GenericInstance { Definition: RuntimeType { Type.Name: "ReadOnlySpan`1" } span })
                ArrayToSpan(span, elements.Element);
        }
    }

    /// <summary>Convert the array of <paramref name="element"/> on the stack to <paramref name="span"/> of it (<c>ReadOnlySpan&lt;T&gt;</c>), by the span's implicit operator.</summary>
    private void ArrayToSpan(EmitType span, EmitType element) =>
        _il.Emit(IlOp.Call, _refs.Method(new MethodRef(span, "op_Implicit", [new ArrayType(new GenericParameter(0, GenericOwner.Type))],
            new GenericInstance(span, [new GenericParameter(0, GenericOwner.Type)]), true, 0).On(element)));

    /// <summary>The runtime type object of a type: <c>ldtoken T</c>, then <c>System.Type.GetTypeFromHandle</c> (ECMA-335 III.4.17), as C# lowers <c>typeof</c>.</summary>
    public Unit Visit(TypeOf n)
    {
        _il.Emit(IlOp.Ldtoken, _refs.Type(n.Operand));
        _il.Emit(IlOp.Call, _refs.Imports.Method(RuntimeMembers.Type.GetTypeFromHandle));
        return default;
    }

    /// <summary>A constructor's base call (<see cref="ConstructorDecl.Base"/>), in its prologue: <c>this</c>, the arguments positionally against the base's
    /// constructor, then <c>call</c> of it (ECMA-335 II.10.5.1).</summary>
    public void BaseConstructor(BaseConstructorCall call)
    {
        _il.EmitArgument(IlOp.Ldarg, 0);
        ConstructorArguments(call.Ctor, call.Args);
        _il.Emit(IlOp.Call, _refs.Constructor(call.Ctor));
    }

    public Unit Visit(New n)
    {
        IlType type = _refs.Type(n.Ctor.DeclaringType);
        if (type.IsValueType && n.Args.IsEmpty && _refs.DeclarationOf(n.Ctor.DeclaringType) is not { Constructors.IsEmpty: false })
        {
            // `new S()` of a runtime struct, or of a record struct the module declares with no constructor, is its default value: such a struct declares no parameterless
            // constructor in metadata (ECMA-335 II.10.5.1).
            PushZeroed(type);
            return default;
        }
        ConstructorArguments(n.Ctor, n.Args);
        _il.Emit(IlOp.Newobj, _refs.Constructor(n.Ctor));
        return default;
    }

    public Unit Visit(NewArray n)
    {
        Push(n.Length);
        _il.Emit(IlOp.Newarr, _refs.Type(n.Element));
        return default;
    }

    public Unit Visit(ArrayInit n)
    {
        _il.Emit(IlOp.Ldc_I4, n.Elements.Length);
        _il.Emit(IlOp.Newarr, _refs.Type(n.Element));
        for (int i = 0; i < n.Elements.Length; i++)
        {
            _il.Emit(IlOp.Dup);
            _il.Emit(IlOp.Ldc_I4, i);
            Push(n.Elements[i]);
            Places.StoreElement(n.Element);
        }
        return default;
    }

    /// <summary>A read-only span of its elements: the array of them, converted by <c>ReadOnlySpan&lt;T&gt;.op_Implicit(T[])</c>. The span reads the same elements the C# compiler's
    /// static-data or stack span holds; only where they live differs, which no reader of a <c>ReadOnlySpan&lt;T&gt;</c> observes.</summary>
    public Unit Visit(SpanInit n)
    {
        Visit(new ArrayInit(n.Element, n.Elements));
        ArrayToSpan(((GenericInstance)n.Type).Definition, n.Element);
        return default;
    }

    /// <summary>A call of a local function: its method, through <c>this</c> where the body has an instance, every argument written, then the body's frame by reference when its
    /// functions capture a local (<see cref="IlLambdaHost.Lay"/>); or, for a function of a class frame, an instance method of the frame, through the frame's instance.</summary>
    public Unit Visit(LocalFunctionCall n)
    {
        IlLambdaHost.FrameLayout layout = _closures.LayoutOf(n.Function);
        bool onClass = layout.Environment is not null;
        if (onClass) _closures.PushFrame(layout);
        else if (!_frame.IsStatic) _il.EmitArgument(IlOp.Ldarg, 0);
        foreach (EmitExpr argument in n.Args) Push(argument);
        if (!onClass && layout.Type is not null) _closures.PushFrame(layout);
        _il.Emit(IlOp.Call, layout.Methods[n.Function.Id]);
        return default;
    }

    /// <summary>The declared default of the parameter at <paramref name="position"/>, which C# passes for an argument left out (ECMA-335 II.22.9 holds it in metadata).</summary>
    private void PushDefault(OmittedArgument omitted, ImmutableArray<ParameterDefault> defaults, int position, string callee)
    {
        var declared = (defaults.IsDefaultOrEmpty ? null : defaults.FirstOrDefault(d => d.Position == position))
            ?? throw new IlModelException($"argument {position + 1} of {callee} is omitted, and its parameter declares no default");
        if (declared.Value is null) Visit(new DefaultValue(omitted.ParameterType));
        else PushConstant(omitted.ParameterType, declared.Value);
    }

    /// <summary>An omitted argument is pushed by its call (<see cref="Arguments(MethodRef, ImmutableArray{EmitExpr})"/>), which reads the parameter's default; anywhere else it is a defect of the tree.</summary>
    public Unit Visit(OmittedArgument n) => throw new IlModelException("an omitted argument stands outside a call's argument list (rule B20)");

    public Unit Visit(ObjectInit n)
    {
        IlType type = _refs.Type(n.Type);
        if (!type.IsValueType)
        {
            Visit(n.New);
            foreach (MemberInit init in n.Inits)
            {
                _il.Emit(IlOp.Dup);
                Initialize(init, viaAddress: false);
            }
            return default;
        }
        // A struct is built in a temporary: created, each member set through its address, then read (as C# lowers an object initializer of a struct).
        IlLocal temp = _il.DeclareLocal(type);
        _il.Emit(IlOp.Ldloca, temp);
        if (n.New.Args.IsEmpty && _refs.DeclarationOf(n.New.Ctor.DeclaringType) is not { Constructors.IsEmpty: false }) _il.Emit(IlOp.Initobj, type);
        else
        {
            ConstructorArguments(n.New.Ctor, n.New.Args);
            _il.Emit(IlOp.Call, _refs.Constructor(n.New.Ctor));
        }
        foreach (MemberInit init in n.Inits)
        {
            _il.Emit(IlOp.Ldloca, temp);
            Initialize(init, viaAddress: true);
        }
        _il.Emit(IlOp.Ldloc, temp);
        return default;
    }

    /// <summary>One member initializer, its instance (or the instance's address) on the stack.</summary>
    private void Initialize(MemberInit init, bool viaAddress)
    {
        switch (init)
        {
            case PropertyInit p:
                MethodRef setter = p.Property.Setter ?? throw new IlModelException($"the property {p.Property.Name} is initialized and has no setter");
                Push(p.Value);
                _il.Emit(viaAddress ? IlOp.Call : IlOp.Callvirt, _refs.Method(setter));
                return;
            case FieldInit f:
                Push(f.Value);
                _il.Emit(IlOp.Stfld, _refs.Field(f.Field));
                return;
            default:
                throw new IlModelException($"the IL emitter emits no {init.GetType().Name}");
        }
    }

    /// <summary>A <c>with</c> expression as C# lowers it (the C# records feature specification, "with expression"; a record struct's, the record structs specification): a record class is copied by its <c>&lt;Clone&gt;$</c> method and
    /// each init setter called on the copy, which <c>dup</c> keeps on the stack; a record struct is copied by value into a temporary, each setter called through its address,
    /// and the temporary read.</summary>
    public Unit Visit(CloneWith n)
    {
        IlType type = _refs.Type(n.Type);
        Push(n.Record);
        if (type.IsValueType)
        {
            IlLocal temp = _il.DeclareLocal(type);
            _il.Emit(IlOp.Stloc, temp);
            foreach (PropertyInit init in n.Inits)
            {
                _il.Emit(IlOp.Ldloca, temp);
                Initialize(init, viaAddress: true);
            }
            _il.Emit(IlOp.Ldloc, temp);
            return default;
        }
        _il.Emit(IlOp.Callvirt, _refs.Method(new MethodRef(n.Type, CloneMethodName, [], n.Type, false, 0)));
        foreach (PropertyInit init in n.Inits)
        {
            _il.Emit(IlOp.Dup);
            Initialize(init, viaAddress: false);
        }
        return default;
    }

    /// <summary>The name C# gives a record class's copy method, the clone method a <c>with</c> expression calls (the C# records feature specification, "Copy and Clone members").</summary>
    private const string CloneMethodName = "<Clone>$";

    /// <summary>A conversion (the lowering inserts every one; ECMA-335 III.3.27 to III.3.29 and III.4.1 to III.4.33).</summary>
    public Unit Visit(Conversion n)
    {
        Push(n.Operand);
        switch (n.Kind)
        {
            case ConversionKind.Identity:
                // C#'s explicit cast of a float or a double narrows an intermediate the CLI may hold at a higher precision (ECMA-335 I.12.1.3).
                if (EmitTypeText.Is(n.To, Primitive.Single)) _il.Emit(IlOp.Conv_R4);
                else if (EmitTypeText.Is(n.To, Primitive.Double)) _il.Emit(IlOp.Conv_R8);
                break;
            case ConversionKind.NumericWiden or ConversionKind.NumericNarrowUnchecked or ConversionKind.NumericNarrowChecked:
                Numeric(Kind(n.Operand.Type), Kind(n.To), n.Kind == ConversionKind.NumericNarrowChecked);
                break;
            case ConversionKind.UserDefined:
                _il.Emit(IlOp.Call, _refs.Method(n.UserMethod ?? throw new IlModelException("a user-defined conversion that names no operator")));
                break;
            case ConversionKind.Box:
                _il.Emit(IlOp.Box, _refs.Type(n.Operand.Type));
                break;
            case ConversionKind.Unbox:
                _il.Emit(IlOp.Unbox_Any, _refs.Type(n.To));
                break;
            case ConversionKind.Reference:
                if (!Widens(n.Operand.Type, n.To)) _il.Emit(IlOp.Castclass, _refs.Type(n.To));
                break;
            case ConversionKind.TryReference:
                _il.Emit(IlOp.Isinst, _refs.Type(n.To));
                break;
            default:
                throw new IlModelException($"the IL emitter emits no {n.Kind} conversion");
        }
        return default;

        static Primitive Kind(EmitType type) => type is PrimitiveType p ? p.Kind
            : throw new IlModelException($"a numeric conversion of the non-primitive {EmitTypeText.Format(type)}");
    }

    /// <summary>Whether a reference conversion from <paramref name="from"/> to <paramref name="to"/> is implicit (to <c>object</c>, or a module type to an interface it lists), and
    /// so no instruction: C# casts only a conversion that may fail.</summary>
    private bool Widens(EmitType from, EmitType to) =>
        EmitTypeText.Is(to, Primitive.Object)
        || EmitTypeText.Same(from, to)
        || (_refs.DeclarationOf(from) is { } decl && to is RuntimeType r && _refs.Lists(decl, r));

    /// <summary>A numeric conversion between two of the CLI's numeric types (ECMA-334 clause 10.3.2's table, by the CLI's instructions).</summary>
    private void Numeric(Primitive from, Primitive to, bool @checked)
    {
        bool unsignedFrom = from is Primitive.Byte or Primitive.UInt16 or Primitive.Char or Primitive.UInt32 or Primitive.UInt64;
        bool floatingFrom = from is Primitive.Single or Primitive.Double;
        if (to is Primitive.Single or Primitive.Double)
        {
            if (unsignedFrom) _il.Emit(IlOp.Conv_R_Un);
            _il.Emit(to == Primitive.Single ? IlOp.Conv_R4 : IlOp.Conv_R8);
            return;
        }
        if (!@checked)
        {
            _il.Emit(to switch
            {
                Primitive.SByte => IlOp.Conv_I1,
                Primitive.Byte => IlOp.Conv_U1,
                Primitive.Int16 => IlOp.Conv_I2,
                Primitive.UInt16 or Primitive.Char => IlOp.Conv_U2,
                Primitive.Int32 => IlOp.Conv_I4,
                Primitive.UInt32 => IlOp.Conv_U4,
                Primitive.Int64 => unsignedFrom ? IlOp.Conv_U8 : IlOp.Conv_I8,
                Primitive.UInt64 => unsignedFrom || floatingFrom ? IlOp.Conv_U8 : IlOp.Conv_I8,
                _ => throw new IlModelException($"no numeric conversion to {to}"),
            });
            return;
        }
        bool un = unsignedFrom && !floatingFrom;
        _il.Emit(to switch
        {
            Primitive.SByte => un ? IlOp.Conv_Ovf_I1_Un : IlOp.Conv_Ovf_I1,
            Primitive.Byte => un ? IlOp.Conv_Ovf_U1_Un : IlOp.Conv_Ovf_U1,
            Primitive.Int16 => un ? IlOp.Conv_Ovf_I2_Un : IlOp.Conv_Ovf_I2,
            Primitive.UInt16 or Primitive.Char => un ? IlOp.Conv_Ovf_U2_Un : IlOp.Conv_Ovf_U2,
            Primitive.Int32 => un ? IlOp.Conv_Ovf_I4_Un : IlOp.Conv_Ovf_I4,
            Primitive.UInt32 => un ? IlOp.Conv_Ovf_U4_Un : IlOp.Conv_Ovf_U4,
            Primitive.Int64 => un ? IlOp.Conv_Ovf_I8_Un : IlOp.Conv_Ovf_I8,
            Primitive.UInt64 => un ? IlOp.Conv_Ovf_U8_Un : IlOp.Conv_Ovf_U8,
            _ => throw new IlModelException($"no checked numeric conversion to {to}"),
        });
    }

    public Unit Visit(Unary n)
    {
        Push(n.Operand);
        switch (n.Op)
        {
            case UnaryOp.Negate: _il.Emit(IlOp.Neg); break;
            case UnaryOp.BitwiseNot: _il.Emit(IlOp.Not); break;
            case UnaryOp.Not:
                _il.Emit(IlOp.Ldc_I4, 0);
                _il.Emit(IlOp.Ceq);
                break;
            default: throw new IlModelException($"the IL emitter emits no {n.Op}");
        }
        return default;
    }

    /// <summary>A binary operator on two operands of one promoted primitive type, or <c>==</c>/<c>!=</c> of two references (ECMA-335 III.3 and III.1.5's comparison table;
    /// a float's <c>&lt;=</c> is the negation of an unordered <c>&gt;</c>, so it is false when an operand is NaN, as C#'s).</summary>
    public Unit Visit(Binary n)
    {
        Push(n.Left);
        Push(n.Right);
        Operator(n.Op, n.Left.Type, n.Checked);
        return default;
    }

    /// <summary>The operator <paramref name="op"/> over two operands of <paramref name="operand"/>'s type, on the stack.</summary>
    public void Operator(BinaryOp op, EmitType operand, bool @checked)
    {
        Primitive? kind = operand is PrimitiveType p ? EmitOperators.Promoted(p.Kind) : null;
        bool unsigned = kind is Primitive.UInt32 or Primitive.UInt64;
        bool floating = kind is Primitive.Single or Primitive.Double;
        switch (op)
        {
            case BinaryOp.Add: _il.Emit(@checked && !floating ? (unsigned ? IlOp.Add_Ovf_Un : IlOp.Add_Ovf) : IlOp.Add); break;
            case BinaryOp.Subtract: _il.Emit(@checked && !floating ? (unsigned ? IlOp.Sub_Ovf_Un : IlOp.Sub_Ovf) : IlOp.Sub); break;
            case BinaryOp.Multiply: _il.Emit(@checked && !floating ? (unsigned ? IlOp.Mul_Ovf_Un : IlOp.Mul_Ovf) : IlOp.Mul); break;
            case BinaryOp.Divide: _il.Emit(unsigned ? IlOp.Div_Un : IlOp.Div); break;
            case BinaryOp.Remainder: _il.Emit(unsigned ? IlOp.Rem_Un : IlOp.Rem); break;
            case BinaryOp.And: _il.Emit(IlOp.And); break;
            case BinaryOp.Or: _il.Emit(IlOp.Or); break;
            case BinaryOp.Xor: _il.Emit(IlOp.Xor); break;
            case BinaryOp.ShiftLeft: _il.Emit(IlOp.Shl); break;
            case BinaryOp.ShiftRight: _il.Emit(unsigned ? IlOp.Shr_Un : IlOp.Shr); break;
            case BinaryOp.Equal: _il.Emit(IlOp.Ceq); break;
            case BinaryOp.NotEqual: _il.Emit(IlOp.Ceq); Negate(); break;
            case BinaryOp.Less: _il.Emit(unsigned ? IlOp.Clt_Un : IlOp.Clt); break;
            case BinaryOp.Greater: _il.Emit(unsigned ? IlOp.Cgt_Un : IlOp.Cgt); break;
            case BinaryOp.LessOrEqual: _il.Emit(unsigned || floating ? IlOp.Cgt_Un : IlOp.Cgt); Negate(); break;
            case BinaryOp.GreaterOrEqual: _il.Emit(unsigned || floating ? IlOp.Clt_Un : IlOp.Clt); Negate(); break;
            default: throw new IlModelException($"the IL emitter emits no {op}");
        }
        return;

        void Negate()
        {
            _il.Emit(IlOp.Ldc_I4, 0);
            _il.Emit(IlOp.Ceq);
        }
    }

    public Unit Visit(Logical n)
    {
        // each operand but the last decides the chain when it is false (&&) or true (||); the last one's value is the chain's
        IlLabel shortCut = _il.DefineLabel(), end = _il.DefineLabel();
        for (int i = 0; i < n.Operands.Length - 1; i++)
        {
            Push(n.Operands[i]);
            _il.Branch(n.Op == LogicalOp.AndAlso ? IlOp.Brfalse : IlOp.Brtrue, shortCut);
        }
        Push(n.Operands[^1]);
        _il.Branch(IlOp.Br, end);
        _il.MarkLabel(shortCut);
        _il.Emit(IlOp.Ldc_I4, n.Op == LogicalOp.AndAlso ? 0 : 1);
        _il.MarkLabel(end);
        return default;
    }

    public Unit Visit(Conditional n)
    {
        // a var pattern's test always holds, and so does a chain of them: each subject is stored into its designation and the true arm follows, as Roslyn drops the branch
        // of a constant condition
        if (Captures(n.Condition) is { } captures)
        {
            foreach (var capture in captures) Capture((IsPattern)capture);
            Push(n.WhenTrue);
            return default;
        }
        IlLabel otherwise = _il.DefineLabel(), end = _il.DefineLabel();
        Push(n.Condition);
        _il.Branch(IlOp.Brfalse, otherwise);
        Push(n.WhenTrue);
        if (n.WhenTrue is not ThrowExpr) _il.Branch(IlOp.Br, end);
        _il.MarkLabel(otherwise);
        Push(n.WhenFalse);
        _il.MarkLabel(end);
        return default;
    }

    /// <summary>The var patterns that are the whole of <paramref name="condition"/>, one or an AND of several; null for any other condition.</summary>
    private static ImmutableArray<EmitExpr>? Captures(EmitExpr condition) => condition switch
    {
        IsPattern { Pattern: VarPattern } => [condition],
        Logical { Op: LogicalOp.AndAlso } all when all.Operands.All(static o => o is IsPattern { Pattern: VarPattern }) => all.Operands,
        _ => null,
    };

    public Unit Visit(ArrayLength n)
    {
        Push(n.Array);
        _il.Emit(IlOp.Ldlen);
        _il.Emit(IlOp.Conv_I4);
        return default;
    }

    /// <summary><c>receiver[index] op= value</c> as Roslyn writes it: the receiver and the index each held in a temporary, then the setter's call on them of the getter's
    /// call combined with the value.</summary>
    public Unit Visit(IndexerCompound n)
    {
        if (_frame.IsValueType(n.Receiver.Type) || n.Receiver.Type is ByRefType) throw Unprinted(n);   // a struct receiver's element is reached by its address: no family builds one
        IlLocal receiver = _il.DeclareLocal(_refs.Type(n.Receiver.Type)), index = _il.DeclareLocal(_refs.Type(n.Index.Type));
        Push(n.Receiver);
        _il.Emit(IlOp.Stloc, receiver);
        Push(n.Index);
        _il.Emit(IlOp.Stloc, index);
        _il.Emit(IlOp.Ldloc, receiver);
        _il.Emit(IlOp.Ldloc, index);
        _il.Emit(IlOp.Ldloc, receiver);
        _il.Emit(IlOp.Ldloc, index);
        _il.Emit(IlOp.Callvirt, _refs.Method(n.Getter));
        var combined = (Binary)n.Expansion().Args[1];
        Push(n.Value);
        Operator(combined.Op, combined.Left.Type, combined.Checked);
        _il.Emit(IlOp.Callvirt, _refs.Method(n.Setter));
        return default;
    }

    public Unit Visit(PostIncrement n)
    {
        Places.Increment(n, keep: true);
        return default;
    }

    public Unit Visit(Coalesce n)
    {
        IlLabel end = _il.DefineLabel();
        Push(n.Left);
        _il.Emit(IlOp.Dup);
        _il.Branch(IlOp.Brtrue, end);
        _il.Emit(IlOp.Pop);
        Push(n.Right);
        _il.MarkLabel(end);
        return default;
    }

    public Unit Visit(ThrowExpr n)
    {
        Push(n.Exception);
        _il.Emit(IlOp.Throw);
        return default;
    }

    public Unit Visit(IsNull n)
    {
        Push(n.Operand);
        _il.Emit(IlOp.Ldnull);
        _il.Emit(n.Negated ? IlOp.Cgt_Un : IlOp.Ceq);
        return default;
    }

    /// <summary>"Concatenate these strings, in order": none is the empty string, one is itself, two to four are <c>string.Concat</c> of that many, more are <c>string.Concat</c>
    /// of an array of them.</summary>
    public Unit Visit(StringConcat n)
    {
        var text = new PrimitiveType(Primitive.String);
        switch (n.Parts.Length)
        {
            case 0:
                _il.Emit(IlOp.Ldstr, "");
                break;
            case 1:
                Push(n.Parts[0]);
                break;
            case <= 4:
                foreach (EmitExpr part in n.Parts) Push(part);
                _il.Emit(IlOp.Call, _refs.Method(new MethodRef(text, "Concat", [.. Enumerable.Repeat<EmitType>(text, n.Parts.Length)], text, true, 0)));
                break;
            default:
                Visit(new ArrayInit(text, n.Parts));
                _il.Emit(IlOp.Call, _refs.Method(new MethodRef(text, "Concat", [new ArrayType(text)], text, true, 0)));
                break;
        }
        return default;
    }

    /// <summary>A pattern test, <c>x is pattern d</c>, as C# compiles it (ECMA-334 12.12.12, 11): the subject is evaluated once, into a temporary, and tested by
    /// <see cref="Test"/>; on a match the designation receives it (a <c>Nullable&lt;T&gt;</c>'s, tested by <c>{ }</c>, receives the <c>T</c> it holds, through
    /// <c>GetValueOrDefault</c>) and the test is <c>true</c>, else <c>false</c>. A designation is definitely assigned only where the test is true (CS0165), so assigning it only
    /// on the match is the same program as Roslyn's assigning it before the test. A var pattern matches always: the subject is stored into its designation.</summary>
    public Unit Visit(IsPattern n)
    {
        if (n.Pattern is VarPattern)
        {
            Capture(n);
            _il.Emit(IlOp.Ldc_I4, 1);
            return default;
        }
        EmitType type = n.Operand.Type;
        IlLocal subject = Hold(n.Operand);
        IlLabel fail = _il.DefineLabel(), end = _il.DefineLabel();
        Test(n.Pattern, subject, type, fail);
        if (n.Designation is { } designation)
        {
            if (EmitTypeRules.NullableValue(type) is { } held)
            {
                _il.Emit(IlOp.Ldloca, subject);
                _il.Emit(IlOp.Call, _refs.Method(RuntimeRefs.Nullable_1.GetValueOrDefault.On(held)));
            }
            else _il.Emit(IlOp.Ldloc, subject);
            Places.StoreTop(designation);
        }
        _il.Emit(IlOp.Ldc_I4, 1);
        _il.Branch(IlOp.Br, end);
        _il.MarkLabel(fail);
        _il.Emit(IlOp.Ldc_I4, 0);
        _il.MarkLabel(end);
        return default;
    }

    /// <summary>A switch expression as C# compiles it (ECMA-334 12.11): the subject is evaluated once, into a temporary; each arm's pattern is tested in the order written
    /// (<see cref="Test"/>), and the first that matches gives the value; when none does, the discard arm's <see cref="SwitchExpr.Default"/> does. The node's discard arm makes the
    /// switch total, so no subject reaches the <c>SwitchExpressionException</c> Roslyn throws from a switch that is not exhaustive. Roslyn may test the arms' constants in
    /// another order (its decision DAG), which no program observes: a pattern over an integer subject (the checker's rule for the node) reads only the subject.</summary>
    public Unit Visit(SwitchExpr n)
    {
        EmitType type = n.Subject.Type;
        IlLocal subject = Hold(n.Subject);
        IlLabel end = _il.DefineLabel();
        foreach (SwitchArm arm in n.Arms)
        {
            IlLabel next = _il.DefineLabel();
            Test(arm.Pattern, subject, type, next);
            Push(arm.Value);
            if (arm.Value is not ThrowExpr) _il.Branch(IlOp.Br, end);
            _il.MarkLabel(next);
        }
        Push(n.Default);
        _il.MarkLabel(end);
        return default;
    }

    /// <summary>The value of <paramref name="value"/>, evaluated once into a temporary of its type, which a pattern test reads.</summary>
    private IlLocal Hold(EmitExpr value)
    {
        IlLocal temporary = _il.DeclareLocal(_refs.Type(value.Type));
        Push(value);
        _il.Emit(IlOp.Stloc, temporary);
        return temporary;
    }

    /// <summary>The one pattern test (<see cref="IlPatternTest"/>; ECMA-334 11, the C# 9 patterns the tree holds, <see cref="EmitPattern"/>): falls through when the value <paramref name="subject"/> holds, of
    /// <paramref name="type"/>, matches <paramref name="pattern"/>, and jumps to <paramref name="fail"/> when it does not. Nothing it tests has an effect but a property pattern's
    /// getter, called once per subpattern in the order written, after the subject's null test, as C# calls it.</summary>
    private void Test(EmitPattern pattern, IlLocal subject, EmitType type, IlLabel fail) => pattern.Accept(new IlPatternTest(_frame, this, subject, type, fail));

    /// <summary>The store of a var pattern's subject into its designation.</summary>
    private void Capture(IsPattern n)
    {
        Push(n.Operand);
        Places.StoreTop(n.Designation!);
    }

    /// <summary>Compare the two strings on the stack by <c>string.op_Equality</c>, ordinal equality, as C# compares a string switch and a string constant pattern.</summary>
    public void StringEquality() =>
        _il.Emit(IlOp.Call, _refs.Method(new MethodRef(new PrimitiveType(Primitive.String), "op_Equality",
            [new PrimitiveType(Primitive.String), new PrimitiveType(Primitive.String)], new PrimitiveType(Primitive.Boolean), true, 0)));

    /// <summary>Order the two strings on the stack by <c>string.CompareOrdinal</c>: an <c>int</c> below zero, zero or above it. A null string is below every other.</summary>
    public void StringOrder() =>
        _il.Emit(IlOp.Call, _refs.Method(new MethodRef(new PrimitiveType(Primitive.String), "CompareOrdinal",
            [new PrimitiveType(Primitive.String), new PrimitiveType(Primitive.String)], new PrimitiveType(Primitive.Int32), true, 0)));

    /// <summary>A lambda: a method the printer adds to the type that holds the body (<see cref="IlLambdaHost"/>), made a delegate by <c>ldftn</c> and the delegate's constructor
    /// (ECMA-335 II.14.6). A static lambda's delegate is made once and cached in a static field, as C# caches it.</summary>
    public Unit Visit(Lambda n)
    {
        if (_closures.EnvironmentOf(n) is { } environment) _lambdas.Emit(_il, n, environment, () => _closures.PushEnvironment(environment.Id));
        else _lambdas.Emit(_il, n, !n.IsStatic && EmitWalk.Find<ThisPlace>(n.Body).Count > 0 ? _closures.PushThis : null);
        return default;
    }

    /// <summary>A method as a delegate (ECMA-335 II.14.6, III.4.21): the object it binds (null for a static method), <c>ldftn</c> of the method, and the delegate's constructor.
    /// An instance method is a non-virtual method of a module type (the tree checker's rule), so <c>ldftn</c> names it directly, as C# does for a method group of its own class.</summary>
    public Unit Visit(MethodGroup n)
    {
        if (n.Method.IsStatic != (n.Receiver is null))
            throw new IlModelException(n.Method.IsStatic ? $"a receiver for the static method group {n.Method.Name}" : $"no receiver for the instance method group {n.Method.Name}");
        if (n.Receiver is { } receiver) Push(receiver);
        else _il.Emit(IlOp.Ldnull);
        _il.Emit(IlOp.Ldftn, _refs.Method(n.Method));
        _il.Emit(IlOp.Newobj, _refs.DelegateConstructor(n.DelegateType));
        return default;
    }

    private static IlModelException Unprinted(EmitNode node) =>
        new($"the IL emitter emits no {node.GetType().Name} yet: the family package that first admits one to an IL writer adds its arm");
}
