// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Verbs;

/// <summary>
/// The value a VARYING clause adds to or moves into its counter (ISO §2023:13.18.64.4 GR3; §2002:13.16.62.3 GR3), landed as the integer the
/// counter is: "an independent temporary integer data item that shall be large enough to contain the maximum expected value" (GR1), so the
/// carrier is <see cref="Int128"/>, the widest native fixed-point carrier. Each arm returns the value's integer part and whether the value was
/// an integer (<see cref="SetAmount"/>, the one integrality decision): a noninteger value is the exception condition of the facility that evaluates it, EC-REPORT-VARYING for a report description
/// entry's clause (GR5, raised by <c>CobolReport.VaryingInteger</c>) and EC-VALIDATE-VARYING for a data description entry's (GR6, raised by
/// the VALIDATE statement's own raise site). Either rule leaves the content undefined, and the integer part is the content this
/// implementation gives. An integer the carrier cannot hold is not a noninteger value: it is the size error of the intermediate landing.
/// </summary>
public static class VaryingCounters
{
    /// <summary>A fixed-point value, unscaled at <paramref name="scale"/>.</summary>
    /// <param name="unscaled">The value without its decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    /// <param name="integral">Whether the value is an integer.</param>
    [GeneratedCodeCallable]
    public static Int128 Integer(Int128 unscaled, int scale, out bool integral) =>
        Landed(SetAmount.Land(unscaled, scale, out Int128 whole), out integral) ? whole : CobolNum.WholePart(unscaled, scale);

    /// <summary>A floating-point value (an expression over a float operand, or a transcendental function): a non-finite value is not an
    /// integer either, and its integer part is zero.</summary>
    /// <param name="value">The value of the expression.</param>
    /// <param name="integral">Whether the value is an integer.</param>
    [GeneratedCodeCallable]
    public static Int128 Integer(double value, out bool integral) =>
        Landed(SetAmount.Land(value, out Int128 whole), out integral) ? whole
        : double.IsFinite(value) ? (Int128)value : 0;   // a value with a fraction is below 2^53

    /// <summary>A standard-decimal intermediate (ARITHMETIC IS STANDARD-DECIMAL, §2023:11.9.5.2 GR3).</summary>
    /// <param name="value">The value of the expression.</param>
    /// <param name="integral">Whether the value is an integer.</param>
    [GeneratedCodeCallable]
    public static Int128 Integer(CobolDec value, out bool integral) =>
        Landed(SetAmount.Land(value, out Int128 whole), out integral) ? whole : value.TruncatedInteger();

    /// <summary>Whether the amount landed as an integer; false when it has a fraction or is no number. An integer past the carrier is
    /// the size error of every native intermediate (<see cref="CobolSizeError.IntermediateOverflow"/>).</summary>
    private static bool Landed(SetAmountLanding landing, out bool integral)
    {
        if (landing is SetAmountLanding.BeyondCarrier)
            throw CobolSizeError.IntermediateOverflow("a VARYING counter's value exceeds the native Int128 carrier");
        return integral = landing is SetAmountLanding.Integer;
    }
}
