// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>One pattern tested against the value of <paramref name="type"/> that <paramref name="subject"/> holds: an arm per pattern kind, each falling through on a match and
/// jumping to <paramref name="fail"/> on a mismatch (<see cref="IlExprEmitter"/> makes one per pattern test and per switch-expression arm).</summary>
internal sealed class IlPatternTest(IlBodyFrame frame, IlExprEmitter expressions, IlLocal subject, EmitType type, IlLabel fail) : IEmitPatternVisitor<Unit>
{
    private readonly IlBodyBuilder _il = frame.Il;

    /// <summary>A constant: <c>null</c> of a reference is the null test, of a <c>Nullable&lt;T&gt;</c> its <c>HasValue</c>; a string is equal by <c>string.op_Equality</c>, as C#
    /// compares one; a primitive by <c>ceq</c>, except a float NaN, which C# tests as the value unequal to itself (a constant pattern of NaN matches NaN, ECMA-334 11).</summary>
    public Unit Visit(ConstantPattern n)
    {
        object? value = n.Value.Value;
        if (value is null)
        {
            if (EmitBodyChecker.NullableValue(type) is { } held) HasValue(held, IlOp.Brtrue);
            else if (!frame.IsValueType(type))
            {
                _il.Emit(IlOp.Ldloc, subject);
                _il.Branch(IlOp.Brtrue, fail);
            }
            else throw new IlModelException($"a null constant pattern over the value type {EmitTypeText.Format(type)}");
            return default;
        }
        if (value is double.NaN or float.NaN)
        {
            _il.Emit(IlOp.Ldloc, subject);
            _il.Emit(IlOp.Ldloc, subject);
            _il.Emit(IlOp.Ceq);
            _il.Branch(IlOp.Brtrue, fail);
            return default;
        }
        if (EmitTypeText.Is(type, Primitive.String))
        {
            _il.Emit(IlOp.Ldloc, subject);
            expressions.Push(n.Value);
            expressions.StringEquality();
            _il.Branch(IlOp.Brfalse, fail);
            return default;
        }
        Compare(BinaryOp.Equal, n.Value, "a constant pattern");
        return default;
    }

    /// <summary>A relational bound: the primitive comparison <c>subject op bound</c>, false when either is NaN (ECMA-335 III.1.5's table, as <see cref="Binary"/> compares).</summary>
    public Unit Visit(RelationalPattern n)
    {
        Compare(n.Op, n.Bound, "a relational pattern");
        return default;
    }

    /// <summary>The subject compared with <paramref name="operand"/> by <paramref name="op"/>; a mismatch jumps to the failure.</summary>
    private void Compare(BinaryOp op, Constant operand, string what)
    {
        if (type is not PrimitiveType { Kind: var kind } || (EmitOperators.Promoted(kind) is null && kind != Primitive.Boolean))
            throw new IlModelException($"{what} over a subject of type {EmitTypeText.Format(type)}, which no CLI comparison instruction compares");
        _il.Emit(IlOp.Ldloc, subject);
        expressions.Push(operand);
        expressions.Operator(op, type, @checked: false);
        _il.Branch(IlOp.Brfalse, fail);
    }

    /// <summary>Both: the left, then the right, each failing to the same place.</summary>
    public Unit Visit(AndPattern n)
    {
        n.Left.Accept(this);
        n.Right.Accept(this);
        return default;
    }

    /// <summary>Either, tried left to right: the left's failure tries the right; the left's match skips it.</summary>
    public Unit Visit(OrPattern n)
    {
        IlLabel matched = _il.DefineLabel(), right = _il.DefineLabel();
        n.Left.Accept(new IlPatternTest(frame, expressions, subject, type, right));
        _il.Branch(IlOp.Br, matched);
        _il.MarkLabel(right);
        n.Right.Accept(this);
        _il.MarkLabel(matched);
        return default;
    }

    /// <summary>A type: <c>isinst</c>, null (no match) for a null subject or one of another type (rule B13).</summary>
    public Unit Visit(TypePattern n)
    {
        _il.Emit(IlOp.Ldloc, subject);
        _il.Emit(IlOp.Isinst, frame.Refs.Type(n.Tested));
        _il.Branch(IlOp.Brfalse, fail);
        return default;
    }

    /// <summary><c>{ }</c>: the subject is not null (a reference by its value, a <c>Nullable&lt;T&gt;</c> by <c>HasValue</c>; any other value is never null).</summary>
    public Unit Visit(PropertyPattern n)
    {
        if (EmitBodyChecker.NullableValue(type) is { } held)
        {
            HasValue(held, IlOp.Brfalse);
            return default;
        }
        if (!frame.IsValueType(type))
        {
            _il.Emit(IlOp.Ldloc, subject);
            _il.Branch(IlOp.Brfalse, fail);
        }
        return default;
    }

    /// <summary>A var pattern stands only as the whole pattern of a designated test (rule B16), which <see cref="IlExprEmitter.Visit(IsPattern)"/> stores.</summary>
    public Unit Visit(VarPattern n) => throw new IlModelException("a var pattern stands other than as the whole pattern of a designated pattern test (rule B16)");

    /// <summary>The <c>Nullable&lt;T&gt;</c> subject's <c>HasValue</c>, by its address, then <paramref name="jump"/> to the failure.</summary>
    private void HasValue(EmitType held, IlOp jump)
    {
        _il.Emit(IlOp.Ldloca, subject);
        _il.Emit(IlOp.Call, frame.Refs.Method(RuntimeRefs.Nullable_1.get_HasValue.On(held)));
        _il.Branch(jump, fail);
    }
}
