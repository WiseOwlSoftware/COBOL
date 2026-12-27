// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>What carries a numeric value: the C# type a <see cref="NumX"/>'s node has, with the facts that carrier states and no others. The cases are closed, so a value
/// is on exactly one of them, and a dispatch over them is a total switch: a new case is a compile error at every dispatch that leaves it out. A question asked of a value built
/// elsewhere (a table(ALL) argument's element, read only inside the enumeration that binds its index vector) is asked of its carrier alone.</summary>
internal closed record NumCarrier
{
    private protected NumCarrier(int scale, int digits, int? precision) => (Scale, Digits, Precision) = (scale, digits, precision);

    /// <summary>The power of ten the unscaled value is held at, on a carrier whose scale the compiler knows; 0 on the others, whose value carries its own exponent.</summary>
    public int Scale { get; }

    /// <summary>An upper bound on the decimal digits of the unscaled value of a carrier with a <see cref="Scale"/>, or 0 when it is not known. The bound is what lets the
    /// renderer decide at compile time whether an operation on scaled <see cref="Int128"/> values can leave the
    /// carrier, a product of an N-digit and an M-digit unscaled value is below 10^(N+M), and fall to the SDIDI,
    /// whose exponent is carried at run time, exactly where it can and never otherwise. Producers that know it state it
    /// (a field read: the PICTURE's digit count; a literal: its digit count; the exact additive, multiplicative and
    /// aligned results derived from those, and a nested quotient's from its operands' bounds); every other producer leaves
    /// it 0, and an operation on it then assumes the bound of the <see cref="Int128"/> that carries it, 39 digits
    /// (<c>PicInfo.CarrierDigitBound</c>).</summary>
    public int Digits { get; }

    /// <summary>The fraction digits the value's operands carry where they are stated apart from <see cref="Scale"/> (a nested quotient's guard digits are not among them),
    /// or <c>null</c>: on a carrier with a scale they are then the scale; on the SDIDI and the run-time-scaled exact form only the run time knows them. Read through
    /// <see cref="FractionPrecision"/>.</summary>
    public int? Precision { get; }

    /// <summary>The fraction digits the value's operands carry, which is not always its <see cref="Scale"/>.
    /// A nested quotient on the scaled lane is carried at its operands' precision plus the guard
    /// digits of <c>NumericRenderer.Divide</c>, and those guard digits are a property of the carrier, not of the value: the
    /// next quotient derives its own working scale from this, never from <see cref="Scale"/>, or the guard digits
    /// compound with the expression's depth (14, 28, 42 …) until a value of 1 leaves the Int128 carrier. No stated <see cref="Precision"/> (every
    /// value no quotient produced) means it is the scale; the exact sum, product, negation and power of a value that
    /// has one carry theirs (the larger, the sum, the same, the multiple), as their scales do. An SDIDI or run-time-scaled value whose precision
    /// only the run time knows (<see cref="NumX.RuntimePrecision"/>) has none at compile time, and asking for one is a compiler defect.</summary>
    public int FractionPrecision => Precision ?? (this is SdidiCarrier or ExactCarrier
        ? throw new InvalidOperationException("an SDIDI or run-time-scaled exact value's precision is known only at run time (NumX.RuntimePrecision)")
        : Scale);

    /// <summary>The lane of the numeric design (<see cref="NumericLanes"/>) the carrier is on: the unsigned 16-byte container is the scaled lane.</summary>
    public NumericLane Lane => this switch
    {
        ScaledCarrier or UnsignedWideCarrier => NumericLane.Scaled,
        WideCarrier => NumericLane.Wide,
        ExactCarrier => NumericLane.Exact,
        SdidiCarrier => NumericLane.Sdidi,
        Binary64Carrier { Approximate: true } => NumericLane.Approximation,
        Binary64Carrier => NumericLane.Binary64,
    };

    /// <summary>What <see cref="NumericLanes"/> decides an operation's lane from.</summary>
    public ExactFacts Facts => new(Lane, Scale, Digits, Precision);

    /// <summary>The carrier of an exact integer of the scaled lane: the <c>UInt128</c> when <paramref name="unsignedWide"/>, else the <c>Int128</c>.</summary>
    public static NumCarrier OfScaled(int scale, bool unsignedWide, int digits) =>
        unsignedWide ? new UnsignedWideCarrier(scale, digits) : new ScaledCarrier(scale, digits);

    /// <summary>What the value is as an operand of a binary64 operation (<see cref="FloatKinds.OfOperation"/>).</summary>
    public FloatKind FloatKind => this switch
    {
        Binary64Carrier real => real.Kind,
        ExactCarrier exact => exact.Kind,
        _ => FloatKind.Approximation,
    };

    /// <summary>The defect of an exact intermediate (<see cref="WideCarrier"/>, <see cref="ExactCarrier"/>) that reaches a consumer: the renderer settles it.</summary>
    public InvalidOperationException Unsettled() =>
        new($"an exact intermediate ({GetType().Name}) is settled inside NumericRenderer and is not a carrier a consumer dispatches on");
}

/// <summary>The exact scaled <c>Int128</c>, or a narrower native integer that widens to it: the unscaled value at <paramref name="Scale"/>.</summary>
/// <param name="Scale"><see cref="NumCarrier.Scale"/>.</param>
/// <param name="Digits"><see cref="NumCarrier.Digits"/>.</param>
/// <param name="Precision"><see cref="NumCarrier.Precision"/>.</param>
internal sealed record ScaledCarrier(int Scale, int Digits = 0, int? Precision = null) : NumCarrier(Scale, Digits, Precision);

/// <summary>A <c>UInt128</c>, the unsigned-wide value: a 16-byte unsigned COMP-5 item's field read, or a folded literal beyond <see cref="Int128.MaxValue"/>
/// (the HIGHEST-ALGEBRAIC container bound, §2023:15.43.4 RV2). The value paths (store, display, relation) keep the
/// full [0, 2^128) range via the runtime's <c>UInt128</c> overloads; the arithmetic paths funnel through
/// <c>CobolNum.Widen</c> (loud beyond the documented Int128 intermediate: docs/conformance DOC-A.1-123), never a silent wrap.</summary>
/// <param name="Scale"><see cref="NumCarrier.Scale"/>.</param>
/// <param name="Digits"><see cref="NumCarrier.Digits"/>.</param>
internal sealed record UnsignedWideCarrier(int Scale, int Digits = 0) : NumCarrier(Scale, Digits, null);

/// <summary>A <c>CobolWide</c>, the exact 256-bit intermediate of the native lane: the unscaled value at the compile-time <paramref name="Scale"/>. It never leaves
/// <c>NumericRenderer</c>: the renderer's public entries settle it, into the receiver's scale and mode at a final transfer, into the SDIDI
/// otherwise (or the consumer opts in with <c>keepWide</c> and settles it itself), so a consumer's dispatch refuses it (<see cref="NumCarrier.Unsettled"/>).</summary>
/// <param name="Scale"><see cref="NumCarrier.Scale"/>.</param>
/// <param name="Digits"><see cref="NumCarrier.Digits"/>, at most <c>CobolWide.MaxDigits</c>.</param>
/// <param name="Precision"><see cref="NumCarrier.Precision"/>.</param>
internal sealed record WideCarrier(int Scale, int Digits = 0, int? Precision = null) : NumCarrier(Scale, Digits, Precision);

/// <summary>A <c>CobolExact</c>, an exact value of the native lane whose scale only
/// the run time knows: the sum, difference or product of an exact wide intermediate and an SDIDI-carried operand
/// (a function's SDIDI value, an approximation), a floating-point literal whose exponent places it past the <c>Int128</c> lane
/// (<c>NumericLanes.LiteralLeavesScaledLane</c>), the nested quotient of such a pair, and every sum, difference,
/// product, nested quotient and negation over one. It is exact on the 256-bit form at its run-time scale and the SDIDI past it
/// (<c>CobolExact.Add</c>, <c>CobolExact.DivTruncated</c>). Like <see cref="WideCarrier"/> it
/// never leaves <c>NumericRenderer</c> unsettled: the public entries settle it (<c>NumericRenderer.Settle</c>), a keepWide
/// consumer settles it itself.</summary>
/// <param name="Precision">The precision when every operand's is known at compile time, and <c>null</c>
/// when only the run time knows it (the value carries it: <c>CobolExact.ImageWithPrecision</c>).</param>
/// <param name="Kind"><see cref="Runtime.FloatKind.Standard"/> when the value may be the content of a standard floating-point item or was formed from one
/// (<see cref="FloatKinds.OfExact"/>), so a binary64 operation over it has such an operand.</param>
internal sealed record ExactCarrier(int? Precision = null, FloatKind Kind = FloatKind.Approximation) : NumCarrier(0, 0, Precision);

/// <summary>A <c>CobolDec</c>, the standard decimal intermediate data item (SDIDI), whose value carries its own exponent.</summary>
/// <param name="Precision">The fraction digits the value's operands carry, or <c>null</c> when only the run time knows them (<see cref="NumX.RuntimePrecision"/>).</param>
internal sealed record SdidiCarrier(int? Precision = null) : NumCarrier(0, 0, Precision);

/// <summary>A <c>double</c>, the floating-point intermediate (D16, any expression with a float operand evaluates in IEEE binary64).</summary>
/// <param name="Approximate">The binary64 is an implementor-defined approximation the
/// engine produced, a floating-math function's returned value (§2023:15.4.1: "the characteristics and representation of
/// the returned value are defined by the implementor"), a non-integer native power (§2023:8.8.1.3: under native arithmetic the method of evaluation is the implementor's), and not the content
/// of a floating-point data item or a floating-point carrier literal. The distinction is the lane's whole
/// question: an operand "described with usage float-long" brings its expression into IEEE binary64
/// (§2023:14.9.2.4 GR4's exemption for ADD, §2023:14.9.44.4 GR4's for SUBTRACT, D16 for the rest), but a returned value is described with no usage at all, so
/// beside fixed-point operands nothing licenses binary64 (for ADD / SUBTRACT: "enough places shall be carried so as
/// not to lose significant digits") and <c>NumericRenderer.CombineCore</c> lifts it to the SDIDI through the
/// shortest-round-trip conversion (<c>CobolDec.FromApproximation</c>: an engine-produced approximation is not a float
/// data item, whose own float→SDIDI conversion of §2023:8.8.1.5.1 is <c>CobolDec.FromBinary64</c>) instead of
/// dragging <c>13.2</c> into binary64 (where it is 13.199999999999999 and a truncating store gives 17.1 for
/// <c>13.2 + FUNCTION SQRT(16)</c>).</param>
/// <param name="Kind">What the value is where it converts to decimal (<see cref="FloatKind"/>).</param>
internal sealed record Binary64Carrier(FloatKind Kind = FloatKind.Long) : NumCarrier(0, 0, null)
{
    /// <summary>Is the value an engine's approximation?</summary>
    public bool Approximate => Kind == FloatKind.Approximation;
}
