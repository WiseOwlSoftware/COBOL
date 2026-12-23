// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>Which storage type an elementary item's value is held in (kb/Work PB6849).</summary>
public enum CarrierKind
{
    /// <summary>⛔ NOT A CARRIER: the zero value, so <c>default(Carrier)</c> (an uninitialized field, array slot or out-parameter)
    /// names no storage type. <see cref="Carrier.KeyText"/> and every printer refuse it loudly; no factory builds it.</summary>
    None,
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
    /// <summary>The run-time-scaled exact value (<c>CobolExact</c>) of the intermediate result item a statement holds a numeric value in that no
    /// scaled integer of 38 digits is known to hold (<see cref="DataItem.HoldsExactValue"/>); no data description entry has it.</summary>
    ExactValue,
    /// <summary>An item never stored as a scalar: a group (carried as its record struct) or a description with no picture.</summary>
    Unstored,
}

/// <summary>The runtime-declared type of the standard class BASE a reference is typed by (<see cref="ClassRef.Standard"/>).</summary>
public enum StandardClass
{
    /// <summary>A class the group declares or imports, or the universal reference.</summary>
    None,
    /// <summary>BASE's object half, <c>WiseOwl.Cobol.Runtime.BASE</c>.</summary>
    Base,
    /// <summary>BASE's factory half, <c>WiseOwl.Cobol.Runtime.__FACTORY_BASE</c> (FACTORY OF BASE).</summary>
    BaseFactory,
}

/// <summary>The emitted type name of the class an object reference is bound to (<see cref="ObjectRefDescriptor.ClrTypeName"/>), a
/// value so two carriers of one class compare equal whoever built them. A built one always names a class; <c>default(ClassRef)</c>
/// names none, and <see cref="Carrier.ObjectReference"/> refuses it.</summary>
public readonly record struct ClassRef
{
    public ClassRef(string typeName, StandardClass standard = StandardClass.None)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(typeName);
        (TypeName, Standard) = (typeName, standard);
    }

    public string TypeName { get; }

    /// <summary>Which type of the standard class BASE (§2023:16.1; <c>OoSymbolOrigin.Standard</c>) the reference is typed by, or <see cref="StandardClass.None"/>: the RUNTIME declares them,
    /// so a tree type names them by the runtime's type and never as a type of the module. A group's own class that shadows the name is none. It rides beside <see cref="TypeName"/> and is no
    /// part of <see cref="Carrier.KeyText"/>, which is a wire contract.</summary>
    public StandardClass Standard { get; }
}

/// <summary>⛔ THE TYPE AN ELEMENTARY ITEM'S VALUE IS HELD IN, AS A FACT (kb/Work PB6849, plan finding F7). The binder decides it
/// once (<see cref="PicInfo.Carrier"/>, <see cref="DataItem.Carrier"/>); the lowering's tree states it as a type (<c>CarrierTypes</c>), and the
/// type-identity key and the host surface read <see cref="KeyText"/>.</summary>
/// <remarks>Closed: the one constructor is private, so a carrier is built only through the static scalar members and
/// <see cref="ObjectReference"/>; a scalar kind never carries a class, and an object reference always names one.
/// <c>default(Carrier)</c> is <see cref="CarrierKind.None"/>, which no reader accepts, so it can never stand for <c>long</c>.</remarks>
public readonly record struct Carrier
{
    private Carrier(CarrierKind kind, ClassRef cls = default)
    {
        Kind = kind;
        Class = cls;
    }

    /// <summary>Which storage type the value is held in.</summary>
    public CarrierKind Kind { get; }

    /// <summary>The class an <see cref="CarrierKind.ObjectReference"/> is bound to; <c>default</c> for every other kind.</summary>
    public ClassRef Class { get; }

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
    public static Carrier ExactValue { get; } = new(CarrierKind.ExactValue);
    public static Carrier Unstored { get; } = new(CarrierKind.Unstored);

    /// <summary>An object reference to <paramref name="cls"/> (nullable: the COBOL initial state is NULL, §2023:13.18.63). A
    /// <c>default(ClassRef)</c> names no class and is refused.</summary>
    public static Carrier ObjectReference(ClassRef cls) =>
        cls.TypeName is null
            ? throw new ArgumentException("an object-reference carrier needs a class; default(ClassRef) names none", nameof(cls))
            : new(CarrierKind.ObjectReference, cls);

    /// <summary>⛔ THE TYPE-IDENTITY KEY TEXT: one frozen, compiler-owned switch, independent of every printer. Its spellings are the
    /// ones the key carried before the carrier was a fact; §2023:14.8.2.2 compares keys across separately compiled programs, so a
    /// spelling here is a wire contract (<c>CarrierKeyTextDriftTests</c> holds it to a census captured from the former
    /// <c>PicInfo.Carrier</c>).</summary>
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
        CarrierKind.ExactValue => "CobolExact",
        CarrierKind.Unstored => "object",
        CarrierKind.None => throw new InvalidOperationException(
            "default(Carrier) is not a carrier: it was read before the binder decided the item's storage type"),
        // A partial function: an enum is no closed root, so CS8509 cannot prove this switch total; every
        // named kind has its arm, and this arm refuses a value cast in from outside the enum.
        _ => throw new ArgumentOutOfRangeException(nameof(Kind), Kind, "a carrier kind with no key text"),
    };

    public override string ToString() => KeyText;
}
