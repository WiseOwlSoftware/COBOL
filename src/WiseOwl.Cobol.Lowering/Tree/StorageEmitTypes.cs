// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE ONE PLACE A <see cref="Carrier"/> BECOMES THE TREE'S <see cref="EmitType"/> (kb/Work PB6869, PB6849 finding F7; DESIGN-emit-tree.md section 4.3). The binder decides which storage type an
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
        CarrierKind.ObjectReference => new ModuleType(carrier.Class.TypeName),
        CarrierKind.Pointer => RuntimeRefs.TypeOf(typeof(ManagedPointer)),
        CarrierKind.ProgramPointer => RuntimeRefs.TypeOf(typeof(ProgramPointer)),
        CarrierKind.FunctionPointer => RuntimeRefs.TypeOf(typeof(FunctionPointer)),
        CarrierKind.MessageTag => RuntimeRefs.TypeOf(typeof(MessageTag)),
        CarrierKind.Unstored => new PrimitiveType(Primitive.Object),
        // None is no carrier: it was read before the binder decided the item's storage type. A kind cast in from outside the enum has no type either.
        CarrierKind.None => throw new InvalidOperationException("default(Carrier) is not a carrier: it was read before the binder decided the item's storage type"),
        _ => throw new ArgumentOutOfRangeException(nameof(carrier), carrier.Kind, "a carrier kind with no emit type"),
    };
}

/// <summary>⛔ THE TREE TYPE OF A <see cref="StorageType"/> (kb/Work PB6869): a scalar by its carrier (<see cref="CarrierTypes"/>), a record struct by the name the data division declares it
/// under, a table by its element, a cell and a carrier pointer by the runtime's own types.</summary>
internal static class StorageTypes
{
    /// <summary>The tree type of <paramref name="storage"/>.</summary>
    public static EmitType Of(StorageType storage) => storage switch
    {
        StorageType.Scalar s => CarrierTypes.Of(s.Carrier),
        StorageType.Record r => new ModuleType(r.StructName),
        StorageType.Array a => new ArrayType(Of(a.Element)),
        StorageType.DynTable d => new GenericInstance(RuntimeRefs.TypeOf(typeof(CobolDynTable<>)), [Of(d.Element)]),
        StorageType.Cell => RuntimeRefs.TypeOf(typeof(StorageCell)),
        StorageType.CarrierPointer p => new GenericInstance(RuntimeRefs.TypeOf(typeof(ManagedPointer<>)), [Of(p.Value)]),
    };
}
