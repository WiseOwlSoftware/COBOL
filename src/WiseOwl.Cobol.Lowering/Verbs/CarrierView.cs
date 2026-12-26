// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>⛔ THE ONE VIEW OVER STORAGE THAT CROSSES AS A CARRIER (ISO §2023:14.2.3 GR8: "the activated runtime element operates as if the formal parameter occupies the same storage
/// area as the argument"), on both sides of every activation: <c>ManagedPointer&lt;T&gt;.OverField(() =&gt; value, __v =&gt; { store })</c>, or
/// <c>OverStorage(() =&gt; value, (__v, __r) =&gt; { store })</c> where the store overlays a variable-length argument's storage and so takes the receiving references the activated
/// element made (§2023:8.5.1.9.3). Both lambdas read the activation's identified storage through its closure environment.</summary>
internal static class CarrierView
{
    /// <summary>The value a view of <paramref name="carrier"/> stores (its setter's <c>__v</c>) and the receiving references made through it (its <c>__r</c>, read only by a view
    /// over storage): what the store given to <see cref="Over"/> reads.</summary>
    public static (EmitExpr Written, EmitExpr Received) Parameters(EmitBuilder b, EmitType carrier) =>
        (b.Load(b.ParamAt(0, "__v", ParameterType(carrier).Type)), b.Load(b.ParamAt(1, "__r", RuntimeRefs.Types.ReceivingReferences)));

    /// <summary>The view of <paramref name="value"/> whose <paramref name="store"/> reads <see cref="Parameters"/>, over storage when <paramref name="overStorage"/>.</summary>
    public static EmitExpr Over(EmitBuilder b, EmitType carrier, EmitExpr value, EmitStmt store, bool overStorage = false)
    {
        var (parameterType, nullability) = ParameterType(carrier);
        var getter = Getter(b, carrier, value);
        var v = b.Stamp(new ParameterDecl("__v", parameterType, nullability, null));
        if (overStorage)
        {
            // OverStorage's store is an Action<T, ReceivingReferences?>: the receiving references are declared as the delegate annotates them (rule D10)
            var r = b.Stamp(new ParameterDecl("__r", RuntimeRefs.Types.ReceivingReferences, Nullability.Nullable, null));
            var setter = b.Lambda(null, [v, r], b.Block(store), new GenericInstance(RuntimeRefs.Types.Action_2, [carrier, RuntimeRefs.Types.ReceivingReferences]), isStatic: false);
            return b.Call(RuntimeRefs.ManagedPointer_1.OverStorage.On(carrier), null, getter, setter);
        }
        return b.Call(RuntimeRefs.ManagedPointer_1.OverField.On(carrier), null, getter, b.Lambda(null, [v], b.Block(store), Setter(carrier), isStatic: false));
    }

    /// <summary>A view of <paramref name="value"/> that stores nothing: <c>OverField(() =&gt; value, static _ =&gt; { })</c>.</summary>
    public static EmitExpr ReadOnly(EmitBuilder b, EmitType carrier, EmitExpr value)
    {
        var ignored = b.Stamp(new ParameterDecl("_", carrier, Nullability.Oblivious, null));
        return b.Call(RuntimeRefs.ManagedPointer_1.OverField.On(carrier), null, Getter(b, carrier, value), b.Lambda(null, [ignored], b.Block(), Setter(carrier), isStatic: true));
    }

    /// <summary>The type and nullability <c>__v</c> is declared with: a nullable reference type's annotation is the declaration's (rule D10).</summary>
    private static (EmitType Type, Nullability Nullability) ParameterType(EmitType carrier) =>
        carrier is NullableType { Inner: var inner and not PrimitiveType } ? (inner, Nullability.Nullable) : (carrier, Nullability.Oblivious);

    private static Lambda Getter(EmitBuilder b, EmitType carrier, EmitExpr value) =>
        b.Lambda(null, [], b.Block(b.Return(value)), new GenericInstance(RuntimeRefs.Types.Func_1, [carrier]), isStatic: false);

    private static EmitType Setter(EmitType carrier) => new GenericInstance(RuntimeRefs.Types.Action_1, [carrier]);
}
