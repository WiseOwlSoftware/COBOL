// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The one place a <see cref="Carrier"/> becomes the tree's <see cref="EmitType"/>. The binder decides which storage type an
/// item's value is held in; this is its meaning in the tree, and tree-building code reads a carrier's type from here, never from a printer's spelling. The C# printer spells
/// the result (<c>CSharpTypeText</c>), and <c>PlaceTreeTests</c> holds its spelling of every carrier kind to <see cref="Carrier.KeyText"/> (an object
/// reference's to its class), so a kind added to one and not the other fails that test.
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
        CarrierKind.CharactersInPlace => RuntimeRefs.Types.ExaminedText,
        CarrierKind.ObjectReference => OfClass(carrier.Class),
        CarrierKind.Pointer => RuntimeRefs.Types.ManagedPointer,
        CarrierKind.ProgramPointer => RuntimeRefs.Types.ProgramPointer,
        CarrierKind.FunctionPointer => RuntimeRefs.Types.FunctionPointer,
        CarrierKind.MessageTag => RuntimeRefs.Types.MessageTag,
        CarrierKind.Unstored => new PrimitiveType(Primitive.Object),
        // None is no carrier: it was read before the binder decided the item's storage type. A kind cast in from outside the enum has no type either.
        CarrierKind.None => throw new InvalidOperationException("default(Carrier) is not a carrier: it was read before the binder decided the item's storage type"),
        _ => throw new ArgumentOutOfRangeException(nameof(carrier), carrier.Kind, "a carrier kind with no emit type"),
    };

    /// <summary>The tree type of the class or interface type <paramref name="name"/>: what a reference to it, a type test for it, a base list and a call on it all name. A type
    /// the runtime declares (<see cref="ModuleNamespace.Runtime"/>: the root every class derives from, and the standard classes' types, §2023:16.1, §2023:16.2) is the runtime's;
    /// one of another module is named in full; any other is a type of this module, a group's own class BASE among them.</summary>
    public static EmitType OfClass(ClrTypeName name) => name.Module switch
    {
        null => new ModuleType(name.Name),
        var module when module == ModuleNamespace.Runtime => RuntimeTypeOf(name),
        _ => new ModuleType(name.FullName, OfAnotherModule: true),
    };

    /// <summary><see cref="OfClass"/> of a type a module declares, which the runtime's types are not.</summary>
    public static ModuleType OfModuleClass(ClrTypeName name) =>
        OfClass(name) as ModuleType ?? throw new InvalidOperationException($"'{name}' is the runtime's type, where a type a module declares is named");

    private static EmitType RuntimeTypeOf(ClrTypeName name) =>
        name == ObjectRefDescriptor.UniversalClrName ? RuntimeRefs.Types.CobolObject
        : name == OoStandardClasses.BaseClrName ? RuntimeRefs.Types.BASE
        : name == OoStandardClasses.BaseFactoryClrName ? RuntimeRefs.Types.__FACTORY_BASE
        : name == OoStandardClasses.BaseInterfaceClrName ? RuntimeRefs.Types.IBaseInterface
        : name == OoStandardClasses.BaseFactoryInterfaceClrName ? RuntimeRefs.Types.IBaseFactoryInterface
        : throw new InvalidOperationException($"the runtime declares no class or interface '{name}' a COBOL name references");
}

/// <summary>The tree type of a <see cref="StorageType"/>:a scalar by its carrier (<see cref="CarrierTypes"/>), a record struct by the name the data division declares it
/// under, a table by its element, a cell and a carrier pointer by the runtime's own types.</summary>
internal static class StorageTypes
{
    /// <summary>The tree type of one element of <paramref name="item"/> (a table's element, or the item itself): a group is the record struct it declares, an elementary item its
    /// carrier's type (an object reference's as nullable).</summary>
    public static EmitType ElementTreeType(this DataItem item) =>
        item.IsGroup ? new ModuleType(item.StructTypeName)
        : item.Carrier.Kind is CarrierKind.ObjectReference ? new NullableType(CarrierTypes.Of(item.Carrier))   // an object reference is held as possibly null (§2023:13.18.63: its initial state is NULL), as a type argument too
        : CarrierTypes.Of(item.Carrier);

    /// <summary>The tree type of <paramref name="item"/>'s field: a DYNAMIC table is a <c>CobolDynTable&lt;T&gt;</c> of its element, a fixed OCCURS table an array of it,
    /// any other item its element type (<see cref="ElementTreeType"/>).</summary>
    public static EmitType FieldTreeType(this DataItem item) =>
        item.ResidentCarrier is FormalCarrier.Result or FormalCarrier.Own ? new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [item.ElementTreeType()])   // the storage of a function result and of an ANY LENGTH RETURNING item is its carrier
        : item.IsDynamicTable ? new GenericInstance(RuntimeRefs.Types.CobolDynTable_1, [item.ElementTreeType()])
        : item.Occurs is not null ? new ArrayType(item.ElementTreeType())
        : item.ElementTreeType();

    /// <summary>The tree type of <paramref name="storage"/>: an object reference held as possibly null, as <see cref="ElementTreeType"/> holds it.</summary>
    public static EmitType Of(StorageType storage) => storage switch
    {
        StorageType.Scalar { Carrier.Kind: CarrierKind.ObjectReference } s => new NullableType(CarrierTypes.Of(s.Carrier)),
        StorageType.Scalar s => CarrierTypes.Of(s.Carrier),
        StorageType.Record r => new ModuleType(r.StructName),
        StorageType.Array a => new ArrayType(Of(a.Element)),
        StorageType.DynTable d => new GenericInstance(RuntimeRefs.Types.CobolDynTable_1, [Of(d.Element)]),
        StorageType.Cell => RuntimeRefs.Types.StorageCell,
        StorageType.Area => RuntimeRefs.Types.CharacterArea,
        StorageType.CarrierPointer p => new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [Of(p.Value)]),
    };
}
