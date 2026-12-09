// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE ONE PLACE A <see cref="Carrier"/> BECOMES THE TREE'S <see cref="EmitType"/> (kb/Work PB6869, PB6849 finding F7; DESIGN-emit-tree.md section 4). The binder decides which storage type an
/// item's value is held in; this is its meaning in the tree, and every converted family reads a carrier's type from here, never from a printer's spelling. The C# printer spells
/// the result (<c>CSharpTypeText</c>); <c>CSharpTypes.EmitType</c> is the text twin the unconverted emitters still use, and <c>StorageEmitTypesTests</c> holds the two to each other for
/// every carrier kind, so a kind added to one and not the other is red. The twin is deleted with the last unconverted emitter.
/// </summary>
internal static class CarrierTypes
{
    /// <summary>The tree type of <paramref name="carrier"/>'s value. An object reference is the class it names (its NULL initial state, §2023:13.18.63, is the
    /// declaration's nullability, which no type carries).</summary>
    public static EmitType Of(Carrier carrier) => carrier.Kind switch
    {
        CarrierKind.Int64 => new PrimitiveType(Primitive.Int64),
        CarrierKind.Int128 => new PrimitiveType(Primitive.Int128),
        CarrierKind.UInt64 => new PrimitiveType(Primitive.UInt64),
        CarrierKind.UInt128 => new PrimitiveType(Primitive.UInt128),
        CarrierKind.Double => new PrimitiveType(Primitive.Double),
        CarrierKind.Single => new PrimitiveType(Primitive.Single),
        CarrierKind.Decimal => new PrimitiveType(Primitive.Decimal),
        CarrierKind.String => new PrimitiveType(Primitive.String),
        // the universal object reference is the runtime root every class derives from (D-U1), never a type of the module
        CarrierKind.ObjectReference => ObjectReferenceType(carrier.Class),
        CarrierKind.Pointer => RuntimeRefs.Types.ManagedPointer,
        CarrierKind.ProgramPointer => RuntimeRefs.Types.ProgramPointer,
        CarrierKind.FunctionPointer => RuntimeRefs.Types.FunctionPointer,
        CarrierKind.MessageTag => RuntimeRefs.Types.MessageTag,
        CarrierKind.Unstored => new PrimitiveType(Primitive.Object),
        // None is no carrier: it was read before the binder decided the item's storage type. A kind cast in from outside the enum has no type either.
        CarrierKind.None => throw new InvalidOperationException("default(Carrier) is not a carrier: it was read before the binder decided the item's storage type"),
        _ => throw new ArgumentOutOfRangeException(nameof(carrier), carrier.Kind, "a carrier kind with no emit type"),
    };

    /// <summary>The type of a reference to <paramref name="cls"/>: the runtime's own type for the universal reference (D-U1) and for the standard class BASE and its factory
    /// (§2023:16.1; kb/Work PB6947), which the module never declares, and a <see cref="ModuleType"/> for every class the group declares (an imported class's assembly rides
    /// with its first converted OO family, PB6947's residue).</summary>
    private static EmitType ObjectReferenceType(ClassRef cls) =>
        cls.TypeName == ObjectRefDescriptor.UniversalClrName ? RuntimeRefs.Types.CobolObject
        : cls.Standard ? StandardClassType(cls.TypeName)
        : new ModuleType(cls.TypeName);

    private static EmitType StandardClassType(string typeName) =>
        typeName == OoStandardClasses.BaseName ? RuntimeRefs.Types.BASE
        : typeName == OoStandardClasses.BaseFactoryClrName ? RuntimeRefs.Types.__FACTORY_BASE
        : throw new InvalidOperationException($"the standard class's reference is typed '{typeName}', which is neither BASE nor its factory");
}

/// <summary>⛔ THE TREE TYPE OF A <see cref="StorageType"/> (kb/Work PB6869): a scalar by its carrier (<see cref="CarrierTypes"/>), a record struct by the name the data division declares it
/// under, a table by its element, a cell and a carrier pointer by the runtime's own types.</summary>
internal static class StorageTypes
{
    /// <summary>The tree type of one element of <paramref name="item"/> (a table's element, or the item itself): a group is the record struct it declares, an elementary item its carrier's type. The node twin of
    /// <c>CSharpTypes.EmitElementType</c>.</summary>
    public static EmitType ElementTreeType(this DataItem item) =>
        item.IsGroup ? new ModuleType(item.StructName)
        : item.Carrier.Kind is CarrierKind.ObjectReference ? new NullableType(CarrierTypes.Of(item.Carrier))   // an object reference is held as possibly null (§2023:13.18.63: its initial state is NULL), as a type argument too
        : CarrierTypes.Of(item.Carrier);

    /// <summary>The tree type of <paramref name="item"/>'s field (kb/Work PB6939): a DYNAMIC table is a <c>CobolDynTable&lt;T&gt;</c> of its element, a fixed OCCURS table an array of it,
    /// any other item its element type (<see cref="ElementTreeType"/>). The node twin of <c>CSharpTypes.EmitFieldType</c>.</summary>
    public static EmitType FieldTreeType(this DataItem item) =>
        item.IsDynamicTable ? new GenericInstance(RuntimeRefs.Types.CobolDynTable_1, [item.ElementTreeType()])
        : item.Occurs is not null ? new ArrayType(item.ElementTreeType())
        : item.ElementTreeType();

    /// <summary>The tree type of <paramref name="storage"/>.</summary>
    public static EmitType Of(StorageType storage) => storage switch
    {
        StorageType.Scalar s => CarrierTypes.Of(s.Carrier),
        StorageType.Record r => new ModuleType(r.StructName),
        StorageType.Array a => new ArrayType(Of(a.Element)),
        StorageType.DynTable d => new GenericInstance(RuntimeRefs.Types.CobolDynTable_1, [Of(d.Element)]),
        StorageType.Cell => RuntimeRefs.Types.StorageCell,
        StorageType.CarrierPointer p => new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [Of(p.Value)]),
    };
}
