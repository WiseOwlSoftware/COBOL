// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The argument adapter of a NUMERIC formal held in a native cell: the view of §2023:14.2.3 GR8 and the detached record of
/// GR10.</summary>
internal static class NumericArgumentAdapter
{
    /// <summary>Adapt argument <paramref name="i"/> to a NUMERIC formal described by <paramref name="formal"/>
    /// (the callee's profile) at <paramref name="formalScale"/>. Generic over the formal's carrier
    /// (<c>long</c> / <c>ulong</c> / <c>Int128</c> / <c>UInt128</c>, <c>PicInfo.Carrier</c>'s integer set). A same-carrier
    /// same-scale argument aliases directly; a different scale or different carrier gets a converting view over
    /// the same storage (§2023:14.2.3 GR8); a character carrier gets the zoned decode/encode view through the
    /// callee's profile. Conversions go through Int128, which carries the container bits of a 16-byte unsigned value,
    /// so a full-container value crosses losslessly between same-carrier cells.</summary>
    internal static ManagedPointer<T> Num<T>(CobolArg[] args, int i, NumProfile formal, int formalScale)
        where T : struct, System.Numerics.INumberBase<T>
    {
        if (!ArgumentAdoption.Present(args, i)) return ArgumentAdoption.Omitted<T>();
        if (ReferenceArgumentAdapter.IsPointerContent(args[i]))
            args = ReferenceArgumentAdapter.WithPointerContent(args, i, formal.StorageLength > 0 ? formal.StorageLength : NumericImage.FormatImage(Int128.Zero, formal).Length);
        switch (args[i].Carrier)
        {
            case ManagedPointer<T> tp when args[i].Scale == formalScale:
                return tp;   // same carrier, same scale: pure typed aliasing (the common conforming case)
            case ManagedPointer<string> sp when formal.ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64:
                // A floating-point formal over the caller's storage image: the same GR8 view on
                // the float lane of the record-image codec, the IEEE bytes the formal occupies, read and
                // written as the formal's own usage. The fixed-point decode below throws on this profile (and
                // would read the bytes as DISPLAY digits).
                return ManagedPointer<T>.OverField(
                    () => T.CreateTruncating(NumericImage.ParseImageFloat(sp.Value, formal)),
                    v => sp.Value = NumericImage.FormatImageFloat(double.CreateTruncating(v), formal));
            case ManagedPointer<string> sp:
                // The caller's character storage viewed as the callee's numeric: decode and
                // re-encode through the callee's profile on each access (same storage area, §2023:14.2.3 GR8). The
                // carrier is storage (an image-carried numeric argument crosses as its record image,
                // a character one as its characters), so the codec is the record-image codec under the formal's
                // description: the bytes the formal "occupies" read as the formal reads them. For a zoned formal
                // it is the DISPLAY decode (ParseImage's zoned arm is ParseDisplay).
                return ManagedPointer<T>.OverField(
                    // Through the shared Land, like every other arm: the decode is already at the formal's
                    // scale so the rescale is the identity, but the capacity conformance must not be the one
                    // arm that skips it (§2023:14.2.3 GR11, every reference resolves through the same description).
                    // …except a formal with no digit positions, a USAGE INDEX item, whose profile states none
                    // (Digits = 0; the index case of CharacterArgumentAdapter.Text): a digit-count landing would truncate
                    // every index value to zero. Reached when an index data item passed BY REFERENCE lives in a cell
                    // (NIST IC207A/IC106A's SET IN1 TO INDEX-1 would read 0).
                    () => T.CreateTruncating(formal.Digits == 0
                        ? NumericImage.ParseImage(sp.Value, formal)
                        : NumericLanding.Land(NumericImage.ParseImage(sp.Value, formal), formalScale, formalScale, formal)),
                    v => sp.Value = NumericImage.FormatImage(Int128.CreateTruncating(v), formal));
            case { } fc when NumericLanding.IsFloatFormal(formal) && (NumericCell.ReadReal(fc) is not null || NumericCell.ReadUnscaled(fc) is not null
                                                        || fc is ManagedPointer<UInt128>):
            {
                // A native numeric cell of another description viewed through a floating-point formal:
                // the converting view on the float lane, the read is the shared float landing (§2023:14.2.3
                // GR9/GR10 + GR11), the write un-scales back into the caller's cell in its representation. The
                // fixed-point arms below land through a float description's ZERO digits, which is the value 0.
                int callerScale = args[i].Scale;
                return ManagedPointer<T>.OverField(
                    () => T.CreateTruncating(NumericLanding.LandFloat(args[i], formal, checking: false)!.Value),
                    v =>
                    {
                        double dv = double.CreateTruncating(v);
                        if (!NumericCell.WriteReal(fc, dv))
                            NumericCell.WriteUnscaled(fc, CobolFloat.ToScaledUnchecked(dv, formal.FloatKind, callerScale, CobolRounding.Truncation));
                    });
            }
            case { } rp when NumericCell.ReadReal(rp) is not null:
                // A native float cell viewed through a fixed-point formal: the same §2023:14.2.3 GR8
                // converting view, on the float lane, because no Int128 holds the fractional value. The scale
                // conversion is the receiver's, in both directions: read lands through the formal's own
                // description (§2023:14.2.3 GR9/GR10 + GR11, the shared Land), write un-scales back into the caller's
                // float.
                return ManagedPointer<T>.OverField(
                    () => T.CreateTruncating(NumericLanding.Land(NumericCell.ReadReal(rp)!.Value, args[i].RealKind, formalScale, formal)),
                    v => NumericCell.WriteReal(rp, CobolFloat.ScaledToDouble(Int128.CreateTruncating(v), formalScale)));
            case { } np when NumericCell.ReadUnscaled(np) is not null:
            {
                // A native numeric cell of a different carrier or scale: a converting view over the caller's
                // storage, landed through the formal's description on every read (§2023:14.2.3 GR11, the shared
                // Land; never an unchecked Rescale straight into T.CreateTruncating,
                // which would make both the scale alignment and the carrier narrowing binary wraps).
                // Same-scale cross-carrier reads/writes are bit-faithful through the Int128 lane.
                int callerScale = args[i].Scale;
                return ManagedPointer<T>.OverField(
                    () => T.CreateTruncating(NumericLanding.Land(NumericCell.ReadUnscaled(np)!.Value, callerScale, formalScale, formal)),
                    // The write-back's receiving side is the caller's item, whose capacity discipline is its own
                    // carrier's (NumericCell.WriteUnscaled); only the scale alignment is this ABI's, and it takes the same
                    // store-semantics widening rather than the wrapping one.
                    v => NumericCell.WriteUnscaled(np, CobolNum.RescaleStoreCap(Int128.CreateTruncating(v), formalScale, callerScale, CobolRounding.Truncation)));
            }
            default:
                return ArgumentAdoption.Unreadable<T>(args, i, "a numeric formal");
        }
    }

    /// <summary>Adapt argument <paramref name="i"/> to a BY VALUE NUMERIC formal (ISO §2023:14.2.3 GR10): the activated
    /// element operates on "the record in the linkage section … allocated by the activating runtime element", a
    /// data item of the formal's own description that does not alias the argument, filled as if by "a COMPUTE
    /// statement without the ROUNDED phrase" with the argument as the sending operand. Realized as a detached
    /// cell: the argument's value is rescaled to the formal's scale (truncation, the un-ROUNDED COMPUTE) and
    /// conformed to the formal's digit capacity via <see cref="FixedPointStore.Store(Int128, int, in NumProfile, CobolRounding)"/>; the callee's stores reach only
    /// the cell, never the caller's storage (contrast <see cref="Num"/>, the §2023:14.2.3 GR8 aliasing view).</summary>
    /// <remarks>The residual landing, not the only one. When the activating element could
    /// know the formal's description it has already performed this COMPUTE, <see cref="NumericLanding.LandForFormal"/>, which
    /// is where GR9/GR10 put it, and the argument arrives on the formal's own carrier at the formal's own
    /// scale, within its capacity, so the landing here is the identity, and when it could not, the activation
    /// boundary has (<see cref="BoundaryItem.Land"/>). This side stays because a non-COBOL activator
    /// supplies whatever it supplies; it shares <see cref="NumericLanding.LandScalar"/> with both so no lane can answer
    /// differently.</remarks>
    internal static ManagedPointer<T> NumValue<T>(CobolArg[] args, int i, NumProfile formal, int formalScale)
        where T : struct, System.Numerics.INumberBase<T> =>
        // Land's 16-byte-unsigned result is container bits; CreateTruncating reinterprets them exactly.
        !ArgumentAdoption.Present(args, i) ? ArgumentAdoption.Omitted<T>()
        // A floating-point formal lands on the float lane: the fixed-point landing's Int128 store
        // through a float description's zero digits would give the value 0.
        : NumericLanding.IsFloatFormal(formal) ? NumericLanding.LandFloat(args[i], formal, checking: false) is { } fv
            ? ManagedPointer<T>.Cell(T.CreateTruncating(fv))
            : ArgumentAdoption.Unreadable<T>(args, i, "a BY VALUE numeric formal")
        : NumericLanding.LandScalar(args[i], formal, formalScale, checking: false) is { } v
            ? ManagedPointer<T>.Cell(T.CreateTruncating(v))
            : ArgumentAdoption.Unreadable<T>(args, i, "a BY VALUE numeric formal");
}
