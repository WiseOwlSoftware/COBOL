// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The layout arguments of a VARIABLE-LENGTH group's runtime helpers, as emit-tree nodes: the OCCURS DEPENDING tail (<c>OdoTail</c>), a layout's integers, and the
/// window shapes of the elements of a dynamic-capacity table of variable-length elements (<c>CellGroupShape</c>). The record struct's generated members
/// (<c>GroupImageCodec</c>), a published host record (<c>PublishedRecordEmitter</c>) and a storage cell's group window (<c>PlaceTree</c>) state them here, once.</summary>
internal static class CellLayoutNodes
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    /// <summary>The tail as the runtime states it: <c>new OdoTail(elem, max, comps, lead, positionsPerCharacter, trailing)</c>, or <c>default</c> for a group that holds none
    /// (<see cref="OdoTail.Present"/> false).</summary>
    public static EmitExpr OdoTail(EmitBuilder b, OdoTail odo) => odo.Max <= 0
        ? b.Default(RuntimeRefs.Types.OdoTail)
        : b.New(RuntimeRefs.OdoTail.New, I(b, odo.Elem), I(b, odo.Max), I(b, odo.Comps), I(b, odo.Lead), I(b, odo.PositionsPerCharacter), I(b, odo.Trailing));

    /// <summary>A layout argument a helper takes as a read-only span of integers: a collection of constants (constant data, no allocation at the call).</summary>
    public static EmitExpr Span(EmitBuilder b, IEnumerable<int> values) => b.SpanInit(Int, [.. values.Select(v => I(b, v))]);

    /// <summary>The element shapes of the components of a group (<c>CellGroupShape?[]</c>), or the null array when no component is a table of variable-length elements.</summary>
    public static EmitExpr Shapes(EmitBuilder b, IReadOnlyList<CellGroupShape?>? shapes) =>
        shapes is null || shapes.All(s => s is null) ? b.Constant(new ArrayType(RuntimeRefs.Types.CellGroupShape), null)
        : b.ArrayInit(RuntimeRefs.Types.CellGroupShape, [.. shapes.Select(s => Shape(b, s))]);

    /// <summary>Whether <paramref name="shapes"/> holds an element shape (<see cref="Shapes"/> is the null array otherwise).</summary>
    public static bool AnyShape(IReadOnlyList<CellGroupShape?>? shapes) => shapes is not null && shapes.Any(s => s is not null);

    private static EmitExpr Shape(EmitBuilder b, CellGroupShape? s) => s is null ? b.Constant(RuntimeRefs.Types.CellGroupShape, null)
        : b.New(RuntimeRefs.CellGroupShape.New, I(b, s.Width), Ints(b, s.DynFixedAt), Ints(b, s.DynTable), Ints(b, s.DynMax), Ints(b, s.DynLayout), Shapes(b, s.Elems));

    /// <summary>An <c>int[]</c> of constants: a collection expression <c>[]</c> of none is <c>Array.Empty&lt;int&gt;()</c>, as C# compiles it.</summary>
    private static EmitExpr Ints(EmitBuilder b, int[] values) => values.Length == 0
        ? b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [Int]), null)
        : b.ArrayInit(Int, [.. values.Select(v => I(b, v))]);

    private static EmitExpr I(EmitBuilder b, int value) => b.Constant(Int, value);
}
