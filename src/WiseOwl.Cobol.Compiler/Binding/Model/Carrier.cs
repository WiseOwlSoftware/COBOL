// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>Which storage type an elementary item's value is held in (kb/Work PB6849).</summary>
public enum CarrierKind
{
    /// <summary>The 1–18 digit fixed-point numeric and the signed binary containers of up to 8 bytes.</summary>
    Int64,
    /// <summary>The 19–38 digit fixed-point numeric (the 2002+ wide tier).</summary>
    Int128,
    /// <summary>An unsigned 8-byte BinaryCapacity container (§2023:13.18.60.4 GR12 / DOC-A.1-208).</summary>
    UInt64,
    /// <summary>An unsigned 16-byte BinaryCapacity container.</summary>
    UInt128,
    /// <summary>binary64 floating point.</summary>
    Double,
    /// <summary>binary32 floating point.</summary>
    Single,
    /// <summary>The FLOAT-DECIMAL fallback: processor-dependent non-support, rejected at ParseUsage (COBOL1564), so unreached in
    /// a valid compile; it keeps the spelling of a doomed emit.</summary>
    Decimal,
    /// <summary>The fixed-width character string: alphanumeric, numeric-edited, national, boolean, and a numeric leaf stored as its
    /// character image.</summary>
    String,
    /// <summary>A typed or universal object reference; its <see cref="Carrier.Class"/> names the class.</summary>
    ObjectReference,
    /// <summary>A data pointer (§2023:13.18.60.4 GR23).</summary>
    Pointer,
    /// <summary>A program pointer (§2023:13.18.60.4 GR24).</summary>
    ProgramPointer,
    /// <summary>A function pointer (§2023:13.18.60.4 GR26).</summary>
    FunctionPointer,
    /// <summary>A message tag (§2023:13.18.60.4 GR9).</summary>
    MessageTag,
    /// <summary>An item never stored as a scalar: a group (carried as its record struct) or a description with no picture.</summary>
    Unstored,
}

/// <summary>The emitted type name of the class an object reference is bound to (<see cref="ObjectRefDescriptor.ClrTypeName"/>), a
/// value so two carriers of one class compare equal whoever built them.</summary>
public readonly record struct ClassRef(string TypeName);

/// <summary>⛔ THE TYPE AN ELEMENTARY ITEM'S VALUE IS HELD IN, AS A FACT (kb/Work PB6849, plan finding F7). The binder decides it
/// once (<see cref="PicInfo.Carrier"/>, <see cref="DataItem.Carrier"/>); a printer spells it from the kind (the lowering's
/// <c>CSharpTypes</c>), and the type-identity key and the host surface read <see cref="KeyText"/>. Before it, the decision was a C#
/// type NAME in a string every reader had to spell the same.</summary>
public readonly record struct Carrier(CarrierKind Kind, ClassRef Class = default)
{
    public static Carrier Int64 { get; } = new(CarrierKind.Int64);
    public static Carrier Int128 { get; } = new(CarrierKind.Int128);
    public static Carrier UInt64 { get; } = new(CarrierKind.UInt64);
    public static Carrier UInt128 { get; } = new(CarrierKind.UInt128);
    public static Carrier Double { get; } = new(CarrierKind.Double);
    public static Carrier Single { get; } = new(CarrierKind.Single);
    public static Carrier Decimal { get; } = new(CarrierKind.Decimal);
    public static Carrier String { get; } = new(CarrierKind.String);
    public static Carrier Pointer { get; } = new(CarrierKind.Pointer);
    public static Carrier ProgramPointer { get; } = new(CarrierKind.ProgramPointer);
    public static Carrier FunctionPointer { get; } = new(CarrierKind.FunctionPointer);
    public static Carrier MessageTag { get; } = new(CarrierKind.MessageTag);
    public static Carrier Unstored { get; } = new(CarrierKind.Unstored);

    /// <summary>An object reference to <paramref name="descriptor"/>'s class (nullable: the COBOL initial state is NULL,
    /// §2023:13.18.63).</summary>
    public static Carrier ObjectReference(ObjectRefDescriptor descriptor) =>
        new(CarrierKind.ObjectReference, new ClassRef(descriptor.ClrTypeName));

    /// <summary>⛔ THE TYPE-IDENTITY KEY TEXT: one frozen, compiler-owned switch, independent of every printer. Its spellings are the
    /// ones the key carried before the carrier was a fact; §2023:14.8.2.2 compares keys across separately compiled programs, so a
    /// spelling here is a wire contract (<c>CarrierKeyTextDriftTests</c> holds it to a census captured from the former
    /// <c>PicInfo.ClrType</c>).</summary>
    public string KeyText => Kind switch
    {
        CarrierKind.Int64 => "long",
        CarrierKind.Int128 => "Int128",
        CarrierKind.UInt64 => "ulong",
        CarrierKind.UInt128 => "UInt128",
        CarrierKind.Double => "double",
        CarrierKind.Single => "float",
        CarrierKind.Decimal => "decimal",
        CarrierKind.String => "string",
        CarrierKind.ObjectReference => Class.TypeName + "?",
        CarrierKind.Pointer => "ManagedPointer",
        CarrierKind.ProgramPointer => "ProgramPointer",
        CarrierKind.FunctionPointer => "FunctionPointer",
        CarrierKind.MessageTag => "MessageTag",
        CarrierKind.Unstored => "object",
        _ => throw new ArgumentOutOfRangeException(nameof(Kind), Kind, "a carrier kind with no key text"),
    };

    public override string ToString() => KeyText;
}
