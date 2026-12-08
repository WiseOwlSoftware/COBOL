// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.IO;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ WHAT A BARE DATA REFERENCE DENOTES IS CLASSIFIED ONCE (kb/Work PB6313; DESIGN-architecture-review §8.3).
/// <para>The operand path (<c>ExpressionBinder.FieldOperand</c>) and the expression path (<c>ExpressionBinder.RefExpr</c>) each
/// spelled the same chain of special forms (a keyword-omitted function, LINAGE-COUNTER, the report writer's registers, an
/// index-name, a literal alias, then name resolution), so a form added to one chain bound in a MOVE operand and fell to
/// "not defined" in a COMPUTE. Both now project <c>ExpressionBinder.ClassifyBareReference</c>; this test refuses a second
/// chain in the file: each report-writer register probe and the LINAGE-COUNTER file lookup is written once, and both
/// projections switch on the classifier.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class BareDataReferenceDriftTests
{
    private static string ExpressionBinderCode()
    {
        string text = File.ReadAllText(Path.Combine(TestRepo.Src("WiseOwl.Cobol.Compiler"), "Binding", "Procedure", "ExpressionBinder.cs"));
        text = Regex.Replace(text, @"/\*.*?\*/", "", RegexOptions.Singleline);
        return Regex.Replace(text, @"//[^\r\n]*", "");
    }

    [Theory]
    [InlineData(@"Rw\.CounterExpr\(")]
    [InlineData(@"Rw\.VaryingExpr\(")]
    [InlineData(@"Counters\.LinageFileOf\(")]
    [InlineData(@"new BareDataReference\.Resolved\(")]
    public void EachProbeOfTheChain_IsWrittenOnce(string probe) =>
        Assert.Single(Regex.Matches(ExpressionBinderCode(), probe));

    [Fact]
    public void BothProjections_SwitchOnTheClassifier() =>
        Assert.Equal(2, Regex.Matches(ExpressionBinderCode(), @"return ClassifyBareReference\(dref\) switch").Count);
}
