// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>The members one published record declares, by identity: the record emitter declares them and the host entry's <c>Call</c> calls them, so the two name one
/// signature (the declaration checker holds a call to the declaration). The types the surface is made of are here too, and the emitter's bodies read them.</summary>
/// <param name="Self">The published record, or a record nested in one.</param>
internal sealed record PublishedRecordMethods(ModuleType Self)
{
    internal static readonly PrimitiveType Str = new(Primitive.String), Int = new(Primitive.Int32), Bool = new(Primitive.Boolean), VoidT = new(Primitive.Void);
    internal static readonly ArrayType CharArray = new(new PrimitiveType(Primitive.Char));
    internal static readonly EmitType Cell = RuntimeRefs.Types.StorageCell, VarGroup = RuntimeRefs.Types.CobolVarGroup;
    /// <summary><c>VarComponent[]</c>: a carrier's one list of components, each its content and, for a table of variable-length elements, its
    /// occurrences' carriers.</summary>
    internal static readonly ArrayType Components = new(RuntimeRefs.Types.VarComponent);
    internal static readonly ByRefType FormatErrorRef = new(RuntimeRefs.Types.FormatException, EmitRefKind.Ref);
    /// <summary><c>Func&lt;StorageCell&gt;</c>: a description's fresh-cell factory (<see cref="DataEmitter.FreshArea"/>).</summary>
    internal static readonly EmitType CellFactory = new GenericInstance(RuntimeRefs.Types.Func_1, [RuntimeRefs.Types.StorageCell]);

    public CtorRef New => new(Self, []);
    public MethodRef Land => new(Self, "__Land", [Str, Str], Str, false, 0, MethodRole.Ordinary, [new ParameterDefault(1, "__path", "")], false);
    public MethodRef Put => new(Self, "__Put", [CharArray, Int, Str, Str], VoidT, false, 0);
    public MethodRef PutSlots(bool variable) => new(Self, "__PutSlots", variable ? [Cell, Int, Int] : [Cell, Int], VoidT, false, 0);
    public MethodRef TryGet => new(Self, "__TryGet", [Str, Cell, Int, Str, FormatErrorRef, new ByRefType(Self, EmitRefKind.Out)], Bool, true, 0);
    public MethodRef TryGetCarrier => new(Self, "__TryGet", [VarGroup, Cell, Str, FormatErrorRef, new ByRefType(Self, EmitRefKind.Out)], Bool, true, 0);
    public MethodRef TryGetDyn => new(Self, "__TryGetDyn", [VarGroup, Cell, Int, Str, FormatErrorRef, new ByRefType(Self, EmitRefKind.Ref)], Bool, true, 0);
    public MethodRef PutDyn => new(Self, "__PutDyn", [Components, Int, Str, Str], VoidT, false, 0);
    public MethodRef Var => new(Self, "__Var", [Str, Str], VarGroup, false, 0, MethodRole.Ordinary, [new ParameterDefault(1, "__path", "")], false);
    public MethodRef Area(bool variable) => new(Self, "__Area", variable ? [Str, CellFactory] : [Str], Cell, false, 0);
    public MethodRef TryGetArea => new(Self, "__TryGetArea", [Cell, Str, FormatErrorRef, new ByRefType(Self, EmitRefKind.Out)], Bool, true, 0);
    public MethodRef Getter(string property, EmitType type) => new(Self, "get_" + property, [], type, false, 0, MethodRole.Getter, [], false);
    public MethodRef Setter(string property, EmitType type) => new(Self, "set_" + property, [type], VoidT, false, 0, MethodRole.Setter, [], false);
    public FieldRef Image => new(Self, "__image", Str, false);
    public FieldRef Carrier => new(Self, "__var", VarGroup, false);
}
