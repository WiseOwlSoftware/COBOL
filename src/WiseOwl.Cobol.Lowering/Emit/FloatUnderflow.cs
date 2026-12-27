// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// The one rule for whether a nonzero result that the resultant would hold as zero is a size error, for a resultant with an exponent: a
/// floating-point numeric-edited item or a floating-point usage. Each edition states its own:
/// <list type="bullet">
///   <item>1985 and 2002: never. The size error condition exists "if the absolute value of the result of an arithmetic statement
///     exceeds the largest value that may be contained in the associated resultant data item" (§2002:14.6.4), and no case names a
///     value nearer to zero.</item>
///   <item>2014: §2014:14.7.4 GR4 for a "floating-point numeric-edited data item or is a data item described with a standard
///     floating-point usage", under every mode of arithmetic, and GR5 for every other resultant "of category numeric" while
///     "standard-binary or standard-decimal arithmetic is in effect". The no-phrase rules 5 and 6 set EC-SIZE-TRUNCATION for the
///     same two sets, so the SIZE ERROR phrase changes nothing.</item>
///   <item>2023: §2023:14.7.5 GR4 names every resultant. Without the phrase, rule 5 sets EC-SIZE-TRUNCATION only while rounding is
///     PROHIBITED, which every landing refuses by itself (§2023:14.7.4.3 GR7), so a statement with no phrase stores the zero.</item>
/// </list>
/// A fixed-point resultant is never one: the zero its scale rounds a small value to is the rounded result itself, which the
/// "any applicable rounding specifications" of the rules has made zero before the test (docs/conformance/3/D-FLOAT-UNDERFLOW.md).
/// </summary>
internal static class FloatUnderflow
{
    /// <summary>The answer for one resultant described by <paramref name="receiver"/>; <paramref name="phrase"/> is whether the statement has a
    /// SIZE ERROR phrase.</summary>
    public static bool IsSizeError(EmitContext ctx, PicInfo? receiver, bool phrase)
    {
        int edition = ctx.Data.DialectLevel;
        if (receiver is not { } pic || !pic.IsFloatingPointReceiver
            || !DialectBehaviors.IsActive(DialectBehavior.FloatUnderflowIsSizeError, edition))
            return false;
        if (DialectBehaviors.IsActive(DialectBehavior.FloatUnderflowNeedsSizeErrorPhrase, edition)) return phrase;
        return pic.IsFloatEdited || UsageFamilies.IsStandardFloat(pic.Usage)
            || ctx.CurrentOptions.Arithmetic is ArithmeticMode.StandardBinary or ArithmeticMode.StandardDecimal;
    }
}
