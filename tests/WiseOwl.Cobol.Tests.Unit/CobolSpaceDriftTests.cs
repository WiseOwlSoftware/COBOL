// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A SPACE IN SOURCE TEXT IS <see cref="CobolSpace"/>'S, AND THE TEXT STAGES NEVER ASK .NET WHAT WHITE SPACE IS.
/// ISO §2023:8.3.5 SR1: "The COBOL character space is a separator" — the only one — and §2023:6.3.6: "A
/// blank line is one that contains only space characters between margin C and margin R". .NET's Unicode
/// <c>White_Space</c> set (<c>char.IsWhiteSpace</c>, a parameterless <c>Trim</c> / <c>TrimStart</c> / <c>TrimEnd</c>,
/// <c>Split()</c>, <c>string.IsNullOrWhiteSpace</c>) adds U+00A0, U+2000–U+200A, U+3000 and more, so a stage that uses it
/// reads two directive operands where the programmer wrote one and discards a line that holds program text.
/// The one predicate serves the COPY / REPLACE, directive-operand and blank-line stages, not the other set. The test
/// below pins the predicate's set.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class CobolSpaceDriftTests
{
    [Fact] // The set itself is the lexer's WS rule: the space and the line feed, and nothing Unicode calls white space.
    public void CobolSpace_IsTheSpaceAndTheLineEnd_AndNotUnicodeWhiteSpace()
    {
        char nbsp = (char)0x00A0, emSpace = (char)0x2003, ideographicSpace = (char)0x3000, nextLine = (char)0x0085;
        Assert.True(CobolSpace.IsSeparator(' ') && CobolSpace.IsSeparator((char)10));
        foreach (char c in new[] { nbsp, emSpace, ideographicSpace, nextLine, (char)9, (char)13, (char)11, (char)12 })
            Assert.False(CobolSpace.IsSeparator(c), $"U+{(int)c:X4} is not the COBOL character space");
        Assert.True(CobolSpace.IsBlank("  " + (char)10 + " "));
        Assert.False(CobolSpace.IsBlank(" " + nbsp + " "));
        Assert.Equal("A" + nbsp + "B", ("  A" + nbsp + "B ").TrimSpaces());
        Assert.Equal(["A" + nbsp + "B", "C"], ("  A" + nbsp + "B   C" + (char)10).SplitSpaces());
    }
}
