// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;


/// <summary>The host reading of an integer literal TEXT: the value of an optional sign and decimal digits, saturated at what the compiler lays
/// out in a .NET object (<see cref="HostLimit"/>). The slots of an <c>integer-n</c> and their rules are <c>IntegerOperandRules</c>, which reads this.</summary>
internal static class HostIntegers
{
    /// <summary>The largest <c>integer-n</c> value the compiler binds into its own model: an <see cref="int"/>,
    /// because every such operand sizes, counts or positions something the compiler lays out in a .NET object
    /// (a table, a record, a page, a line, a character set), and none of those can exceed it.</summary>
    internal const int HostLimit = int.MaxValue;

    /// <summary>The one reader of the TEXT of a COBOL integer literal, an optional sign and decimal digits
    /// (§2023:8.3.3.3.2: "An integer literal is a fixed-point numeric literal that contains no decimal point"; the
    /// signed forms a few operands admit), reached from a token, a constant's integer text or an expression's
    /// source text rather than an <c>integerLiteral</c> node. It separates the two questions a
    /// bare <c>int.TryParse</c> would conflate: "is this an integer literal?" (the return value) and "what is its value
    /// in the host model?" (<paramref name="value"/>, saturated at <see cref="HostLimit"/>, at int.MinValue for a
    /// negative literal, the Format 2 VALUE subscript floor, like
    /// <c>IntegerOperandRules.HostValue</c>, so a range rule downstream still finds it out of range;
    /// a diagnostic quotes the literal's own TEXT, never the saturated number). A bare <c>TryParse</c> answers "not an
    /// integer" for an 11-digit literal, and each site would then take another branch: an integer constant-name would be
    /// refused as "not an INTEGER constant-name", a reference-modification literal as "not an integer literal", a
    /// 31-digit CURRENCY SIGN literal as not numeric. A site whose integer sizes or positions something the compiler
    /// lays out asks for <c>saturated</c> and raises COBOL2427 (<c>IntegerOperandRules.BeyondLimit</c>): handing the
    /// saturated bound on would have the layout allocate it.</summary>
    internal static bool TryHostValue(string text, out int value) => TryHostValue(text, out value, out _);

    /// <summary>The <c>long</c> twin of <see cref="TryHostValue(string, out int, out bool)"/> for an integer literal
    /// used as a run-time POSITION (a subscript or a reference-modifier position): the position
    /// intakes take a <c>long</c> (<c>CobolNum.Position</c> saturates there), so the literal is read at that width and
    /// saturates at <see cref="long.MaxValue"/> / <see cref="long.MinValue"/>, still out of every table's and item's
    /// range, so the range rules downstream find it so.</summary>
    internal static bool TryHostPosition(string text, out long value, out bool saturated)
    {
        value = 0;
        saturated = false;
        int digitsFrom = text.Length > 0 && text[0] is '+' or '-' ? 1 : 0;
        if (digitsFrom == text.Length) return false;
        for (int i = digitsFrom; i < text.Length; i++)
            if (!char.IsAsciiDigit(text[i])) return false;
        if (long.TryParse(text, System.Globalization.NumberStyles.AllowLeadingSign,
                System.Globalization.CultureInfo.InvariantCulture, out long v))
            value = v;
        else
        {
            saturated = true;
            value = text[0] == '-' ? long.MinValue : long.MaxValue;
        }
        return true;
    }

    /// <inheritdoc cref="TryHostValue(string, out int)"/>
    /// <param name="text">The integer as the source writes it: an optional sign, then decimal digits.</param>
    /// <param name="value">The integer, or the host type's nearest bound when it does not fit; 0 when
    /// <paramref name="text"/> is no integer.</param>
    /// <param name="saturated">True when the literal's value lies outside the host range and
    /// <paramref name="value"/> is the saturated bound: the fact a site that substitutes a CONSTANT for an
    /// <c>integer-n</c> needs to raise the <see cref="HostLimit"/> diagnostic the literal itself would get.</param>
    internal static bool TryHostValue(string text, out int value, out bool saturated)
    {
        value = 0;
        saturated = false;
        int digitsFrom = text.Length > 0 && text[0] is '+' or '-' ? 1 : 0;
        if (digitsFrom == text.Length) return false;
        for (int i = digitsFrom; i < text.Length; i++)
            if (!char.IsAsciiDigit(text[i])) return false;
        if (int.TryParse(text, System.Globalization.NumberStyles.AllowLeadingSign,
                System.Globalization.CultureInfo.InvariantCulture, out int v))
            value = v;
        else
        {
            saturated = true;
            value = text[0] == '-' ? int.MinValue : HostLimit;
        }
        return true;
    }
}
