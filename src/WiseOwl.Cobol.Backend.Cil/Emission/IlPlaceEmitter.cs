// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>⛔ THE OPERATIONS ON A PLACE: load its value, push its address, store to it and increment it, with the typed indirect and element instructions they choose
/// (ECMA-335 III.3.42, III.3.62, III.4.7, III.4.26). Each operation is an <see cref="IEmitPlaceVisitor{T}"/>, so a place kind added to the tree fails to compile here until
/// every operation has its arm; a kind an operation does not take is refused by an arm of its own. A variable a closure environment or a frame holds is a field of the instance
/// <see cref="IlClosureScope"/> pushes; the operands of a place (an array, an index, an instance) are expressions, which the expression emitter that owns this class pushes.</summary>
internal sealed class IlPlaceEmitter
{
    private readonly IlBodyFrame _frame;
    private readonly IlBodyBuilder _il;
    private readonly IlReferences _refs;
    private readonly IlClosureScope _closures;
    private readonly IlBodyEmitter _expressions;
    private readonly Loads _loads;
    private readonly Addresses _addresses;

    /// <summary>The places of the body <paramref name="frame"/> is of, their operands pushed by <paramref name="expressions"/>.</summary>
    public IlPlaceEmitter(IlBodyFrame frame, IlClosureScope closures, IlBodyEmitter expressions)
    {
        (_frame, _il, _refs, _closures, _expressions) = (frame, frame.Il, frame.Refs, closures, expressions);
        _loads = new Loads(this);
        _addresses = new Addresses(this);
    }

    /// <summary>Push the value at <paramref name="place"/>.</summary>
    public void Load(EmitPlace place) => place.Accept(_loads);

    /// <summary>Push the address of <paramref name="place"/>.</summary>
    public void AddressOf(EmitPlace place) => place.Accept(_addresses);

    /// <summary>Store <paramref name="value"/> at <paramref name="place"/>; with <paramref name="keep"/> the value stored stays on the stack (an assignment expression).</summary>
    public void Store(EmitPlace place, EmitExpr value, bool keep) => new Stores(this, value, keep).Into(place);

    /// <summary><c>variable++</c> (ECMA-334 12.8.16), its old value kept on the stack (<paramref name="keep"/>) or, as a statement, not kept, as Roslyn writes a discarded increment.
    /// The variable is read once and written once: a local of this body by <c>ldloc</c> and <c>stloc</c>, a parameter by its argument or through its address; a variable that is a field (a captured variable of a closure environment,
    /// <see cref="CapturedPlace"/>, or a local a local function's frame holds, this body's or the class frame a lambda reaches) through its instance, pushed once and <c>dup</c>ed for the <c>ldfld</c> and the <c>stfld</c>. The
    /// addition is unchecked, C#'s default context, which the C# back end compiles under.</summary>
    public void Increment(PostIncrement n, bool keep) => n.Place.Accept(new Increments(this, n.Type, keep));

    /// <summary>Make the IL local of <paramref name="local"/>, which the tree declares here, unless a frame holds it.</summary>
    public void Declare(Local local)
    {
        if (!_closures.Holds(local)) _frame.DeclareLocal(local);
    }

    /// <summary>Store the value on the stack into <paramref name="local"/>, the variable a catch or a pattern declares: its IL local, or its field of the frame (through a temporary, since the frame's address comes first).</summary>
    public void StoreTop(Local local)
    {
        if (!_closures.Holds(local))
        {
            _il.Emit(IlOp.Stloc, _frame.DeclareLocal(local));
            return;
        }
        IlLocal temporary = _il.DeclareLocal(_refs.Type(local.Type));
        _il.Emit(IlOp.Stloc, temporary);
        IlFieldDef field = _closures.PushHolder(local)!;
        _il.Emit(IlOp.Ldloc, temporary);
        _il.Emit(IlOp.Stfld, field);
    }

    /// <summary>Push the address of the value <paramref name="expression"/> denotes: of its place when it reads one, else of a temporary holding it.</summary>
    public void AddressOfValue(EmitExpr expression)
    {
        if (expression is Load load) AddressOf(load.Place);
        else if (expression is AddressOf || expression.Type is ByRefType) _expressions.Push(expression);
        else
        {
            IlLocal temporary = _il.DeclareLocal(_refs.Type(expression.Type));
            _expressions.Push(expression);
            _il.Emit(IlOp.Stloc, temporary);
            _il.Emit(IlOp.Ldloca, temporary);
        }
    }

    /// <summary>Push the instance a field is read through: its address when it is a struct (a field of a struct is reached through the struct's storage, never a copy, so a
    /// store lands in it), its reference otherwise.</summary>
    private void Instance(EmitExpr instance)
    {
        if (_frame.IsValueType(instance.Type)) AddressOfValue(instance);
        else _expressions.Push(instance);
    }

    /// <summary>Push the array and the index of <paramref name="place"/>.</summary>
    private void ArrayAndIndex(ElementPlace place)
    {
        _expressions.Push(place.Array);
        _expressions.Push(place.Index);
    }

    /// <summary>The arms of <see cref="Load"/>.</summary>
    private sealed class Loads(IlPlaceEmitter e) : IEmitPlaceVisitor<Unit>
    {
        private readonly IlBodyBuilder _il = e._il;

        public Unit Visit(LocalPlace n)
        {
            if (e._closures.PushHolder(n.Local) is { } held) _il.Emit(IlOp.Ldfld, held);
            else _il.Emit(IlOp.Ldloc, e._frame.LocalOf(n.Local));
            return default;
        }

        public Unit Visit(ParamPlace n)
        {
            if (e._closures.PushHolder(n) is { } held)
            {
                _il.Emit(IlOp.Ldfld, held);
                return default;
            }
            _il.EmitArgument(IlOp.Ldarg, e._frame.Argument(n));
            if (e._frame.IsByRef(n)) e.LoadIndirect(n.Type);
            return default;
        }

        public Unit Visit(EnclosingParamPlace n)
        {
            _il.Emit(IlOp.Ldfld, e._closures.PushHolder(n));
            return default;
        }

        public Unit Visit(ThisPlace n)
        {
            e._closures.PushThis();
            if (e._frame.IsValueType(n.SelfType)) _il.Emit(IlOp.Ldobj, e._refs.Type(n.SelfType));
            return default;
        }

        public Unit Visit(CapturedPlace n)
        {
            _il.Emit(IlOp.Ldfld, e._closures.PushHolder(n));
            return default;
        }

        public Unit Visit(FieldPlace n)
        {
            if (n.Instance is { } instance) e.Instance(instance);
            _il.Emit(n.Instance is null ? IlOp.Ldsfld : IlOp.Ldfld, e._refs.Field(n.Field));
            return default;
        }

        public Unit Visit(ElementPlace n)
        {
            e.ArrayAndIndex(n);
            e.LoadElement(n.Type);
            return default;
        }

        public Unit Visit(DerefPlace n)
        {
            e._expressions.Push(n.ByRef);
            e.LoadIndirect(n.Type);
            return default;
        }

        /// <summary>A value is no variable: rule B14 lets only its address be taken.</summary>
        public Unit Visit(ValuePlace n) => throw new IlModelException($"the IL emitter reads no {nameof(ValuePlace)}");
    }

    /// <summary>The arms of <see cref="AddressOf"/>.</summary>
    private sealed class Addresses(IlPlaceEmitter e) : IEmitPlaceVisitor<Unit>
    {
        private readonly IlBodyBuilder _il = e._il;

        public Unit Visit(LocalPlace n)
        {
            if (e._closures.PushHolder(n.Local) is { } held) _il.Emit(IlOp.Ldflda, held);
            else _il.Emit(IlOp.Ldloca, e._frame.LocalOf(n.Local));
            return default;
        }

        public Unit Visit(ParamPlace n)
        {
            if (e._closures.PushHolder(n) is { } held) _il.Emit(IlOp.Ldflda, held);
            else _il.EmitArgument(e._frame.IsByRef(n) ? IlOp.Ldarg : IlOp.Ldarga, e._frame.Argument(n));
            return default;
        }

        public Unit Visit(EnclosingParamPlace n)
        {
            _il.Emit(IlOp.Ldflda, e._closures.PushHolder(n));
            return default;
        }

        public Unit Visit(ThisPlace n)
        {
            if (!e._frame.IsValueType(n.SelfType)) throw new IlModelException("the address of `this` of a class");
            _il.EmitArgument(IlOp.Ldarg, 0);
            return default;
        }

        public Unit Visit(CapturedPlace n)
        {
            _il.Emit(IlOp.Ldflda, e._closures.PushHolder(n));
            return default;
        }

        public Unit Visit(FieldPlace n)
        {
            if (n.Instance is { } instance) e.Instance(instance);
            _il.Emit(n.Instance is null ? IlOp.Ldsflda : IlOp.Ldflda, e._refs.Field(n.Field));
            return default;
        }

        public Unit Visit(ElementPlace n)
        {
            e.ArrayAndIndex(n);
            _il.Emit(IlOp.Ldelema, e._refs.Type(n.Type));
            return default;
        }

        public Unit Visit(DerefPlace n)
        {
            e._expressions.Push(n.ByRef);
            return default;
        }

        /// <summary>The temporary C# makes for a struct value whose member is accessed (kb/Work PB6907): the value, stored and addressed.</summary>
        public Unit Visit(ValuePlace n)
        {
            e._expressions.Push(n.Value);
            IlLocal temporary = _il.DeclareLocal(e._refs.Type(n.Type));
            _il.Emit(IlOp.Stloc, temporary);
            _il.Emit(IlOp.Ldloca, temporary);
            return default;
        }
    }

    /// <summary>The arms of <see cref="Store"/>, each the same three steps: what the place is reached through, the value, the store.</summary>
    private sealed class Stores(IlPlaceEmitter e, EmitExpr value, bool keep) : IEmitPlaceVisitor<Unit>
    {
        private readonly IlBodyBuilder _il = e._il;
        private IlLocal? _kept;   // the copy of the value that stays on the stack, in a temporary while the store takes the value

        public void Into(EmitPlace place)
        {
            place.Accept(this);
            if (_kept is not null) _il.Emit(IlOp.Ldloc, _kept);
        }

        private void Value(EmitPlace place)
        {
            e._expressions.Push(value);
            if (!keep) return;
            _il.Emit(IlOp.Dup);
            _kept = _il.DeclareLocal(e._refs.Type(place.Type));
            _il.Emit(IlOp.Stloc, _kept);
        }

        /// <summary>The value into <paramref name="field"/> of the instance on the stack, which holds the variable <paramref name="place"/> names.</summary>
        private Unit IntoHolder(EmitPlace place, IlFieldDef field)
        {
            Value(place);
            _il.Emit(IlOp.Stfld, field);
            return default;
        }

        public Unit Visit(LocalPlace n)
        {
            if (e._closures.PushHolder(n.Local) is { } held) return IntoHolder(n, held);
            Value(n);
            _il.Emit(IlOp.Stloc, e._frame.LocalOf(n.Local));
            return default;
        }

        public Unit Visit(ParamPlace n)
        {
            if (e._closures.PushHolder(n) is { } held) return IntoHolder(n, held);
            int argument = e._frame.Argument(n);
            if (e._frame.IsByRef(n))
            {
                _il.EmitArgument(IlOp.Ldarg, argument);
                Value(n);
                e.StoreIndirect(n.Type);
                return default;
            }
            Value(n);
            _il.EmitArgument(IlOp.Starg, argument);
            return default;
        }

        public Unit Visit(EnclosingParamPlace n) => IntoHolder(n, e._closures.PushHolder(n));

        public Unit Visit(ThisPlace n)
        {
            if (!e._frame.IsValueType(n.SelfType)) throw new IlModelException("a store to `this` of a class");
            _il.EmitArgument(IlOp.Ldarg, 0);
            Value(n);
            _il.Emit(IlOp.Stobj, e._refs.Type(n.SelfType));
            return default;
        }

        public Unit Visit(CapturedPlace n) => IntoHolder(n, e._closures.PushHolder(n));

        public Unit Visit(FieldPlace n)
        {
            if (n.Instance is { } instance) e.Instance(instance);
            Value(n);
            _il.Emit(n.Instance is null ? IlOp.Stsfld : IlOp.Stfld, e._refs.Field(n.Field));
            return default;
        }

        public Unit Visit(ElementPlace n)
        {
            e.ArrayAndIndex(n);
            Value(n);
            e.StoreElement(n.Type);
            return default;
        }

        public Unit Visit(DerefPlace n)
        {
            e._expressions.Push(n.ByRef);
            Value(n);
            e.StoreIndirect(n.Type);
            return default;
        }

        /// <summary>A value is no variable: rule B14 lets only its address be taken.</summary>
        public Unit Visit(ValuePlace n) => throw new IlModelException($"the IL emitter stores to no {nameof(ValuePlace)}");
    }

    /// <summary>The arms of <see cref="Increment"/>, over a variable of <paramref name="type"/>.</summary>
    private sealed class Increments(IlPlaceEmitter e, EmitType type, bool keep) : IEmitPlaceVisitor<Unit>
    {
        private readonly IlBodyBuilder _il = e._il;

        public Unit Visit(LocalPlace n)
        {
            if (e._closures.PushHolder(n.Local) is { } held) return InHolder(held);
            IlLocal local = e._frame.LocalOf(n.Local);
            _il.Emit(IlOp.Ldloc, local);
            if (keep) _il.Emit(IlOp.Dup);
            AddOne();
            _il.Emit(IlOp.Stloc, local);
            return default;
        }

        public Unit Visit(ParamPlace n)
        {
            if (e._closures.PushHolder(n) is { } held) return InHolder(held);
            int argument = e._frame.Argument(n);
            _il.EmitArgument(IlOp.Ldarg, argument);
            if (e._frame.IsByRef(n))
            {
                // a by-reference parameter is written through the address pushed first, so the old value waits in a temporary; a by-value one is as a local is
                _il.Emit(IlOp.Dup);
                e.LoadIndirect(n.Type);
                IlLocal? old = KeepOld();
                AddOne();
                e.StoreIndirect(n.Type);
                if (old is not null) _il.Emit(IlOp.Ldloc, old);
                return default;
            }
            if (keep) _il.Emit(IlOp.Dup);
            AddOne();
            _il.EmitArgument(IlOp.Starg, argument);
            return default;
        }

        public Unit Visit(CapturedPlace n) => InHolder(e._closures.PushHolder(n));

        /// <summary>The variable that is <paramref name="field"/> of the instance on the stack.</summary>
        private Unit InHolder(IlFieldDef field)
        {
            _il.Emit(IlOp.Dup);
            _il.Emit(IlOp.Ldfld, field);
            IlLocal? old = KeepOld();
            AddOne();
            _il.Emit(IlOp.Stfld, field);
            if (old is not null) _il.Emit(IlOp.Ldloc, old);
            return default;
        }

        /// <summary>A copy of the value on the stack in a temporary, when the increment's value is kept.</summary>
        private IlLocal? KeepOld()
        {
            if (!keep) return null;
            IlLocal old = _il.DeclareLocal(e._refs.Type(type));
            _il.Emit(IlOp.Dup);
            _il.Emit(IlOp.Stloc, old);
            return old;
        }

        private void AddOne()
        {
            _il.Emit(IlOp.Ldc_I4, 1);
            if (EmitTypeText.Is(type, Primitive.Int64)) _il.Emit(IlOp.Conv_I8);
            _il.Emit(IlOp.Add);
        }

        public Unit Visit(EnclosingParamPlace n) => throw Refused(n);

        public Unit Visit(ThisPlace n) => throw Refused(n);

        public Unit Visit(FieldPlace n) => throw Refused(n);

        public Unit Visit(ElementPlace n) => throw Refused(n);

        public Unit Visit(DerefPlace n) => throw Refused(n);

        public Unit Visit(ValuePlace n) => throw Refused(n);

        private static IlModelException Refused(EmitPlace place) => new($"an increment of a {place.GetType().Name}, which is no local, parameter or captured variable");
    }

    // ── the typed instructions ───────────────────────────────────────────────────────────────────────────────────────

    private void LoadIndirect(EmitType type) => Typed(IndirectOp(type, load: true), IlOp.Ldobj, type);

    private void StoreIndirect(EmitType type) => Typed(IndirectOp(type, load: false), IlOp.Stobj, type);

    private void LoadElement(EmitType type) => Typed(ElementOp(type, load: true), IlOp.Ldelem, type);

    /// <summary>Store the value on the stack into an element of <paramref name="type"/>, its array and its index under the value.</summary>
    public void StoreElement(EmitType type) => Typed(ElementOp(type, load: false), IlOp.Stelem, type);

    /// <summary>The typed form <paramref name="op"/> when the type has one, else <paramref name="generic"/> with the type as its operand.</summary>
    private void Typed(IlOp? op, IlOp generic, EmitType type)
    {
        if (op is { } typed) _il.Emit(typed);
        else _il.Emit(generic, _refs.Type(type));
    }

    /// <summary>The typed <c>ldind.*</c>/<c>stind.*</c> for a primitive or a reference (ECMA-335 III.3.42, III.3.62); null for a struct, which takes <c>ldobj</c>/<c>stobj</c>.</summary>
    private IlOp? IndirectOp(EmitType type, bool load) => WidthOf(type) is { } width ? load ? s_indirect[(int)width].Load : s_indirect[(int)width].Store : null;

    /// <summary>The typed <c>ldelem.*</c>/<c>stelem.*</c> (ECMA-335 III.4.7, III.4.26); null for a struct, which takes <c>ldelem</c>/<c>stelem</c> with its type.</summary>
    private IlOp? ElementOp(EmitType type, bool load) => WidthOf(type) is { } width ? load ? s_element[(int)width].Load : s_element[(int)width].Store : null;

    /// <summary>The width class a typed indirect or element instruction names for a value of a type (ECMA-335 III.1.1.1: a value narrower than 4 bytes loads sign- or
    /// zero-extended by its signedness, and stores truncated, so signed and unsigned share one store); null for a struct.</summary>
    private enum Width { I1, U1, I2, U2, I4, U4, I8, R4, R8, Ref }

    /// <summary>The width class of <paramref name="type"/>: a primitive's own (<c>bool</c> is an unsigned byte, <c>char</c> an unsigned 2-byte value, and an 8-byte integer has one
    /// form for both signs), <see cref="Width.Ref"/> for any reference, null for a struct.</summary>
    private Width? WidthOf(EmitType type) => type is PrimitiveType p ? p.Kind switch
    {
        Primitive.Boolean or Primitive.Byte => Width.U1,
        Primitive.SByte => Width.I1,
        Primitive.Int16 => Width.I2,
        Primitive.UInt16 or Primitive.Char => Width.U2,
        Primitive.Int32 => Width.I4,
        Primitive.UInt32 => Width.U4,
        Primitive.Int64 or Primitive.UInt64 => Width.I8,
        Primitive.Single => Width.R4,
        Primitive.Double => Width.R8,
        Primitive.String or Primitive.Object => Width.Ref,
        _ => null,
    } : _refs.Type(type).IsValueType ? null : Width.Ref;

    /// <summary>The <c>ldind.*</c> and <c>stind.*</c> of each width class, in <see cref="Width"/> order.</summary>
    private static readonly (IlOp Load, IlOp Store)[] s_indirect =
    [
        (IlOp.Ldind_I1, IlOp.Stind_I1), (IlOp.Ldind_U1, IlOp.Stind_I1), (IlOp.Ldind_I2, IlOp.Stind_I2), (IlOp.Ldind_U2, IlOp.Stind_I2), (IlOp.Ldind_I4, IlOp.Stind_I4),
        (IlOp.Ldind_U4, IlOp.Stind_I4), (IlOp.Ldind_I8, IlOp.Stind_I8), (IlOp.Ldind_R4, IlOp.Stind_R4), (IlOp.Ldind_R8, IlOp.Stind_R8), (IlOp.Ldind_Ref, IlOp.Stind_Ref),
    ];

    /// <summary>The <c>ldelem.*</c> and <c>stelem.*</c> of each width class, in <see cref="Width"/> order.</summary>
    private static readonly (IlOp Load, IlOp Store)[] s_element =
    [
        (IlOp.Ldelem_I1, IlOp.Stelem_I1), (IlOp.Ldelem_U1, IlOp.Stelem_I1), (IlOp.Ldelem_I2, IlOp.Stelem_I2), (IlOp.Ldelem_U2, IlOp.Stelem_I2), (IlOp.Ldelem_I4, IlOp.Stelem_I4),
        (IlOp.Ldelem_U4, IlOp.Stelem_I4), (IlOp.Ldelem_I8, IlOp.Stelem_I8), (IlOp.Ldelem_R4, IlOp.Stelem_R4), (IlOp.Ldelem_R8, IlOp.Stelem_R8), (IlOp.Ldelem_Ref, IlOp.Stelem_Ref),
    ];
}
