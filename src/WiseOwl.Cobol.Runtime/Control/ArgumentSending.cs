// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The sending operand of §2023:14.2.3 GR9's MOVE (<see cref="MoveSending"/>) of an item that is a value: an evaluated
/// expression or function, a standard-decimal value, and the result of a method.</summary>
internal static class ArgumentSending
{
    /// <summary>An evaluated argument as GR9's MOVE sends it: <paramref name="arg"/>, the cell an
    /// arithmetic expression or a function-identifier was evaluated into once, at call initiation (§2023:14.9.4.4 GR3a), with
    /// its <see cref="CobolArg.Sending"/> read back from that cell, so the expression is never evaluated a second time. A
    /// fixed-point value sends the characters a MOVE of an intrinsic function's value sends (<see cref="NumericText.FormatFunctionText"/>
    /// without its sign, §2023:14.9.25.4 GR6a) and its algebraic value; a binary64 one its display form
    /// (<see cref="CobolFloat.Display(double)"/>) and its value; a character value its characters, and - when the value is of usage
    /// national or bit - its representation too, by <paramref name="storageImage"/> (<see cref="MoveSending.StorageImage"/>).</summary>
    internal static CobolArg WithValueSending(CobolArg arg, Func<string, string>? storageImage = null) => arg with
    {
        // A cell that stated its own sending operand (ComputedValue) keeps it: its characters are the value's, not the cell's.
        Sending = arg.Sending ?? arg.Carrier switch
        {
            // storageImage is stated when the value's usage is national or bit (a national or boolean function): its characters
            // are then not its representation, and the compiler names the codec from the value's usage.
            ManagedPointer<string> s => new MoveSending(s.Value ?? "", StorageImage: storageImage?.Invoke(s.Value ?? "")),
            // A numeric value states its digits as its group-move image: a numeric or integer function's value has
            // no representation for §2023:14.9.25.4 GR4 to preserve (§2023:15.2 4)-5), §2023:15.4.1), so a plain-group formal reads the digits of
            // the value, as a numeric literal and a MOVE of the function to a group send them (NumericText.GroupDigits; D-B4).
            ManagedPointer<double> d => new MoveSending(CobolFloat.Display(d.Value), Numeric: true, Real: d.Value, Kind: arg.RealKind,
                StorageImage: NumericText.GroupDigits(CobolFloat.Display(d.Value)), Computed: true),
            var c when NumericCell.ReadUnscaled(c) is { } v => NumericSending(v, arg.Scale),
            _ => null,
        },
    };

    /// <summary>The sending operand of an evaluated fixed-point value (<see cref="WithValueSending"/>): its characters and
    /// algebraic value, and its digits as the group-move image (<see cref="NumericText.GroupDigits"/>).</summary>
    private static MoveSending NumericSending(Int128 unscaled, int scale, string? characters = null)
    {
        characters ??= NumericText.FormatFunctionText(unscaled, scale, deSign: true);
        return new MoveSending(characters, Numeric: true, Unscaled: unscaled, Scale: scale, StorageImage: NumericText.GroupDigits(characters),
            Computed: true);
    }

    /// <summary>A method's result as the sender of the MOVE to a returning item of another description (§2023:9.3.6 match rule 7;
    /// <see cref="CobolInvokeArg.Deliver"/>): <paramref name="result"/>, in the form in which an item crosses a method boundary, described by
    /// <paramref name="sending"/> and, when it is numeric, <paramref name="profile"/>. It is what the activating element of a CALL states for an argument that is
    /// a data item: a group sends its image (§2023:14.9.25.4 GR4), a numeric item its digits without the sign (GR6 a) and its value, a numeric-edited one its characters and
    /// <paramref name="deEdit"/> (GR5), and any other item its characters, beside its representation when that is another.</summary>
    internal static CobolArg ResultSending(object? result, ActivationDescription sending, NumProfile? profile, Func<string, CobolDec>? deEdit)
    {
        if (result is CobolVarGroup group)
            result = VarGroupConversion.ToImage(group, ActivationClauses.AtomsOf(sending), ActivationClauses.AtomsOf(sending), sending.Positions);
        ManagedPointer carrier = result switch
        {
            string s => ManagedPointer<string>.Cell(s),
            long v => ManagedPointer<long>.Cell(v),
            ulong v => ManagedPointer<ulong>.Cell(v),
            Int128 v => ManagedPointer<Int128>.Cell(v),
            UInt128 v => ManagedPointer<UInt128>.Cell(v),
            double v => ManagedPointer<double>.Cell(v),
            float v => ManagedPointer<float>.Cell(v),
            _ => throw new InvalidOperationException($"a result described as {sending} is no sending operand of a MOVE"),
        };
        var item = new CobolArg(CobolPassMode.Content, carrier, profile);
        if (profile is { } p)
        {
            if (NumericLanding.IsFloatFormal(p))
            {
                double real = NumericLanding.LandFloat(item, p, checking: false) ?? 0;
                return item with { Sending = new MoveSending(p.ByteForm is NumericByteForm.Ieee32 ? CobolFloat.Display((float)real) : CobolFloat.Display(real),
                    Numeric: true, Real: real, Kind: p.FloatKind) };
            }
            Int128 value = NumericLanding.LandScalar(item, p, checking: false) ?? 0;
            // A 16-byte unsigned container's landing is its bits, whose value reaches 2^128 − 1.
            UInt128 magnitude = p.ImageExceedsInt128 ? unchecked((UInt128)value) : DecUnscaled.UAbs(value);
            if (p.ImageExceedsInt128) value = CobolNum.RescaleStoreCapU(magnitude, p.FractionScale, p.FractionScale, CobolRounding.Truncation);
            string digits = magnitude.ToString(CultureInfo.InvariantCulture).PadLeft(p.Digits, '0');
            return item with { Sending = new MoveSending(digits, Numeric: true, Unscaled: value, Scale: p.FractionScale) };
        }
        string characters = result as string ?? throw new InvalidOperationException($"a result described as {sending} has no characters");
        bool national = sending.Category == ActivationCategory.National;
        return item with
        {
            Sending = new MoveSending(characters, Group: sending.Shape is ActivationShape.AlphanumericGroup or ActivationShape.StrongGroup or ActivationShape.VariableLengthGroup,
                Numeric: deEdit is not null, NationalGroup: national && sending.Shape is ActivationShape.AsIfElementaryGroup, DeEdit: deEdit,
                StorageImage: national ? NationalImage.Bytes(characters) : sending.Usage == "Bit" ? CobolBits.Pack(characters) : null),
        };
    }

    /// <summary>A standard-decimal (SDIDI) value crosses at its own exponent, not at a scale the activating element chose: the
    /// <see cref="CobolArg"/> of a BY CONTENT / BY VALUE argument whose value is a <see cref="CobolDec"/> (a STANDARD-DECIMAL
    /// expression, or a numeric function that returned an SDIDI) and whose formal the activating element cannot see (a Format-1
    /// CALL, or a program located at run time). §2023:14.2.3 GR9 moves the argument "without conversion" into a record "of the same
    /// length as the argument" and GR10 / GR9's second regime COMPUTE it into the formal's description "without the ROUNDED
    /// phrase", so what the callee reads is the value, cut only by its formal. The activating element does not land the value at
    /// 6 fraction digits (<c>ReceiverContext.SdidiLandingScaleFloor</c>), which would cut the value before any formal: the group formal
    /// of <c>CALL "W" USING BY CONTENT FUNCTION MIN(F 3)</c> with <c>F</c> COMP-2 0.0001 would read <c>0000100</c> where the same
    /// argument to a nested program and <c>MOVE FUNCTION MIN(F 3) TO G</c> store the 24 digits of the value, and the value 2 would read
    /// <c>2000000</c> where they store <c>2</c>.
    /// <para>The cell is the exact <see cref="Int128"/> carrier at the value's own scale (<c>-Exp</c>), below zero for a value whose
    /// last digit stands left of the units, so its at most 34 digits always fit and the landing at the formal alone decides what a value past
    /// the formal's range keeps. The scale is capped at the 38 digits <see cref="CobolNum.Rescale"/> can still scale from; a value
    /// with more fraction digits keeps its characters exactly in <see cref="CobolArg.Sending"/>, which is stated here from the value itself
    /// (<see cref="CobolDec.ToFunctionText"/>, the text a MOVE of the function's value sends), and its value in <see cref="CobolArg.ComputeSent"/>, so the cell's cap shows
    /// in no formal: 1.0E-50 reaches a floating-point one as 1.0E-50.</para></summary>
    internal static CobolArg ComputedValue(CobolPassMode mode, CobolExact computed, SignEncoding signEncoding, CobolRounding? intermediateRounding)
    {
        CobolDec value = computed.DecimalValue.Image;   // its characters are the decimal's that a fixed-point receiver takes from it
        if (value.IsNonFinite) return new CobolArg(mode, ManagedPointer<double>.Cell(value.ToDouble()), null);   // no digits to scale: a floating-point value
        int scale = Math.Min(-value.Exp, SdidiCellScaleCap);
        Int128 unscaled = value.ToUnscaledIntermediate(scale, CobolRounding.Truncation);
        var profile = new NumProfile
        {
            Digits = SdidiCellScaleCap,
            FractionDigits = scale,
            Signed = true,
            SignKind = NumericSign.TrailingOverpunch,
            Truncation = NumericTruncation.DigitCount,
            ByteForm = NumericByteForm.Zoned,
            SignEncoding = signEncoding,
        };
        return new CobolArg(mode, ManagedPointer<Int128>.Cell(unscaled), profile, Sending: NumericSending(unscaled, scale, value.ToFunctionText(deSign: true)))
        {
            ComputeSent = ManagedPointer<CobolExact>.Cell(intermediateRounding is { } rounding ? CobolExact.FromDec(value.ToSidiRounded(rounding)) : computed),
        };
    }

    /// <summary>The fraction digits the Int128 cell of <see cref="ComputedValue"/> can carry: the carrier's own 38 digits, the
    /// widest scale difference <see cref="CobolNum.Rescale"/> divides or multiplies by.</summary>
    private const int SdidiCellScaleCap = 38;
}
