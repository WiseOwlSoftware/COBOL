// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE ACTIVATION-ARGUMENT OPERAND BRACE IS WRITTEN ONCE, AS <c>expressionArgument</c> (kb/Work PB6437). CALL Format 2's
/// keyword-less and BY CONTENT operand (ISO §2023:14.9.4.2), the INVOKE statement's (§2023:14.9.23.2) and the inline method
/// invocation's argument (§2023:8.4.3.4.2) are one brace: address-identifier, the <c>{boolExprAhead()}?</c>-gated boolean
/// expression, the <c>{!numericLiteralIsLeftOperand()}?</c>-guarded literal and the arithmetic expression, in that measured
/// order (fix-queue PB46: a reordered first cut destroyed the identifier path; kb/Work PB1135: a bare identifier arm read
/// <c>N + 1</c> as two arguments). Five rules once carried five copies of it, so a change to one predicate or a new operand
/// kind applied to some of them would make CALL USING, INVOKE USING and an inline invocation accept different operands for
/// the same list. This pins (1) the brace's order and its two predicates, (2) that no other rule writes the guarded
/// literal arm again, and (3) that every host references the one rule.
/// </summary>
public sealed class ExpressionArgumentDriftTests
{
    private const string Rule = "expressionArgument";

    /// <summary>The hosts of the brace: CALL's keyword-less and BY CONTENT arms, the INVOKE statement's argument (BY CONTENT
    /// and keyword-less) and the inline method invocation's argument.</summary>
    public static TheoryData<string> Hosts => new() { "callArgument", "callByContent", "invokeArgument", "argument" };

    /// <summary>Every parser grammar's rules, line and block comments removed BEFORE a rule is located (a prose comment
    /// may hold a ';'), keyed by rule name, with the file each comes from.</summary>
    private static IReadOnlyList<(string File, string Name, string Body)> Rules()
    {
        var rules = new List<(string, string, string)>();
        string root = Path.Combine(TestRepo.Root, "src", "WiseOwl.Cobol.Frontend", "Grammar");
        foreach (string path in Directory.EnumerateFiles(root, "*.g4", SearchOption.AllDirectories))
        {
            string g4 = Regex.Replace(File.ReadAllText(path), @"/\*.*?\*/", " ", RegexOptions.Singleline);
            g4 = Regex.Replace(g4, @"//[^\r\n]*", " ");
            foreach (Match m in Regex.Matches(g4, @"^(?<name>[a-z][A-Za-z0-9_]*)\s*\r?\n?\s*:(?<body>.*?);",
                         RegexOptions.Multiline | RegexOptions.Singleline))
                rules.Add((Path.GetFileName(path), m.Groups["name"].Value, Regex.Replace(m.Groups["body"].Value, @"\s+", " ").Trim()));
        }
        return rules;
    }

    [Fact]
    public void TheBrace_IsTheFourOperandsInTheMeasuredOrder_WithTheirTwoPredicates()
    {
        var defs = Rules().Where(r => r.Name == Rule).ToList();
        Assert.True(defs.Count == 1, $"`{Rule}` must be defined exactly once; found {defs.Count}");
        string[] alts = defs[0].Body.Split('|').Select(a => a.Trim()).ToArray();
        Assert.Equal(new[]
        {
            "addressIdentifier",
            "{boolExprAhead()}? booleanExpression",
            "{!numericLiteralIsLeftOperand()}? literal",
            "arithmeticExpression",
        }, alts);
    }

    [Fact]
    public void NoOtherRule_WritesTheGuardedLiteralArm()
    {
        // The guarded literal arm is the brace's signature: the numeric-literal guard exists only because the expression
        // arm that follows it subsumes a numeric literal. A rule that writes it again is a second copy of the brace.
        var copies = Rules()
            .Where(r => r.Name != Rule && r.Body.Contains("numericLiteralIsLeftOperand", StringComparison.Ordinal))
            .Select(r => $"{r.File}:{r.Name}")
            .ToList();
        Assert.True(copies.Count == 0,
            $"rule(s) write the activation-argument operand brace again instead of referencing `{Rule}`: "
            + $"{string.Join(", ", copies)} (kb/Work PB6437)");
    }

    [Theory]
    [MemberData(nameof(Hosts))]
    public void EveryHost_ReferencesTheOneBrace(string host)
    {
        var defs = Rules().Where(r => r.Name == host).ToList();
        Assert.True(defs.Count == 1, $"host rule `{host}` must be defined exactly once; found {defs.Count} — if it was renamed, "
            + "move this guard with it");
        Assert.Matches($@"\b{Rule}\b", defs[0].Body);
        Assert.DoesNotContain("boolExprAhead", defs[0].Body, StringComparison.Ordinal);
    }
}
