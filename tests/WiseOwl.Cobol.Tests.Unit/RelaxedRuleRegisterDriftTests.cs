// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The register of the rules a compilation need not enforce (<see cref="RelaxedRules"/>) is one table that the compiler, the warning and the
/// documentation read. Section 3.14 of the conformance statement is compared with it by <c>scripts/doc_audits.py</c>, through the facts file
/// (<see cref="DocumentedFactsDriftTests"/>).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RelaxedRuleRegisterDriftTests
{
    /// <summary>The row as section 3.14 prints it.</summary>
    internal static string DocumentedRow(RelaxedRule rule) =>
        $"| `{rule.Id}` | {rule.Rule} | {(rule.Class == RelaxedRuleClass.Clear ? "No option" : "`--permissive`")} | {rule.Accepted} | {char.ToUpperInvariant(rule.Effect[0])}{rule.Effect[1..]} | {rule.StandardForm} |";

    private static IEnumerable<System.Reflection.FieldInfo> Fields =>
        typeof(RelaxedRules).GetFields().Where(f => f.FieldType == typeof(RelaxedRule));

    [Fact]
    public void EveryRowIsListedOnce_WithAnIdOfItsOwn()
    {
        Assert.Equal(Fields.Select(f => ((RelaxedRule)f.GetValue(null)!).Id).Order(StringComparer.Ordinal),
            RelaxedRules.All.Select(r => r.Id).Order(StringComparer.Ordinal));
        Assert.Equal(RelaxedRules.All.Count, RelaxedRules.All.Select(r => r.Id).Distinct(StringComparer.Ordinal).Count());
        Assert.All(RelaxedRules.All, r =>
        {
            Assert.Matches("^[a-z][a-z0-9]*(-[a-z0-9]+)*$", r.Id);
            Assert.NotEmpty(r.Refusals);
            Assert.EndsWith(".", r.Accepted);
            Assert.EndsWith(".", r.Effect);
            Assert.EndsWith(".", r.StandardForm);
        });
    }

    /// <summary>A row that no compiler source outside the register names is a rule the documentation says is relaxed and the compiler enforces.</summary>
    [Fact]
    public void EveryRowIsNamedByTheCompiler()
    {
        string sources = string.Join('\n', new[] { "WiseOwl.Cobol.Compiler", "WiseOwl.Cobol.Frontend" }
            .SelectMany(p => Directory.EnumerateFiles(TestRepo.Src(p), "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Select(File.ReadAllText));
        var named = Regex.Matches(sources, @"\bRelaxedRules\.(\w+)").Select(m => m.Groups[1].Value).ToHashSet(StringComparer.Ordinal);
        Assert.Equal([], Fields.Select(f => f.Name).Except(named, StringComparer.Ordinal));
    }

    /// <summary>The one severity decision, for each row and each option (§2023:4.2.2 asks for a mechanism that indicates the violation, so a use that is
    /// accepted always has its warning).</summary>
    [Fact]
    public void TheSeverityOfARow_IsItsClassAndTheOptions()
    {
        Assert.All(RelaxedRules.All, r =>
        {
            bool clear = r.Class == RelaxedRuleClass.Clear;
            string accepted = clear ? "Refused. Accepted: " : "Refused. Accepted under --permissive: ";
            var flag = EditionFlag.Of(r, 2023);
            (DiagnosticSeverity, string, EditionFlag?) error = (DiagnosticSeverity.Error, "Refused.", flag), warning = (DiagnosticSeverity.Warning, accepted + r.Effect, flag);
            Assert.Equal(clear ? warning : error, EditionSeverityPolicy.Judge(r, EditionInfo.Of(2023), "Refused."));
            Assert.Equal(error, EditionSeverityPolicy.Judge(r, EditionInfo.Of(2023, Acceptance.Strict), "Refused."));
            Assert.Equal(warning, EditionSeverityPolicy.Judge(r, EditionInfo.Of(2023, Acceptance.Permissive), "Refused."));
            Assert.Equal(warning, EditionSeverityPolicy.Judge(r, EditionInfo.Of(2023, compatibility: CompatibilityMode.GnuCobol), "Refused."));
        });
        Assert.Equal((DiagnosticSeverity.Error, "Refused.", null), EditionSeverityPolicy.Judge(null, EditionInfo.Of(2023, compatibility: CompatibilityMode.GnuCobol), "Refused."));
    }

    /// <summary>A mode accepts what <c>--permissive</c> does, and what a mode accepts a strict compilation refuses.</summary>
    [Fact]
    public void AModeIsPermissive_AndNeverStrict()
    {
        Assert.Equal(Acceptance.Permissive, EditionInfo.Of(2023, compatibility: CompatibilityMode.GnuCobol).Acceptance);
        Assert.Throws<ArgumentException>(() => EditionInfo.Of(2023, Acceptance.Strict, CompatibilityMode.GnuCobol));
    }
}
