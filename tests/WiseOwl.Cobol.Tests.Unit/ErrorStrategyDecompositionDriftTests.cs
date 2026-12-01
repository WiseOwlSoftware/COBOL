// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE ERROR STRATEGY IS THE ANTLR OVERRIDE SURFACE, AND EACH CONCERN IT USED TO HOLD HAS ONE HOME (kb/Work PB6453, PB6455,
/// PB6456, PB6457; docs/rearchitecture/DESIGN-architecture-review.md §8.3 (11)). <c>CobolErrorStrategy</c> was a 4,000-line
/// class whose re-simulation engine, offending-position facts, left-statement bookkeeping and hint catalogue shared one
/// private state bag; they are now <c>ResimulationWalk</c>, <c>OffendingPosition</c>, <c>RecoveryLedger</c>,
/// <c>UnitTailDiscard</c> and <c>ParseErrorDiagnoses</c> (declared in the strategy's file until the stored 1985 code reads
/// that name its members there are re-read). These pin the seams: the strategy nests no concern again, and the hint
/// catalogue is the ordered arm table, so a new diagnosis is a row and the structural-hint rule is applied once.
/// </summary>
public sealed class ErrorStrategyDecompositionDriftTests
{
    private static string Parsing(string file) => File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Frontend", "Parsing", file));

    /// <summary>The text of the top-level type <paramref name="type"/> of CobolErrorStrategy.cs, from its declaration to the
    /// next top-level declaration or the end of the file.</summary>
    private static string TypeText(string type)
    {
        string source = Parsing("CobolErrorStrategy.cs");
        var declaration = new Regex(@"^(?:public|internal) (?:sealed |static )*(?:class|enum|record|struct|interface) (\w+)", RegexOptions.Multiline);
        var starts = declaration.Matches(source).ToList();
        int k = starts.FindIndex(m => m.Groups[1].Value == type);
        Assert.True(k >= 0, $"{type} is not declared in CobolErrorStrategy.cs");
        int end = k + 1 < starts.Count ? starts[k + 1].Index : source.Length;
        return source[starts[k].Index..end];
    }

    /// <summary>The strategy declares no nested type but its per-fault verdict (<c>ReportedFault</c>): an engine, a fact
    /// record or a ledger nested in it again is the god class growing back.</summary>
    [Fact]
    public void TheStrategy_NestsNoConcern()
    {
        var nested = new Regex(@"^\s{4}(?:private|internal|public|protected)[^\n;=(]*\b(?:class|struct|record|interface|enum)\s+(\w+)", RegexOptions.Multiline);
        var names = nested.Matches(TypeText("CobolErrorStrategy")).Select(m => m.Groups[1].Value).ToList();
        Assert.Equal(["ReportedFault"], names);
    }

    /// <summary>Every arm method (<c>(Fault fault, List&lt;DiagnosticHint&gt; hints)</c>) is a row of the <c>Arms</c> table
    /// exactly once, and every row names an arm method.</summary>
    [Fact]
    public void EveryDiagnosisArm_IsOneRowOfTheTable()
    {
        string source = TypeText("ParseErrorDiagnoses");
        var arms = Regex.Matches(source, @"private static void (\w+)\(Fault fault, List<DiagnosticHint> hints\)")
            .Select(m => m.Groups[1].Value).ToList();
        int open = source.IndexOf("private static readonly HintArm[] Arms =", StringComparison.Ordinal);
        Assert.True(open >= 0, "the Arms table is gone");
        string table = source[open..source.IndexOf("];", open, StringComparison.Ordinal)];
        var rows = Regex.Matches(table, @"new\(""[^""]+"", (?:true|false), (\w+)\)").Select(m => m.Groups[1].Value).ToList();
        Assert.NotEmpty(arms);
        Assert.Equal(arms.Order(StringComparer.Ordinal), rows.Order(StringComparer.Ordinal));
        Assert.Equal(rows.Count, rows.Distinct(StringComparer.Ordinal).Count());
    }

    /// <summary>A guess stands down before a structural diagnosis in ONE place, the runner (<c>GuessCobolIntent</c>), from
    /// the arm's row: no arm asks <c>HasStructuralHint</c> itself, and the runner adds no hint of its own.</summary>
    [Fact]
    public void TheStructuralRule_IsAppliedOnceByTheRunner()
    {
        string source = TypeText("ParseErrorDiagnoses");
        int runner = source.IndexOf("internal static List<DiagnosticHint> GuessCobolIntent(", StringComparison.Ordinal);
        int end = source.IndexOf("\n    }\n", runner, StringComparison.Ordinal);
        string body = source[runner..end];
        Assert.DoesNotContain("hints.Add(", body);
        Assert.Single(Regex.Matches(body, @"HasStructuralHint\(hints\)"));
        Assert.Single(Regex.Matches(source, @"(?<!bool )HasStructuralHint\(hints\)"));
    }

    /// <summary>A hint's rank is a <c>HintRank</c>, never an integer an arm chose by hand.</summary>
    [Fact]
    public void EveryHint_IsRankedByHintRank()
    {
        string source = TypeText("ParseErrorDiagnoses");
        var literal = new Regex(@"new\((?:new )?Diagnostics\.DiagnosticDescriptors?\.?[\w.]*(?:\([^)]*\))?, -?\d+[,)]");
        Assert.Empty(literal.Matches(source));
    }
}
