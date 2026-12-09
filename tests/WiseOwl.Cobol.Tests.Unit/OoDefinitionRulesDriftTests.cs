// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using Antlr4.Runtime.Atn;
using System.IO;
using System.Linq;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE OO DATA-DIVISION PLACEMENT TABLE IS TOTAL AND IS THE ONLY JUDGE (kb/Work PB1251). Which sections of a data
/// division a method, factory or instance definition may carry is <c>OoDefinitionRules</c>'s one table; this pins its
/// shape: (1) every (data-bearing definition kind × data-division section) cell answers — admitted, or the clause that
/// refuses it — so a section added to the grammar or a definition kind added to the table cannot leave a silent cell;
/// (2) the table's section list is exactly the grammar's <c>dataDivision</c> alternatives; (3) the table's verdicts are
/// the standard's (§2023:13.4.3, §2023:13.5.3, §2023:13.6.3, §2023:13.7.3, §2023:13.8.3, §2023:13.9.3 SR1 — each citation run through
/// <c>cite.py --check</c>); (4) no site spells a placement refusal of its own: the method arm of
/// <c>OoDataBinder.BindMethodData</c> and the class driver ask the table, and nothing raises
/// <c>COBOL1519</c> by literal code; (5) the same screen's GLOBAL-clause walk (§2023:13.18.27.3 SR4, kb/Work PB1045)
/// knows every grammar rule that carries the clause, and is the only reporter of <c>COBOL1520</c>.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class OoDefinitionRulesDriftTests
{
    [Fact]
    public void EveryDefinitionKindAndSection_HasAVerdict()
    {
        foreach (var kind in OoDefinitionRules.DataBearingKinds)
            foreach (var section in Enum.GetValues<OoDataSection>())
            {
                var ex = Record.Exception(() => OoDefinitionRules.RefusedBy(kind, section));
                Assert.True(ex is null, $"{kind} x {section} has no verdict in OoDefinitionRules: {ex?.Message}");
            }
    }

    [Fact]
    public void EverySection_HasItsOwnNameAndPlacementPhrase()
    {
        var names = new HashSet<string>();
        foreach (var section in Enum.GetValues<OoDataSection>())
        {
            Assert.True(names.Add(OoDefinitionRules.SectionName(section)), $"{section} shares a name");
            Assert.False(string.IsNullOrEmpty(OoDefinitionRules.AdmittedIn(section)));
        }
        Assert.Equal("COMMUNICATION SECTION", OoDefinitionRules.SectionName(OoDataSection.Communication));
        Assert.Contains("program definition", OoDefinitionRules.AdmittedIn(OoDataSection.Communication));
    }

    [Theory]
    [InlineData("Method", "§2002:10.5.2 SR4")]
    [InlineData("Factory", "§2002:A")]
    [InlineData("Instance", "§2002:A")]
    public void TheCommunicationSection_IsRefusedByThe2002Rule(string kind, string clause) =>
        Assert.Equal(clause, OoDefinitionRules.RefusedBy(Enum.Parse<OoDefinition>(kind), OoDataSection.Communication));

    [Fact]
    public void TheTablesSections_AreTheGrammarsDataDivisionSections()
    {
        var grammar = typeof(CobolParserCore.DataDivisionContext)
            .GetMethods(System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Instance
                        | System.Reflection.BindingFlags.DeclaredOnly)
            .Where(m => m.GetParameters().Length == 0 && m.Name.EndsWith("Section", StringComparison.Ordinal))
            .Select(m => m.Name.ToLowerInvariant())
            .Order().ToList();
        var table = Enum.GetNames<OoDataSection>()
            .Select(n => n switch { "WorkingStorage" => "workingstorage", "LocalStorage" => "localstorage", _ => n.ToLowerInvariant() } + "section")
            .Order().ToList();
        Assert.Equal(grammar, table);
    }

    [Theory]
    // Method definition: LOCAL-STORAGE and LINKAGE only (§2023:13.6.3 SR1, §2023:13.7.3 SR1); the other four are refused.
    [InlineData("Method", "File", "§2023:13.4.3 SR1")]
    [InlineData("Method", "WorkingStorage", "§2023:13.5.3 SR1")]
    [InlineData("Method", "LocalStorage", null)]
    [InlineData("Method", "Linkage", null)]
    [InlineData("Method", "Report", "§2023:13.8.3 SR1")]
    [InlineData("Method", "Screen", "§2023:13.9.3 SR1")]
    // Factory and instance definitions: the four "only in a factory or instance" sections; no LOCAL-STORAGE or LINKAGE.
    [InlineData("Factory", "File", null)]
    [InlineData("Factory", "WorkingStorage", null)]
    [InlineData("Factory", "LocalStorage", "§2023:13.6.3 SR1")]
    [InlineData("Factory", "Linkage", "§2023:13.7.3 SR1")]
    [InlineData("Factory", "Report", null)]
    [InlineData("Factory", "Screen", null)]
    [InlineData("Instance", "File", null)]
    [InlineData("Instance", "WorkingStorage", null)]
    [InlineData("Instance", "LocalStorage", "§2023:13.6.3 SR1")]
    [InlineData("Instance", "Linkage", "§2023:13.7.3 SR1")]
    [InlineData("Instance", "Report", null)]
    [InlineData("Instance", "Screen", null)]
    public void TheVerdicts_AreTheStandards(string kind, string section, string? refusedBy) =>
        Assert.Equal(refusedBy, OoDefinitionRules.RefusedBy(Enum.Parse<OoDefinition>(kind), Enum.Parse<OoDataSection>(section)));

    [Fact]
    public void NoSiteSpellsAPlacementRefusalOfItsOwn()
    {
        string oo = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "OoDataBinder.cs"));
        Assert.Contains("OoDefinitionRules.Screen(OoDefinition.Method", oo);
        string driver = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Oo", "OoDriver.cs"));
        Assert.Contains("OoDefinitionRules.Screen(OoDefinition.Factory", driver);
        Assert.Contains("OoDefinitionRules.Screen(OoDefinition.Instance", driver);
        foreach (string file in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
                     .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")
                                 && !f.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}")))
            Assert.False(File.ReadAllText(file).Contains("\"COBOL1519\"", StringComparison.Ordinal),
                $"{file} raises COBOL1519 by literal code — the placement family is DiagnosticCatalog.OoDataDivisionPlacement, asked only through OoDefinitionRules.Screen");
    }

    /// <summary>kb/Work PB1045, PB2724 — §2023:13.18.27.3 SR4 ("The GLOBAL clause shall not be specified in a factory
    /// definition, an instance definition, or a method definition") is asked of every entry SR1 lets carry the clause
    /// because <c>OoDefinitionRules.GlobalClauseSites</c> IS the grammar's list of the rules that reference the ONE
    /// <c>globalClause</c> rule. Two halves: (1) the GLOBAL token is matched by <c>globalClause</c> alone (less the USE
    /// statement, whose GLOBAL is the declarative's PHRASE, §2023:14.9.49.2, not this clause), so
    /// no entry spells the clause a second time (a fused FD rule once hid the EXTERNAL AS asymmetry, kb/Work PB511);
    /// (2) the table's hosts are exactly the rules whose ATN calls <c>globalClause</c>, so a GLOBAL clause added to any
    /// entry's grammar turns this red until it has a row and the SR4 walk cannot silently miss it the way the constant
    /// entry was missed.</summary>
    [Fact]
    public void TheGlobalClauseSites_AreTheGrammarsGlobalClauseHosts()
    {
        var atn = CobolParserCore._ATN;
        var transitions = atn.states
            .Where(s => s is not null)
            .SelectMany(s => Enumerable.Range(0, s.NumberOfTransitions).Select(i => (State: s, Transition: s.Transition(i))))
            .ToList();
        var spellers = transitions
            .Where(x => x.Transition.Label is { } label && label.Contains(CobolParserCore.GLOBAL))
            .Select(x => CobolParserCore.ruleNames[x.State.ruleIndex])
            .Where(rule => rule != "useStatement")
            .Distinct().ToList();
        Assert.Equal(["globalClause"], spellers);
        var hosts = transitions
            .Where(x => x.Transition is RuleTransition call && call.target.ruleIndex == CobolParserCore.RULE_globalClause)
            .Select(x => CobolParserCore.ruleNames[x.State.ruleIndex])
            .Distinct().Order(StringComparer.Ordinal).ToList();
        var table = OoDefinitionRules.GlobalClauseSites
            .Select(site => char.ToLowerInvariant(site.Host.Name[0]) + site.Host.Name[1..^"Context".Length])
            .Order(StringComparer.Ordinal).ToList();
        Assert.Equal(hosts, table);
        // SR1's items, each named once: a) constant, b) data description, c) screen description, d) file description,
        // e) report description.
        Assert.Equal(["a)", "b)", "c)", "d)", "e)"], OoDefinitionRules.GlobalClauseSites.Select(s => s.Sr1Item).Order(StringComparer.Ordinal));
    }

    /// <summary>The GLOBAL clause's SR4 refusal has ONE reporter (kb/Work PB1045): the class arm in <c>OoDriver</c> and
    /// the method arm in <c>OoDataBinder.BindMethodData</c> each spelled it, and each missed a different entry kind.</summary>
    [Fact]
    public void NoSiteSpellsTheGlobalRefusalOfItsOwn()
    {
        foreach (string file in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
                     .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")
                                 && !f.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}")))
            Assert.False(File.ReadAllText(file).Contains("\"COBOL1520\"", StringComparison.Ordinal),
                $"{file} raises COBOL1520 by literal code — it is DiagnosticCatalog.GlobalInOoDefinition, reported only by OoDefinitionRules.Screen");
    }
}
