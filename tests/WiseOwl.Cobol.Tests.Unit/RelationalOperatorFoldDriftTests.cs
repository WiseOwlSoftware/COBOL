// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A WRITTEN RELATIONAL OPERATOR IS FOLDED ONCE, BY RelationalOperators.Of OVER comparisonOperator's TOKEN TYPES, NEVER FROM ITS TEXT (kb/Work PB6334).
/// <para>The procedure division (<c>ConditionBinder.MapOperator</c>) and the <c>&gt;&gt;IF</c> evaluator
/// (<c>CompileTimeExpressionEvaluator.MapOperator</c>) each stripped <c>IS</c> / <c>THAN</c> / <c>TO</c> from
/// <c>GetText()</c> and searched the rest for <c>NOT</c>, <c>GREATER</c> and <c>OREQUAL</c>, in two layers with two
/// negation tables. A third copy would answer differently the first time the grammar's alternatives change.
/// <see cref="RelationalOperatorFoldTests"/> pins the fold's answers.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RelationalOperatorFoldDriftTests
{
    private static readonly TreeScope Sources = new(Under: ["src/"], Kinds: [".cs"]);

    /// <summary>The marks of a text fold: the stripped noise word, the searched relation words, or the deleted name.</summary>
    private const string TextFold = @"\.Replace\(\s*""THAN""|Contains\(\s*""OREQUAL""|Contains\(\s*""GREATER""|\bMapOperator\s*\(";

    [Fact]
    public void NoSourceFile_FoldsARelationalOperatorFromItsText()
    {
        var scrapes = TrackedTree.Files(Sources)
            .Where(f => Regex.IsMatch(File.ReadAllText(TestRepo.Within("src/", f)), TextFold))
            .ToList();
        Assert.True(scrapes.Count == 0,
            "a relational operator is folded by RelationalOperators.Of over comparisonOperator's token types (kb/Work PB6334); "
            + "these files fold one from its text: " + string.Join(", ", scrapes));
    }

    /// <summary>The scan's failure branch, fired once on the deleted scrape's own text.</summary>
    [Fact]
    public void TheScan_ActuallyMatches_TheDeletedScrape()
        => Assert.Matches(TextFold,
            "string t = raw.ToUpperInvariant().Replace(\"IS\", \"\").Replace(\"THAN\", \"\"); bool o = t.Contains(\"OREQUAL\");");
}
