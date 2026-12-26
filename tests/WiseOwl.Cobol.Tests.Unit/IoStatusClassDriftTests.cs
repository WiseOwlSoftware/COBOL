// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ ONE TABLE FROM AN I-O STATUS TO ITS CONDITION (kb/Work PB810). Every emitted phrase branch and both
/// generated after-verb hooks decide "is this the at end condition / the invalid key condition / a successful
/// completion" from the status's first character, and that decision is §2023:9.1.13.1's table, written ONCE in
/// the C# back end's <c>Verbs/IoStatusClass.cs</c>. PB810 found the READ arms justifying the same comparison from two
/// different clauses — one of them a rule about a DIFFERENT condition (§2023:9.1.14, invalid key) — because each site
/// wrote its own. The test pins the table's classes to the standard's.</summary>
[Trait("Sweep", "tree")]
public sealed class IoStatusClassDriftTests
{
    /// <summary>The table's three phrase-driving classes, pinned to the values §2023:9.1.13.2, §2023:9.1.13.4 and
    /// §2023:9.1.13.5 give them — and '46' (§2023:9.1.13.7 GR6, a logic error) in none of the phrase classes.</summary>
    [Theory]
    [InlineData("00", true, false, false)]
    [InlineData("04", true, false, false)]
    [InlineData("10", false, true, false)]
    [InlineData("14", false, true, false)]
    [InlineData("23", false, false, true)]
    [InlineData("46", false, false, false)]
    [InlineData("30", false, false, false)]
    public void TheTable_MatchesTheStandardsClasses(string status, bool ok, bool atEnd, bool invalid)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.FileInputOutput);
        // each class test compares the status's first character with the class's own
        bool Holds(Func<EmitBuilder, EmitExpr, EmitExpr> test) =>
            test(b, b.Constant(new PrimitiveType(Primitive.String), status)) is Binary { Op: BinaryOp.Equal, Left: Call, Right: Constant { Value: char first } }
                ? status[0] == first
                : throw new InvalidOperationException("the test is no comparison of the status's first character with a constant");
        Assert.Equal(ok, Holds(IoStatusClass.Successful));
        Assert.Equal(atEnd, Holds(IoStatusClass.AtEnd));
        Assert.Equal(invalid, Holds(IoStatusClass.InvalidKey));
    }
}
