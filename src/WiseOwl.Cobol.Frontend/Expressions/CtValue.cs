// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Expressions;

/// <summary>The category of a compile-time value (a compilation-variable value / a compile-time operand result;
/// ISO/IEC 1989:2023 §2023:7.3). Drives the §2023:7.3.8.2 SR1a category-match rule and the §2023:7.3.8.3 GR2 comparison
/// dispatch.</summary>
public enum CtCategory
{
    /// <summary>A numeric value (§2023:7.3.6 arithmetic result or a numeric literal), compared by value.</summary>
    Numeric,
    /// <summary>An alphanumeric literal value (STRING/hex), compared by binary character value.</summary>
    Alphanumeric,
    /// <summary>A national literal value, compared by binary character value.</summary>
    National,
    /// <summary>A boolean value (§2023:7.3.7 / §2023:8.8.2 result or a boolean literal), compared by bit value.</summary>
    Boolean,
    /// <summary>The category of a compilation-variable-name in text that conditional compilation leaves out, where no name stands
    /// for a value (<see cref="CtValue.Unread"/>): no rule about a category is decided of it.</summary>
    Unread,
}

/// <summary>
/// One compile-time value — the result of evaluating a compile-time operand (§2023:7.3.6/§2023:7.3.7 result, or a literal),
/// and the stored value of a compilation variable. Category-tagged so the constant-conditional comparison
/// (§2023:7.3.8.3 GR2) and the SR2 redefinition check (§2023:7.3.11.3) apply the right equality.
/// </summary>
/// <remarks>
/// Record member-wise equality is REPLACED by a hand-written <see cref="Equals(CtValue?)"/> that dispatches on
/// <see cref="Category"/>: Numeric compares <see cref="Number"/> ONLY (so <c>AS 1</c> / <c>AS 01</c> / <c>AS 1.0</c>
/// are the same value and SR2 does not fire on spelling); Alphanumeric/National compare <see cref="Text"/> (binary,
/// length-sensitive); Boolean compares <see cref="Bits"/> by <see cref="BitString"/> value-equality
/// (DESIGN-compile-time-expressions.md §9).
/// </remarks>
public sealed record CtValue
{
    public CtCategory Category { get; }
    /// <summary>The numeric value in the <see cref="CtNumeric"/> carrier (meaningful only for
    /// <see cref="CtCategory.Numeric"/>).</summary>
    public CobolDec Number { get; }
    /// <summary>The character value (meaningful for <see cref="CtCategory.Alphanumeric"/>/<see cref="CtCategory.National"/>;
    /// for Numeric it is the literal the value stands for, as source text — a single literal as written, §2023:7.3.11.4
    /// GR5, or an expression's integer result — and every numeric comparison reads <see cref="Number"/>, never this).</summary>
    public string Text { get; }
    /// <summary>The bit value (meaningful only for <see cref="CtCategory.Boolean"/>).</summary>
    public BitString? Bits { get; }
    /// <summary>The literal AS WRITTEN when the value was written as ONE nonnumeric literal token (<c>X"2A"</c>), else
    /// null (a numeric operand, a boolean expression, an operating-environment PARAMETER value that is not one quoted literal). A DEFINE directive names
    /// "a particular literal value" (§2023:7.3.11.1), and a constant entry FROM the variable is "as if … the text represented
    /// by compilation-variable-name-1 were written" (§2023:13.10.4 GR1), so a rule asking that literal's FORM (a
    /// hexadecimal-alphanumeric literal) reads this; <see cref="Text"/> is decoded and has lost it. Value equality never
    /// reads it: <c>X"41"</c> and <c>"A"</c> are one value (§2023:7.3.11.3 SR2).</summary>
    public string? WrittenLiteral { get; init; }

    /// <summary>False for the operand of a directive that conditional compilation leaves out and that holds a
    /// compilation-variable-name (<see cref="Unread"/>): its category may be known from its form, its value is not.</summary>
    public bool HasValue { get; private init; } = true;

    private CtValue(CtCategory category, CobolDec number, string text, BitString? bits)
    {
        Category = category; Number = number; Text = text; Bits = bits;
    }

    public static CtValue Numeric(CobolDec number, string text) => new(CtCategory.Numeric, number, text, null);
    public static CtValue Alphanumeric(string text) => new(CtCategory.Alphanumeric, default, text, null);
    public static CtValue National(string text) => new(CtCategory.National, default, text, null);
    /// <summary>An operand whose value a compilation-variable-name in left-out text decides. <paramref name="category"/> is the one
    /// its form gives it (an arithmetic expression is numeric, a boolean expression boolean), else
    /// <see cref="CtCategory.Unread"/>.</summary>
    public static CtValue Unread(CtCategory category) => new(category, default, "", null) { HasValue = false };
    public static CtValue Boolean(BitString bits) => new(CtCategory.Boolean, default, "", bits);

    // Numeric equality is VALUE equality (CobolDec.Compare), never the record struct's member-wise (Sig, Exp)
    // equality: 1 and 1.0 are one value with two carrier spellings.
    public bool Equals(CtValue? other) => other is not null && HasValue && other.HasValue && Category == other.Category && Category switch
    {
        CtCategory.Numeric => CobolDec.Compare(Number, other.Number) == 0,
        CtCategory.Boolean => Bits is not null && other.Bits is not null && Bits.Equals(other.Bits),
        _ => string.Equals(Text, other.Text, StringComparison.Ordinal),   // Alphanumeric / National — binary, length-sensitive
    };

    /// <summary>RELATION equality (a cce relation §2023:7.3.8.2 SR1a → §2023:8.8.4.2 / an EVALUATE §2023:7.3.13.4 GR4a match):
    /// numeric by value; boolean per §2023:8.8.4.2.8 (shorter operand RIGHT-zero-extended — NOT length-sensitive);
    /// alphanumeric/national per §2023:7.3.8.3 GR2 (binary, LENGTH-sensitive). Distinct from <see cref="Equals(CtValue?)"/>,
    /// which is the §2023:7.3.11.3 SR2 redefinition equality (boolean length-sensitive).</summary>
    public bool RelationalEquals(CtValue other) => HasValue && other.HasValue && Category == other.Category && Category switch
    {
        CtCategory.Numeric => CobolDec.Compare(Number, other.Number) == 0,
        CtCategory.Boolean => Bits is not null && other.Bits is not null && BitString.EqualExtended(Bits, other.Bits),
        _ => string.Equals(Text, other.Text, StringComparison.Ordinal),
    };

    /// <summary>Whether both categories are known and they differ (§2023:7.3.8.2 SR1a.1; §2023:7.3.13.3 SR11).</summary>
    public bool IsOfAnotherCategoryThan(CtValue other) =>
        Category != other.Category && Category != CtCategory.Unread && other.Category != CtCategory.Unread;

    /// <summary>Whether the category is known and is not numeric (§2023:7.3.8.2 SR1a.2; §2023:7.3.13.3 SR12).</summary>
    public bool IsNonNumeric => Category is not (CtCategory.Numeric or CtCategory.Unread);

    public override int GetHashCode() => Category switch
    {
        CtCategory.Numeric => HashCode.Combine(Category, CtNumeric.ValueHash(Number)),
        CtCategory.Boolean => HashCode.Combine(Category, Bits?.Bits),
        _ => HashCode.Combine(Category, Text),
    };
}
