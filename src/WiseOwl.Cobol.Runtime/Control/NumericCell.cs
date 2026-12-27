// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>The native cells a numeric item crosses a CALL in: the read, the write and the storage image of each carrier type. The
/// carrier vocabulary of the call ABI is stated here and nowhere else (<c>CallAbiNumericCarrierDriftTests</c> holds it against
/// the compiler's).</summary>
internal static class NumericCell
{
    /// <summary>Read any native numeric carrier cell as its Int128-lane unscaled value, or null when the cell is
    /// not a native numeric (the carrier set is the four <c>PicInfo.Carrier</c> integer carriers;
    /// a <c>UInt128</c> value beyond <see cref="Int128.MaxValue"/> passes as its container bits, the same
    /// contract a store uses, so the typed write below reinterprets it exactly).</summary>
    internal static Int128? ReadUnscaled(ManagedPointer p) => p switch
    {
        ManagedPointer<long> x => x.Value,
        ManagedPointer<ulong> x => (Int128)x.Value,
        ManagedPointer<Int128> x => x.Value,
        ManagedPointer<UInt128> x => unchecked((Int128)x.Value),
        _ => null,
    };

    /// <summary>The write half of <see cref="ReadUnscaled"/>; false when the cell is not a native numeric.</summary>
    internal static bool WriteUnscaled(ManagedPointer p, Int128 v)
    {
        switch (p)
        {
            case ManagedPointer<long> x: x.Value = unchecked((long)v); return true;
            case ManagedPointer<ulong> x: x.Value = unchecked((ulong)v); return true;
            case ManagedPointer<Int128> x: x.Value = v; return true;
            case ManagedPointer<UInt128> x: x.Value = unchecked((UInt128)v); return true;
            default: return false;
        }
    }

    /// <summary>Read any native floating-point carrier cell as its binary64 value, or null when the cell is not
    /// one (the float lane is in this ABI's carrier vocabulary because a BY VALUE argument
    /// is not narrowed to the exact <c>Int128</c> lane at the caller; §2023:14.2.3 GR10 makes the crossing
    /// "a COMPUTE statement without the ROUNDED phrase", and a caller-side integer cast would perform a truncation
    /// the callee's own COMPUTE is supposed to perform at the formal's scale, <c>1.5</c> would reach a
    /// <c>PIC S9(3)V99</c> formal as <c>1.00</c>). It is a second lane rather than a widening of
    /// <see cref="ReadUnscaled"/>: no <c>Int128</c> holds a fractional binary64 value, so the conversion has
    /// to happen where the destination scale is known.</summary>
    internal static double? ReadReal(ManagedPointer p) => p switch
    {
        ManagedPointer<double> x => x.Value,
        ManagedPointer<float> x => x.Value,
        _ => null,
    };

    /// <summary><see cref="ReadReal"/> of a cell whose value is converted to decimal: a binary32 cell's is the binary64 of its own shortest decimal
    /// (<see cref="CobolFloat.DecimalOfSingle"/>).</summary>
    internal static double? ReadDecimalSource(ManagedPointer p) => p is ManagedPointer<float> x ? CobolFloat.DecimalOfSingle(x.Value) : ReadReal(p);

    /// <summary>The write half of <see cref="ReadReal"/>; false when the cell is not a native float.</summary>
    internal static bool WriteReal(ManagedPointer p, double v)
    {
        switch (p)
        {
            case ManagedPointer<double> x: x.Value = v; return true;
            case ManagedPointer<float> x: x.Value = (float)v; return true;
            default: return false;
        }
    }

    /// <summary>The character image of a native numeric cell under the description <paramref name="d"/> it
    /// carries, the bytes the storage holds (§2023:14.2.3 GR8: the formal "occupies the same storage area as the
    /// argument"), through the record-image codec, so the operational sign, its position and the usage's byte
    /// form all appear exactly as they do in storage. Null when the cell is not of the lane
    /// <paramref name="d"/> describes.</summary>
    internal static string? Image(ManagedPointer cell, in NumProfile d) => d.ByteForm switch
    {
        NumericByteForm.Ieee32 or NumericByteForm.Ieee64 =>
            ReadReal(cell) is { } r ? NumericImage.FormatImageFloat(r, d) : null,
        NumericByteForm.None => null,
        _ => ReadUnscaled(cell) is { } n ? NumericImage.FormatImage(n, d) : null,
    };

    /// <summary>The write half of <see cref="Image"/>: decode <paramref name="image"/> through the same
    /// description and store the value into the cell.</summary>
    internal static void WriteImage(ManagedPointer cell, string image, in NumProfile d)
    {
        if (d.ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64)
            WriteReal(cell, NumericImage.ParseImageFloat(image, d));
        else
            WriteUnscaled(cell, NumericImage.ParseImage(image, d));
    }
}
