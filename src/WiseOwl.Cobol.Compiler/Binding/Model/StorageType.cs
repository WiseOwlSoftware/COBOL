// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE TYPE OF THE STORAGE AN <see cref="AccessSegment"/> REACHES, AS A FACT (kb/Work PB6869, PB6838; DESIGN-emit-tree.md section 4). The binder knows what each step of a path
/// holds: the scalar an elementary item is carried in (<see cref="Carrier"/>), the record struct a group is, the table a level with an OCCURS clause is, the cell and the carrier a
/// storage area or a formal parameter rides. Before it, only the printed text said so, and a backend that is not a printer of C# text had nothing to read. A backend turns one into
/// its own type (the lowering's <c>StorageTypes</c> gives the emit tree's), so the model names no .NET type and no spelling.
/// </summary>
/// <remarks>Closed, so a backend's switch over it is total (an added kind is a compile error there). It states the SHAPE of a field the data division declares
/// (<c>DataItem.EmitFieldType</c> in the lowering): an item's element is <see cref="OfElement"/>, its field is <see cref="OfField"/>.</remarks>
public closed record StorageType
{
    private StorageType() { }

    /// <summary>A value of one elementary item, held in <paramref name="Carrier"/>.</summary>
    public sealed record Scalar(Carrier Carrier) : StorageType;

    /// <summary>A group item: its record struct, named <paramref name="StructName"/> (<see cref="DataItem.StructName"/>).</summary>
    public sealed record Record(string StructName) : StorageType;

    /// <summary>A fixed OCCURS table's field: an array of <paramref name="Element"/> (<see cref="DataItem.Occurs"/>).</summary>
    public sealed record Array(StorageType Element) : StorageType;

    /// <summary>An OCCURS DYNAMIC table's field: a <c>CobolDynTable</c> of <paramref name="Element"/> (§2023:8.5.1.9).</summary>
    public sealed record DynTable(StorageType Element) : StorageType;

    /// <summary>A <c>StorageCell</c>: the cell of a cell-backed area, or one element of a dynamic-capacity table of cells.</summary>
    public sealed record Cell : StorageType;

    /// <summary>A formal parameter's <c>ManagedPointer&lt;T&gt;</c> carrier, whose value is <paramref name="Value"/> (§2023:14.2.3 GR8).</summary>
    public sealed record CarrierPointer(StorageType Value) : StorageType;

    /// <summary>A <c>CharacterArea</c>: the field of a Tier-B REDEFINES class that no cell backs (<see cref="RedefinesClass.BackingClrName"/>).</summary>
    public sealed record Area : StorageType;

    /// <summary>The character string that is the image of a cell's area.</summary>
    public static readonly StorageType Characters = new Scalar(Carrier.String);

    /// <summary>The type of ONE occurrence of <paramref name="item"/>: its record struct for a group, else its carrier.</summary>
    public static StorageType OfElement(DataItem item) => item.IsGroup ? new Record(item.StructName) : new Scalar(item.Carrier);

    /// <summary>The type of <paramref name="item"/>'s FIELD: a dynamic table, an array for a fixed OCCURS table, else its one occurrence.</summary>
    public static StorageType OfField(DataItem item) =>
        item.IsDynamicTable ? new DynTable(OfElement(item))
        : item.Occurs is not null ? new Array(OfElement(item))
        : OfElement(item);
}
