// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE C# SPELLING OF A CARRIER (kb/Work PB6849). The binder decides WHICH type an item's value is held in
/// (<see cref="Carrier"/>); the C# printer's emitters spell it here, from the kind, and nowhere else. A group is carried as its
/// record struct, so the item-level spellings take the item. The spellings are the C# keywords and runtime type names the printed
/// program has always carried, and they equal <see cref="Carrier.KeyText"/> (<c>CarrierKeyTextDriftTests</c> holds the two
/// tables to each other), so a change of one is a change of the type-identity key and fails there first.
/// </summary>
internal static class CSharpTypes
{
    /// <summary>The C# type of <paramref name="carrier"/>: a keyword or runtime type name, and for an object reference the class's
    /// emitted name, nullable (§2023:13.18.63: its initial state is NULL).</summary>
    public static string EmitType(this Carrier carrier) => carrier.Kind switch
    {
        CarrierKind.Int64 => "long",
        CarrierKind.Int128 => "Int128",
        CarrierKind.UInt64 => "ulong",
        CarrierKind.UInt128 => "UInt128",
        CarrierKind.Double => "double",
        CarrierKind.Single => "float",
        CarrierKind.Decimal => "decimal",
        CarrierKind.String => "string",
        CarrierKind.ObjectReference => carrier.Class.TypeName + "?",
        CarrierKind.Pointer => "ManagedPointer",
        CarrierKind.ProgramPointer => "ProgramPointer",
        CarrierKind.FunctionPointer => "FunctionPointer",
        CarrierKind.MessageTag => "MessageTag",
        CarrierKind.Unstored => "object",
        // A partial function (kb/Work PB6169): an enum is no closed root, so CS8509 cannot prove this switch total. None reaches this arm on purpose (a
        // carrier of no kind has no C# spelling), and so does any value cast in from outside the enum; both are refused loudly.
        _ => throw new ArgumentOutOfRangeException(nameof(carrier), carrier.Kind, "a carrier kind with no C# spelling"),
    };

    /// <summary>The C# type of ONE occurrence of <paramref name="item"/>: its record struct for a group, else its carrier's spelling.</summary>
    public static string EmitElementType(this DataItem item) => item.IsGroup ? item.StructName : item.Carrier.EmitType();

    /// <summary>The C# type of the value <paramref name="pic"/> describes (the carrier's spelling).</summary>
    public static string EmitType(this PicInfo pic) => pic.Carrier.EmitType();

    /// <summary>The C# type of <paramref name="item"/>'s field: <c>CobolDynTable&lt;T&gt;</c> for a DYNAMIC table (D9), an array of
    /// <see cref="EmitElementType"/> for a fixed OCCURS table, else the scalar <see cref="EmitElementType"/>.</summary>
    public static string EmitFieldType(this DataItem item) =>
        item.IsDynamicTable ? $"CobolDynTable<{item.EmitElementType()}>"
        : item.Occurs is not null ? item.EmitElementType() + "[]"
        : item.EmitElementType();
}
