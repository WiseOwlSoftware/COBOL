// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>A body whose evaluation stack is ill-typed (code <see cref="Code"/>): an instruction meets operands of a verification type its rule does
/// not accept (ECMA-335 III.1.5 Tables 2 to 8, III.1.8.1.2.3), or two paths join with stacks of different types (III.1.7.5). The IL emitter reports it as a back-end error,
/// with the method and the instruction, instead of a program that fails when the runtime JIT-compiles it.</summary>
public sealed class IlStackTypeException(string message) : InvalidOperationException(message)
{
    /// <summary>The back end's code for an ill-typed body.</summary>
    public const string Code = "CIL0002";
}

/// <summary>The verification type of an evaluation-stack slot (ECMA-335 III.1.1, III.1.8.1.2.1): the intermediate type a value has on the stack, which is all an operand rule
/// reads. <see cref="StackKind.Unknown"/> is what this model does not track (a generic parameter, an instruction it does not type), and it agrees with every other kind.</summary>
internal enum StackKind : byte
{
    Unknown,
    Int32,
    Int64,
    NativeInt,
    Float,
    ObjectRef,
    ManagedPointer,
    ValueType,
}

/// <summary>One slot: its <see cref="StackKind"/>, and for a value type the type itself.</summary>
internal readonly record struct StackSlot(StackKind Kind, IlType? Type = null)
{
    public static readonly StackSlot Unknown = new(StackKind.Unknown);
    public static readonly StackSlot Int32 = new(StackKind.Int32);
    public static readonly StackSlot Int64 = new(StackKind.Int64);
    public static readonly StackSlot NativeInt = new(StackKind.NativeInt);
    public static readonly StackSlot Float = new(StackKind.Float);
    public static readonly StackSlot ObjectRef = new(StackKind.ObjectRef);
    public static readonly StackSlot ManagedPointer = new(StackKind.ManagedPointer);

    public override string ToString() => Kind == StackKind.ValueType ? $"valuetype {Type}" : Kind.ToString();
}

/// <summary>
/// The stack-type rules of the body builder (a broken one is <see cref="IlStackTypeException"/>, CIL0002): what each instruction pops and pushes, by verification type, for the
/// walk of control flow <see cref="IlBodyBuilder.Build"/> makes. It checks the rules that catch a printer's mistakes (ECMA-335 III.1.5): a binary numeric operation's operands
/// (Table 2), a comparison's and a conditional branch's (Table 4), a shift's (Table 6), a conversion's operand (Table 8), and what is stored to a local, an argument, a
/// field or through a pointer, passed to a parameter or returned (III.1.8.1.2.3, assignment compatibility, read at the stack's granularity: <c>bool</c>, <c>char</c> and every
/// integer of four bytes or fewer are <c>int32</c>). A value type is compatible with <c>int32</c> and <c>int64</c>, because the seam does not say which named value types are
/// enums. It is a model of the verifier's type rules, not the verifier: ILVerify still verifies every written image in the tests.
/// </summary>
internal static class IlStackTypes
{
    /// <summary>The stack type of a value of <paramref name="type"/> (ECMA-335 III.1.1.1).</summary>
    public static StackSlot Of(IlType type) => type switch
    {
        IlPrimitiveType p => p.Kind switch
        {
            IlPrimitive.Boolean or IlPrimitive.Char or IlPrimitive.SByte or IlPrimitive.Byte or IlPrimitive.Int16 or IlPrimitive.UInt16 or IlPrimitive.Int32
                or IlPrimitive.UInt32 => StackSlot.Int32,
            IlPrimitive.Int64 or IlPrimitive.UInt64 => StackSlot.Int64,
            IlPrimitive.IntPtr or IlPrimitive.UIntPtr => StackSlot.NativeInt,
            IlPrimitive.Single or IlPrimitive.Double => StackSlot.Float,
            IlPrimitive.String or IlPrimitive.Object => StackSlot.ObjectRef,
            _ => StackSlot.Unknown,
        },
        IlModifiedType m => Of(m.Element),
        IlByRefType => StackSlot.ManagedPointer,
        IlArrayType => StackSlot.ObjectRef,
        IlGenericParameterType => StackSlot.Unknown,
        _ => type.IsValueType ? new StackSlot(StackKind.ValueType, type) : StackSlot.ObjectRef,
    };

    /// <summary>Whether a value of stack type <paramref name="value"/> may be stored where <paramref name="target"/> is expected.</summary>
    public static bool Assignable(StackSlot value, StackSlot target) => (value.Kind, target.Kind) switch
    {
        (StackKind.Unknown, _) or (_, StackKind.Unknown) => true,
        // native int and int32 interconvert implicitly on store (III.1.6: an int32 is widened, a native int truncated)
        (StackKind.Int32 or StackKind.NativeInt, StackKind.Int32 or StackKind.NativeInt) => true,
        // an enum is a named value type on one side and its underlying integer on the other (the seam names no enum as one)
        (StackKind.ValueType, StackKind.Int32 or StackKind.Int64) or (StackKind.Int32 or StackKind.Int64, StackKind.ValueType) => true,
        (StackKind.ValueType, StackKind.ValueType) => SameType(value.Type!, target.Type!),
        // a managed pointer and a native int stored as each other (a pinned local, an address converted with conv.u) are valid if unverifiable (III.1.8.1.2.3 note),
        // as the C# compiler's fixed statement writes them
        (StackKind.ManagedPointer, StackKind.NativeInt) or (StackKind.NativeInt, StackKind.ManagedPointer) => true,
        var (v, t) => v == t,
    };

    /// <summary>Whether two paths may join with these stack types in one slot (III.1.7.5): either is unknown, both are of one kind (and, for value types, one
    /// type), or each is assignable to the other.</summary>
    public static bool Merges(StackSlot a, StackSlot b) =>
        a.Kind == StackKind.Unknown || b.Kind == StackKind.Unknown || (a.Kind == b.Kind && (a.Kind != StackKind.ValueType || SameType(a.Type!, b.Type!)))
        || Assignable(a, b) && Assignable(b, a);

    /// <summary>Whether two types are one: the same text, or generic instances of one definition whose arguments agree where both are named. A member signature of a generic type states
    /// its own parameters open (<c>ReadOnlySpan&lt;!0&gt;</c> of <c>op_Implicit</c>); the declaring instance's arguments close them, which the stack model does not track (the open
    /// parameter stands for any type, as <see cref="Of"/> treats a bare one).</summary>
    private static bool SameType(IlType a, IlType b) =>
        ReferenceEquals(a, b) || a.ToString() == b.ToString()
        || a is IlGenericInstanceType x && b is IlGenericInstanceType y && x.Definition.ToString() == y.Definition.ToString() && x.Arguments.Length == y.Arguments.Length
            && x.Arguments.Zip(y.Arguments, static (l, r) => l is IlGenericParameterType || r is IlGenericParameterType || SameType(l, r)).All(static same => same);

    /// <summary>The result of a binary numeric operation (Table 2), or null when the operands are not ones it accepts. <paramref name="pointerArithmetic"/> admits the
    /// managed-pointer rows of <c>add</c> and <c>sub</c> (and of <c>add.ovf.un</c> and <c>sub.ovf.un</c>).</summary>
    public static StackSlot? Binary(StackSlot a, StackSlot b, bool pointerArithmetic)
    {
        if (a.Kind == StackKind.Unknown || b.Kind == StackKind.Unknown) return StackSlot.Unknown;
        return (a.Kind, b.Kind) switch
        {
            (StackKind.Int32, StackKind.Int32) => StackSlot.Int32,
            (StackKind.Int64, StackKind.Int64) => StackSlot.Int64,
            (StackKind.Int32 or StackKind.NativeInt, StackKind.Int32 or StackKind.NativeInt) => StackSlot.NativeInt,
            (StackKind.Float, StackKind.Float) => StackSlot.Float,
            (StackKind.ManagedPointer, StackKind.Int32 or StackKind.NativeInt) when pointerArithmetic => StackSlot.ManagedPointer,
            (StackKind.Int32 or StackKind.NativeInt, StackKind.ManagedPointer) when pointerArithmetic => StackSlot.ManagedPointer,
            (StackKind.ManagedPointer, StackKind.ManagedPointer) when pointerArithmetic => StackSlot.NativeInt,
            // an enum's value meets an integer (the seam names no enum as one)
            (StackKind.ValueType, StackKind.Int32) or (StackKind.Int32, StackKind.ValueType) => StackSlot.Int32,
            (StackKind.ValueType, StackKind.Int64) or (StackKind.Int64, StackKind.ValueType) => StackSlot.Int64,
            _ => null,
        };
    }

    /// <summary>Whether two operands may be compared (Table 4). <paramref name="equality"/> is true for <c>ceq</c>, <c>beq</c>, <c>bne.un</c> and <c>cgt.un</c>,
    /// the only instructions here that may compare two object references.</summary>
    public static bool Comparable(StackSlot a, StackSlot b, bool equality) => (a.Kind, b.Kind) switch
    {
        (StackKind.Unknown, _) or (_, StackKind.Unknown) => true,
        (StackKind.ObjectRef, StackKind.ObjectRef) => equality,
        (StackKind.ManagedPointer, StackKind.ManagedPointer) => true,
        (StackKind.ValueType, _) or (_, StackKind.ValueType) => Binary(a, b, false) is not null,
        _ => Binary(a, b, false) is not null,
    };

    /// <summary>Whether <paramref name="slot"/> is a numeric operand a conversion takes (Table 8; a managed pointer too, which <c>conv.i</c> and <c>conv.u</c> take).</summary>
    public static bool Numeric(StackSlot slot) =>
        slot.Kind is StackKind.Unknown or StackKind.Int32 or StackKind.Int64 or StackKind.NativeInt or StackKind.Float or StackKind.ManagedPointer or StackKind.ValueType;

    /// <summary>Whether <paramref name="slot"/> is an integer (the shift amount, an array index, a <c>switch</c> value).</summary>
    public static bool Integer(StackSlot slot) => slot.Kind is StackKind.Unknown or StackKind.Int32 or StackKind.NativeInt or StackKind.ValueType;

    /// <summary>Whether <paramref name="slot"/> is what <c>brtrue</c> and <c>brfalse</c> test (III.3.17, III.3.18): an integer, a reference or a pointer.</summary>
    public static bool Testable(StackSlot slot) => slot.Kind is not StackKind.Float;

    /// <summary>The stack slots of a method's parameters as the walk reads them: <c>this</c> first in an instance method, a managed pointer for a value type's.</summary>
    public static ImmutableArray<StackSlot> Arguments(IlMethodSignature signature, IlType? declaringType)
    {
        var slots = ImmutableArray.CreateBuilder<StackSlot>(signature.Parameters.Length + (signature.HasThis ? 1 : 0));
        if (signature.HasThis)
            slots.Add(declaringType is { IsValueType: true } ? StackSlot.ManagedPointer : declaringType is null ? StackSlot.Unknown : StackSlot.ObjectRef);
        foreach (IlType parameter in signature.Parameters) slots.Add(Of(parameter));
        return slots.MoveToImmutable();
    }
}
