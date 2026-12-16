// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ REFERENCE MODIFICATION PRESERVES THE CATEGORY (ISO §2023:8.4.3.3.4 GR6).
/// <para>
/// The rule reads: "The unique data item has the same class, category, and usage as that defined for
/// identifier-1, except that: a) the category alphanumeric-edited is considered class and category alphanumeric,
/// b) the category national-edited is considered class and category national, c) the categories numeric and
/// numeric-edited are considered class and category national if the usage is national; otherwise they are
/// considered class and category alphanumeric."
/// </para>
/// <para>
/// It is implemented ONCE: a class-of-place answer that returns alphanumeric unconditionally, or a partial map that
/// preserves national and boolean but flattens a national-usage numeric item, is wrong.
/// </para>
/// <para>
/// These are table-driven over the rule itself rather than through a compiled program on purpose: the effect is
/// currently LATENT (no rule that the §2023:15.3 screen consults today demands class boolean, so the corrected
/// categories change no accepted/rejected verdict yet) and it exists to UNBLOCK the INTEGER-OF-BOOLEAN row.
/// A behavioural golden would therefore pin nothing; the rule is a pure function, so it is tested as one.
/// </para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RefModCategoryDriftTests
{
    private static PicInfo Pic(PicCategory cat, Usage usage = Usage.Display) =>
        new(cat, usage, Length: 8, Digits: 0, Scale: 0, Signed: false);

    /// <summary>GR6 BASE — the category is PRESERVED. These are the arms a copy that always answers alphanumeric lacks, and
    /// boolean is the one that matters for INTEGER-OF-BOOLEAN: a ref-modified boolean item is class BOOLEAN, which is why a naive
    /// screen over an always-alphanumeric answer would reject the standard's own Annex D example
    /// <c>FUNCTION INTEGER-OF-BOOLEAN (bit-item (1:6))</c>.</summary>
    [Theory]
    [InlineData(PicCategory.Alphanumeric)]
    [InlineData(PicCategory.National)]
    [InlineData(PicCategory.Boolean)]
    public void Gr6Base_PreservesTheCategory(PicCategory cat) =>
        Assert.Equal(cat, RefModPlace.CategoryOf(Pic(cat)));

    /// <summary>GR6 c — numeric and numeric-edited are rewritten, and WHICH way depends on the usage.</summary>
    [Theory]
    [InlineData(PicCategory.Numeric, Usage.Display, PicCategory.Alphanumeric)]
    [InlineData(PicCategory.NumericEdited, Usage.Display, PicCategory.Alphanumeric)]
    [InlineData(PicCategory.Numeric, Usage.National, PicCategory.National)]
    [InlineData(PicCategory.NumericEdited, Usage.National, PicCategory.National)]
    public void Gr6c_RewritesNumericByUsage(PicCategory cat, Usage usage, PicCategory expected) =>
        Assert.Equal(expected, RefModPlace.CategoryOf(Pic(cat, usage)));

    /// <summary>⛔ NO REF-MOD RESULT IS EVER CATEGORY NUMERIC — GR6c rewrites numeric away in both directions.
    /// This is what makes the §2023:8.8.1.1 bar on a reference-modified ARITHMETIC operand correct as it stands, so
    /// that screen's verdict stays as it is. Asserted rather than assumed,
    /// because "the arithmetic bar is still right" is exactly the kind of claim that rots silently.</summary>
    [Theory]
    [InlineData(PicCategory.Alphanumeric)]
    [InlineData(PicCategory.Numeric)]
    [InlineData(PicCategory.NumericEdited)]
    [InlineData(PicCategory.National)]
    [InlineData(PicCategory.Boolean)]
    public void NoRefModResult_IsEverNumeric(PicCategory cat)
    {
        Assert.NotEqual(PicCategory.Numeric, RefModPlace.CategoryOf(Pic(cat, Usage.Display)));
        Assert.NotEqual(PicCategory.Numeric, RefModPlace.CategoryOf(Pic(cat, Usage.National)));
    }
}
