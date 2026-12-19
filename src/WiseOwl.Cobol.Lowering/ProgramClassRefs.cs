// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// THE REFERENCES INTO A PROGRAM CLASS that its dispatcher, its debug runner and its USE machinery all build nodes with (DESIGN-architecture-review §8.3 (18)): the one
/// statement of the <c>__Dispatch</c> signature (<see cref="DispatchMethod(ModuleType)"/>), whose segment-entry parameter <see cref="DispatchState"/> decides, the one
/// statement of its bounded call (<see cref="BoundedDispatch"/>), and the node shorthand for a member of the program class (<see cref="This"/>, <see cref="Field"/>,
/// <see cref="Param"/>, <see cref="Set"/>) with the primitive emit types they use. <see cref="UnitEmitters"/> builds it over the <see cref="DispatchState"/> it holds and
/// hands it to every emitter that calls the dispatcher, so none of them holds a reference to <see cref="DispatchEmitter"/>.
/// </summary>
internal sealed class ProgramClassRefs(DispatchState dispatchState)
{
    public static readonly PrimitiveType Int = new(Primitive.Int32);
    public static readonly PrimitiveType Bool = new(Primitive.Boolean);
    public static readonly PrimitiveType Void = new(Primitive.Void);
    public static readonly PrimitiveType Str = new(Primitive.String);

    /// <summary>The program class's <c>__Dispatch</c> by its declared signature (<see cref="DispatchEmitter.EmitDispatcher"/>): every dispatch method is declared
    /// <c>(int __startPc, int __exitPc, bool __direct = false[, bool __lastUsed = false])</c>, and a call that leaves the options out passes their defaults.</summary>
    public MethodRef DispatchMethod(ModuleType self) => DispatchMethod(self, dispatchState.SegmentEntry);

    /// <summary>The signature itself: <c>(int __startPc, int __exitPc, bool __direct = false[, bool __lastUsed = false])</c>, the last parameter present when an independent
    /// segment's state is kept (<paramref name="segmentEntry"/>, <see cref="DispatchState.SegmentEntry"/>, which reads it here for its own bounded calls).</summary>
    public static MethodRef DispatchMethod(ModuleType self, bool segmentEntry)
    {
        ImmutableArray<EmitType> parameters = segmentEntry ? [Int, Int, Bool, Bool] : [Int, Int, Bool];
        ImmutableArray<ParameterDefault> defaults = segmentEntry
            ? [new(DispatchState.DirectParamIndex, DispatchState.DirectParam, false), new(3, "__lastUsed", false)]
            : [new(DispatchState.DirectParamIndex, DispatchState.DirectParam, false)];
        return new MethodRef(self, "__Dispatch", parameters, Int, false, 0, MethodRole.Ordinary, defaults, false);
    }

    /// <summary>The call of the program's <c>__Dispatch</c> over [<paramref name="start"/>..<paramref name="end"/>] from a frame that does not test its result for the
    /// element's return: <c>__direct</c> (and <c>__lastUsed</c>) false.</summary>
    public EmitStmt BoundedDispatch(EmitBuilder b, ModuleType self, EmitExpr start, EmitExpr end)
    {
        var args = ImmutableArray.CreateBuilder<EmitExpr>();
        args.AddRange(start, end, b.Constant(Bool, false));
        if (dispatchState.SegmentEntry) args.Add(b.Constant(Bool, false));
        return b.Do(b.Call(DispatchMethod(self), This(b, self), args.ToImmutable()));
    }

    /// <summary><c>this</c> of the program class <paramref name="self"/>.</summary>
    public static EmitExpr This(EmitBuilder b, ModuleType self) => b.Load(b.ThisAt(self));

    /// <summary>A field of the program class <paramref name="self"/>: an instance field through <c>this</c>, a static one by its type.</summary>
    public static FieldPlace Field(EmitBuilder b, ModuleType self, string name, EmitType type, bool isStatic = false) =>
        b.FieldAt(isStatic ? null : This(b, self), new FieldRef(self, name, type, isStatic));

    /// <summary>A parameter of a member the program class declares.</summary>
    public static ParameterDecl Param(EmitBuilder b, string name, EmitType type, Constant? defaultValue = null, bool isParams = false) =>
        b.Stamp(new ParameterDecl(name, type, Nullability.Oblivious, defaultValue, isParams));

    /// <summary>The store of <paramref name="value"/> into <paramref name="place"/>, as a statement.</summary>
    public static EmitStmt Set(EmitBuilder b, EmitPlace place, EmitExpr value) => b.Do(b.Store(place, value));
}
