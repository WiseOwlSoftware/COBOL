// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The construct registry's edition gate (<see cref="ConstructRegistry.Check"/>, generated from
/// <c>tests/version-matrix/constructs/</c>): the diagnostics it reports at each edition, and the 1985 rule a relaxation
/// row cites at 85.
/// </summary>
public sealed class ConstructRegistryDriftTests
{
    /// <summary>A refusal that says a construct "requires COBOL-2002" or "requires COBOL-2014" cites the text of that edition, which is the
    /// one a reader of the message opens: the clause numbers of COBOL-2023 are others (§2023:11.9.8 is the FLOAT-BINARY clause, which
    /// §2014:11.9.7 prints; §2014:11.9.8 is the FLOAT-DECIMAL clause). At COBOL-85 a row that relaxes a 1985 rule cites that rule instead, and so at 2002
    /// (<see cref="EveryRelaxationRow_CitesIts1985RuleAt85"/>). Asked of every row, at every edition below its introduction.</summary>
    [Fact]
    public void EveryRefusalOfAnIntroduction_CitesTheIntroducingEdition()
    {
        var wrong = new List<string>();
        int asked = 0;
        foreach (var row in TestRepo.ConstructRows())
        {
            string id = row.GetProperty("id").GetString()!;
            var e = ConstructRegistry.Find(id)!;
            if (e.IntroducedIn is not (2002 or 2014)) continue;
            foreach (int edition in new[] { 85, 2002 })
            {
                if (edition >= e.IntroducedIn || edition == 85 && e.Rule1985 is not null || edition == 2002 && e.Rule2002 is not null
                    || e.Window.StatusAt(edition) != ConstructAvailability.NotYetIntroduced) continue;
                asked++;
                var below = new EditionContext(EditionInfo.Of(edition));
                ConstructRegistry.Check(below.Edition, below, id, "the probe");
                string message = Assert.Single(below.Diagnostics);
                if (!message.Contains($"§{e.IntroducedIn}:", StringComparison.Ordinal)
                    || message.Contains("§2023:", StringComparison.Ordinal))
                    wrong.Add($"{id} at {edition}: {message}");
            }
        }
        Assert.True(asked > 200, $"only {asked} refusals were asked");
        Assert.True(wrong.Count == 0, "refusals that do not cite the edition that introduces the construct (write its clause as the row's "
            + "citation2002 or citation2014, then scripts/gen-constructs.ps1):\n  " + string.Join("\n  ", wrong));
    }

    [Theory]
    [InlineData("options-float-binary-2014", 2002, "§2014:11.9.7")]
    [InlineData("options-float-binary-2014", 85, "§2014:11.9.7")]
    [InlineData("allocate-2002", 85, "§2002:14.8.3")]
    public void ARefusal_NamesTheClauseOfTheIntroducingEdition(string id, int edition, string clause)
    {
        var below = new EditionContext(EditionInfo.Of(edition));
        ConstructRegistry.Check(below.Edition, below, id, "the probe");
        Assert.Contains(clause, Assert.Single(below.Diagnostics));
    }

    /// <summary>⛔ A RELAXATION ROW'S 85 REFUSAL CITES THE 1985 RULE (kb/Work PB4950). A row whose catalogue text says it
    /// relaxes a COBOL-85 restriction (its <c>vcr</c> or <c>description</c> names a relaxation or a restriction, or it is the areas
    /// row 7.35) is refused at 85 for breaking a rule the 1985 text HAS, so the edition gate's message there must cite that rule:
    /// through <c>rule1985</c> (<see cref="ConstructDialectStatus.Rule1985"/>) or a §1985 citation already in <c>citation</c>. The
    /// conformance net (<c>EditionCitationNet</c>) lets every edition gate through on its "(targeting COBOL-85)" words, which is how
    /// COBOL0900/3734/3735 cited only §2023 at 85; this is the check that names the row. And a <c>rule1985</c> is a 1985 citation
    /// on a row refused at 85, and from 2002 the message cites the edition that introduces the construct.</summary>
    [Fact]
    public void EveryRelaxationRow_CitesIts1985RuleAt85()
    {
        var relaxation = new System.Text.RegularExpressions.Regex(@"relaxation|restriction|row 7\.35\b",
            System.Text.RegularExpressions.RegexOptions.IgnoreCase);
        var missing = new List<string>();
        int asked = 0;
        foreach (var row in TestRepo.ConstructRows())
        {
            string id = row.GetProperty("id").GetString()!;
            var e = ConstructRegistry.Find(id)!;
            if (e.Rule1985 is { } r)
            {
                Assert.True(r.StartsWith("§1985:", StringComparison.Ordinal), $"{id}: rule1985 '{r}' is not a §1985 citation");
                Assert.True(e.Window.StatusAt(85) == ConstructAvailability.NotYetIntroduced, $"{id}: rule1985 on a row 85 does not refuse");
            }
            string text = (row.TryGetProperty("vcr", out var v) ? v.GetString() : "") + " "
                + (row.TryGetProperty("description", out var d) ? d.GetString() : "");
            if (e.Window.StatusAt(85) != ConstructAvailability.NotYetIntroduced || !relaxation.IsMatch(text)) continue;
            asked++;
            var at85 = new EditionContext(EditionInfo.Of(85));
            ConstructRegistry.Check(at85.Edition, at85, id, "the probe");
            string message = Assert.Single(at85.Diagnostics, m => m.Contains(e.DiagnosticCode, StringComparison.Ordinal)
                || m.Contains("COBOL09", StringComparison.Ordinal));
            if (!message.Contains("§1985:", StringComparison.Ordinal)) missing.Add($"{id}: {message}");
            var at2002 = new EditionContext(EditionInfo.Of(2002));
            ConstructRegistry.Check(at2002.Edition, at2002, id, "the probe");
            if (e.Rule1985 is { } own && e.Window.StatusAt(2002) == ConstructAvailability.NotYetIntroduced)
                Assert.DoesNotContain(at2002.Diagnostics, m => m.Contains(own, StringComparison.Ordinal));
        }
        Assert.True(asked > 0, "no relaxation row was asked: the classifier matched nothing");
        Assert.True(missing.Count == 0, "relaxation rows whose 85 refusal cites no 1985 rule (write the rule the 85 program breaks "
            + "as the row's rule1985, then scripts/gen-constructs.ps1):\n  " + string.Join("\n  ", missing));
    }

    /// <summary>A row that relaxes a rule cites, at each edition below it, that edition's rule: the clause the program breaks and not
    /// the clause that permits the construct later. The rules are quoted from each text (§2002:8.3.1.2.1.2 SR1 "shall be greater than zero
    /// and less than or equal to 160", §2014:13.18.55.2 SR1 "only for an elementary item", §2002:14.8.34.2 SR1 "shall not be subscripted").</summary>
    [Theory]
    [InlineData("zero-length-literal-2014", 85, "§1985:IV.4.2.2.2.1", "§2014:")]
    [InlineData("zero-length-literal-2014", 2002, "§2002:8.3.1.2.1.2 SR1", "§2014:")]
    [InlineData("zero-length-literal-2014", 2002, "§2002:8.3.1.2.3.2 SR1", "§2014:")]
    [InlineData("zero-length-literal-2014", 2002, "§2002:8.3.1.2.4.2 SR1", "§2014:")]
    [InlineData("literal-length-8191-2014", 2002, "§2002:8.3.1.2.1.2 SR1", "§2014:")]
    [InlineData("picture-string-63-2014", 2002, "§2002:13.16.38.2 SR4", "§2014:")]
    [InlineData("search-identifier-1-enclosing-subscript-2023", 2002, "§2002:14.8.34.2 SR1", "§2023:")]
    [InlineData("search-identifier-1-enclosing-subscript-2023", 2014, "§2014:14.9.34.2 SR1", "§2023:")]
    [InlineData("external-type-declaration-2023", 2002, "§2002:13.14.2 SR5", "§2023:")]
    [InlineData("external-type-declaration-2023", 2014, "§2014:13.16.2 SR5", "§2023:")]
    [InlineData("sync-on-group-2023", 2014, "§2014:13.18.55.2 SR1", "§2023:")]
    [InlineData("word-length-63-2023", 2014, "§2014:8.3.1.1", "§2023:")]
    public void ARelaxationRow_CitesTheRuleOfTheEditionInForce(string id, int edition, string rule, string later)
    {
        var below = new EditionContext(EditionInfo.Of(edition));
        ConstructRegistry.Check(below.Edition, below, id, "the probe");
        string message = Assert.Single(below.Diagnostics);
        Assert.Contains(rule, message);
        Assert.DoesNotContain(later, message);
    }

    [Fact]
    public void Check_RoutesVerdicts_OntoTheChannels()
    {
        // NotYetIntroduced → error on BOTH axes (introduction gating is permissive-independent). The
        // EditionContext IS the IDiagnosticSink; its EditionInfo is the targeted edition (P2.4 sink-based Check).
        foreach (bool permissive in new[] { false, true })
        {
            var ed = new EditionContext(EditionInfo.Of(85, permissive));
            ConstructRegistry.Check(ed.Edition, ed, "delete-file-2023", "statement in paragraph M");
            Assert.True(ed.HasErrors, $"introduction gate must fail (permissive={permissive})");
            Assert.Contains(ed.Diagnostics, d => d.Contains("COBOL0900") && d.Contains("COBOL-2023"));
        }

        // Available → silent.
        var ok = new EditionContext(EditionInfo.Of(2023));
        ConstructRegistry.Check(ok.Edition, ok, "allocate-2002", "statement");
        Assert.False(ok.HasErrors);
        Assert.Empty(ok.Warnings);

        // Unregistered id → programming error, loud.
        var bad = new EditionContext(EditionInfo.Of(2023));
        Assert.Throws<ArgumentException>(() => ConstructRegistry.Check(bad.Edition, bad, "no-such-id", "x"));
    }
}
