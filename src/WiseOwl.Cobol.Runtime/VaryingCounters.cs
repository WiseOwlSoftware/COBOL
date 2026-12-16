// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The value a VARYING clause adds to or moves into its counter (ISO §2023:13.18.64.4 GR3; §2002:13.16.62.3 GR3), landed as the integer the
/// counter is: "an independent temporary integer data item that shall be large enough to contain the maximum expected value" (GR1), so the
/// carrier is <see cref="Int128"/>, the widest native fixed-point carrier. Each arm returns the value's integer part and whether the value was
/// an integer: a noninteger value is the exception condition of the facility that evaluates it, EC-REPORT-VARYING for a report description
/// entry's clause (GR5, raised by <c>CobolReport.VaryingInteger</c>) and EC-VALIDATE-VARYING for a data description entry's (GR6, raised by
/// the VALIDATE statement's own raise site). Either rule leaves the content undefined, and the integer part is the content this
/// implementation gives.
/// </summary>
public static class VaryingCounters
{
    /// <summary>A fixed-point value, unscaled at <paramref name="scale"/>: an integer exactly when its fraction digits are zero.</summary>
    [GeneratedCodeCallable]
    public static Int128 Integer(Int128 unscaled, int scale, out bool integral)
    {
        integral = true;
        if (scale <= 0) return unscaled * Pow10.AsWide(-scale);
        Int128 unit = Pow10.AsWide(scale);
        integral = unscaled % unit == 0;
        return unscaled / unit;   // C# integer division truncates toward zero
    }

    /// <summary>A floating-point value (an expression over a float operand, or a transcendental function): a non-finite value is not an
    /// integer either, and its integer part is zero.</summary>
    [GeneratedCodeCallable]
    public static Int128 Integer(double value, out bool integral)
    {
        if (!double.IsFinite(value)) { integral = false; return 0; }
        double whole = Math.Truncate(value);
        integral = whole == value;
        return (Int128)whole;
    }

    /// <summary>A standard-decimal intermediate (ARITHMETIC IS STANDARD-DECIMAL, §2023:11.9.5.2 GR3): an integer exactly when truncating it and
    /// rounding it away from zero land on the same integer.</summary>
    [GeneratedCodeCallable]
    public static Int128 Integer(CobolDec value, out bool integral)
    {
        Int128 whole = value.ToUnscaledIntermediate(0, CobolRounding.Truncation);
        integral = value.ToUnscaledIntermediate(0, CobolRounding.AwayFromZero) == whole;
        return whole;
    }
}
