// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A NUMERIC LITERAL THE PROGRAM WROTE KEEPS THE PROGRAM'S DECIMAL SEPARATOR — ONE PRODUCER.
/// ISO §2023:14.9.11.4 GR1 leaves the conversion of a literal to the device to the implementor (CONFORMANCE.md DOC-A.1-56:
/// the literal as written), and §2023:12.3.7.4 GR14a makes the comma the character "written in numeric literals to represent
/// the decimal separator" under DECIMAL-POINT IS COMMA. The bound literal therefore carries two spellings: <c>Text</c>,
/// the canonical dot-decimal value every numeric decoder reads, and <c>DecimalSeparator</c>, from which its character image
/// is built. A producer that builds the node from <c>CheckLiteral</c>'s text and forgets the separator prints
/// <c>DISPLAY 1,5</c> as <c>1.5</c>; so the two producers (the operand and the expression-tier literal) are the only
/// callers of <c>CheckLiteral</c>, and each sets the separator.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class NumericLiteralImageDriftTests
{
    private static string Binding(params string[] path) => TestRepo.Src(["WiseOwl.Cobol.Compiler", "Binding", .. path]);

    /// <summary>The image of a literal whose VALUE is zero shows '+' for a written '-' (GnuCOBOL 3.2.0
    /// default and cobol2014, DOC-A.1-56), in either separator; the value text and every non-zero literal are untouched.</summary>
    [Theory]
    [InlineData("-0", '.', "+0")]
    [InlineData("-00", '.', "+00")]
    [InlineData("-0.0", '.', "+0.0")]
    [InlineData("-0.00", '.', "+0.00")]
    [InlineData("-.0", '.', "+.0")]
    [InlineData("-0.0", ',', "+0,0")]
    [InlineData("-.0", ',', "+,0")]
    [InlineData("+0", '.', "+0")]
    [InlineData("0.0", '.', "0.0")]
    [InlineData("-5", '.', "-5")]
    [InlineData("-0.5", '.', "-0.5")]
    [InlineData("-10", '.', "-10")]
    [InlineData("-0.5", ',', "-0,5")]
    public void TheLiteralImage_OfANegativeZero_ShowsAPlus_AndNothingElseChanges(string text, char separator, string image)
    {
        var literal = new BoundNumericLiteral(text) { DecimalSeparator = separator };
        Assert.Equal(image, literal.Image);
        Assert.Equal(text, literal.Text);
    }
}
