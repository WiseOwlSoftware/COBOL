// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>⛔ THE CHARACTERS A LITERAL STANDS FOR WHERE A FORMAT WRITES 'literal' AND NO RULE GIVES THEM A LENGTH: the name of a program
/// or of a method. "A figurative constant may be used whenever 'literal' appears in a format" (§2023:8.3.3.6.3 SR1; §2014:8.3.1.2.5.2
/// SR1, §2002:8.3.1.2.5.2 SR1, §1985:IV.4.2.2.2.3), unless the literal is restricted to a numeric one or the rule prohibits it. Its
/// length is then §2023:8.3.3.6.4 GR3's: <c>ALL literal-1</c> is as long as literal-1, and every other figurative constant is one
/// character, of the alphanumeric coded character set because the position does not require national characters (GR1).</summary>
internal static class LiteralCharacters
{
    /// <summary>The class and the characters of <paramref name="literal"/>, or null for a numeric literal, for NULL and for an operand that
    /// is no literal.</summary>
    public static (PicCategory Category, string Value)? Of(BoundOperand? literal) => literal switch
    {
        BoundStringLiteral written => (written.Category, written.Value),
        BoundAllLiteral all => (all.Category, all.Literal),
        BoundFigurative figurative => (PicCategory.Alphanumeric, MoveClassifier.FillFor(figurative, PicCategory.Alphanumeric).ToString()),
        _ => null,
    };

    /// <summary>The characters of <paramref name="literal"/> when it is of class alphanumeric or national, or null.</summary>
    public static string? OfCharacterClass(BoundOperand? literal) =>
        Of(literal) is { Category: PicCategory.Alphanumeric or PicCategory.National } characters ? characters.Value : null;
}
