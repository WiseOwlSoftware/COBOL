// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The sending operand of §2023:14.2.3 GR9's MOVE, as the activating element states it for a formal it does not know.
/// ISO §2023:14.9.25.4 splits a MOVE into what the sender decides, GR4's group move (no conversion, no editing), GR6
/// a)'s "the operational sign is not moved" and its 'P' positions "considered to have the value zero", GR5's de-editing of
/// a numeric-edited sender, a figurative constant's repetition (§2023:8.3.3.6.4 GR2), and what the receiver decides; the two
/// sides of a run-time-located CALL are compiled apart, so the activating element renders its half here from the
/// argument's description, and <see cref="MoveLanding"/> applies the receiver's.
/// </summary>
/// <param name="Characters">The sender's characters as a MOVE into an alphanumeric receiver sends them: a numeric sender's
/// digits without its operational sign, a group's storage image, one occurrence of a figurative constant.</param>
/// <param name="Group">The sender is a group item, §2023:14.9.25.4 GR4's move: no conversion and no editing.</param>
/// <param name="Fill">The sender is a figurative constant or ALL literal, repeated to the receiver's size (§2023:8.3.3.6.4 GR2).</param>
/// <param name="Numeric">The sender has an algebraic value, a numeric or numeric-edited (de-edited, GR5) item, a numeric
/// literal, an arithmetic expression or ZERO, which a numeric-edited receiver edits (<see cref="Unscaled"/> at
/// <see cref="Scale"/>, or <see cref="Real"/>).</param>
/// <param name="Unscaled">The fixed-point value, unscaled.</param>
/// <param name="Scale">The fixed-point value's fraction scale.</param>
/// <param name="Real">The value of a floating-point sender, null for a fixed-point one.</param>
/// <param name="Approximate"><see cref="Real"/> is an engine's approximation (a function's returned value, a non-integer power;
/// <c>NumX.Approximate</c>), not a floating-point data item's content: its value is its shortest round-trip
/// decimal (<see cref="CobolDec.FromApproximation"/>), 0.3 and not the binary expansion 0.29999999999999998, exactly as a local
/// MOVE of the same function value edits it.</param>
/// <param name="StorageImage">The sender's storage representation, when that is not its <paramref name="Characters"/> (one
/// character a position): the UTF-16BE pairs of a USAGE NATIONAL item or value, the packed bits of a USAGE BIT one, or,
/// for a numeric function's value, which states no representation (§2023:15.2 4)-5), its digits
/// (<see cref="NumericText.GroupDigits"/>). An elementary formal reads the characters; a plain-group formal's record is filled by §2023:14.9.25.4
/// GR4's move, "no conversion of data from one form of internal representation to another", so it reads this image
/// (<see cref="CobolArgAdapt.Text"/>). The activating element cannot choose between them, because it does not see the formal, and
/// the activated unit can. Null when the characters are the representation.</param>
/// <param name="Computed">The sender is a computed numeric value, which has no representation of its own: a numeric
/// or integer function's returned value, whose "characteristics and representation" §2023:15.4.1 leaves to the implementor and whose
/// operational sign §2023:15.2 4)-5) gives no usage. Its cell is a number at a scale, not the storage image of a data item, so
/// there is nothing for §2023:14.2.3 GR9's first regime to move "without conversion", and a formal that read the cell's image would
/// read a 38-digit container's leading zeros. The activation boundary lands it through the formal's own description
/// (<see cref="BoundaryItem.Land"/>) in both of GR9's regimes, as it lands every BY VALUE argument.</param>
/// <param name="NationalGroup">The sender is a national group item: an elementary national sender (§2023:14.9.25.4 GR4) that no
/// receiver edits, "no editing or de-editing takes place" (GR6).</param>
/// <param name="DeEdit">A numeric-edited sender's exact value, established from its <paramref name="Characters"/> by the record that
/// reads it. "De-editing takes place only when the sending operand is a numeric-edited data item and the receiving item is a
/// numeric or a numeric-edited data item" (§2023:14.9.25.4 GR5), and content that is not an editing result is
/// EC-DATA-INCOMPATIBLE only there (§2023:14.6.13.2 GR4), so the activating element, which does not see the formal, states the
/// conversion and does not perform it. Null for every other sender, whose value <paramref name="Unscaled"/> or
/// <paramref name="Real"/> states.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct MoveSending([property: GeneratedCodeCallable] string Characters, [property: GeneratedCodeCallable] bool Group = false, [property: GeneratedCodeCallable] bool Fill = false, [property: GeneratedCodeCallable] bool Numeric = false,
    [property: GeneratedCodeCallable] Int128 Unscaled = default, [property: GeneratedCodeCallable] int Scale = 0, [property: GeneratedCodeCallable] double? Real = null, [property: GeneratedCodeCallable] string? StorageImage = null, bool Approximate = false,
    [property: GeneratedCodeCallable] bool Computed = false, [property: GeneratedCodeCallable] bool NationalGroup = false,
    [property: GeneratedCodeCallable] Func<string, CobolDec>? DeEdit = null)
{
    /// <summary>The value aligned at <paramref name="scale"/>: §2023:14.6.8.2's alignment, which truncates (a MOVE has no
    /// ROUNDED phrase).</summary>
    [GeneratedCodeCallable]
    public Int128 AtScale(int scale) => DeEdit is { } deEdit ? deEdit(Characters).ToUnscaled(scale, CobolRounding.Truncation)
        : Real is { } r
        ? (Approximate ? CobolFloat.ToScaledApproximationUnchecked(r, scale, CobolRounding.Truncation)
                       : CobolFloat.ToScaledUnchecked(r, scale, CobolRounding.Truncation))
        : CobolNum.Rescale(Unscaled, Scale, scale, CobolRounding.Truncation);

    /// <summary>The sender's exact value, for a floating-point edited receiver: a floating-point sender's
    /// binary value as the round-to-odd significand <see cref="CobolDec.FromBinary64ToOdd"/> reads it by (the manner of
    /// <c>FloatEdit.FormatFloatStore(double, ...)</c>), and a fixed-point sender's own decimal digits at its own scale
    /// (§2023:14.6.8.4 GR1: "the algebraic value of the sending operand"). It is never routed through binary64: the fixed
    /// value 0.3 as a double is 0.299999999999999988897769753748..., and the receiver's mask would show that noise.</summary>
    [GeneratedCodeCallable]
    public CobolDec ExactValue => DeEdit is { } deEdit ? deEdit(Characters)
        : Real is not { } r ? CobolDec.From(Unscaled, Scale)
        : Approximate ? CobolDec.FromNativeApproximation(r) : CobolDec.FromBinary64ToOdd(r);
}
