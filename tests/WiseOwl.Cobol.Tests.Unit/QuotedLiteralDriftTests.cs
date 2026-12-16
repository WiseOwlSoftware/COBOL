// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <b>A QUOTED LITERAL'S CLASS IS DECIDED ONCE.</b> The four delimited-literal tokens (STRINGLIT, HEXLIT,
/// NATLIT, BOOLLIT) must not be listed in several grammar rules, nor mapped to a class and a decoder by hand in each binder and the
/// compile-time evaluator beside <see cref="CobolLiteral.ClassOf"/>: a rule with its own token list (<c>allLiteral</c>)
/// misses the operands <c>concatOperand</c> gains. The tokens are the one <c>quotedLiteral</c> rule, read only through
/// <c>Parsing.QuotedLiteral</c>. These tests pin that a token's form is read from its prefix.
/// </summary>
public sealed class QuotedLiteralDriftTests
{
    /// <summary>The class follows the written prefix (§2023:8.3.3.2.1, §2023:8.3.3.4.1, §2023:8.3.3.5.1), and the format is
    /// hexadecimal for <c>X</c>, <c>NX</c> and <c>BX</c> (each class's Format 2 general format), closed or
    /// not: an open literal is still its token's class.</summary>
    [Theory]
    [InlineData("\"AB\"", LiteralClass.Alphanumeric, false)]
    [InlineData("'AB'", LiteralClass.Alphanumeric, false)]
    [InlineData("X\"41\"", LiteralClass.Alphanumeric, true)]
    [InlineData("x'41'", LiteralClass.Alphanumeric, true)]
    [InlineData("N\"AB\"", LiteralClass.National, false)]
    [InlineData("NX\"0041\"", LiteralClass.National, true)]
    [InlineData("B\"01\"", LiteralClass.Boolean, false)]
    [InlineData("BX\"F\"", LiteralClass.Boolean, true)]
    [InlineData("\"AB", LiteralClass.Alphanumeric, false)]
    [InlineData("N\"AB", LiteralClass.National, false)]
    public void FormOfToken_ReadsThePrefix(string token, LiteralClass cls, bool hexadecimal) =>
        Assert.Equal((cls, hexadecimal), CobolLiteral.FormOfToken(token));

    /// <summary>Text that opens no delimiter is no quoted-literal token, and is refused rather than given a class.</summary>
    [Fact]
    public void FormOfToken_RefusesAWord() =>
        Assert.Throws<ArgumentException>(() => CobolLiteral.FormOfToken("ABC"));
}
