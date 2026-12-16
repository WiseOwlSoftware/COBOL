// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Holds the catalog's ISO §15.x.1 RESULT-TYPE rules to the population the STANDARD gives, derived from the
/// specification rather than from anybody's memory.
/// </summary>
/// <remarks>
/// <para>
/// ⛔ THE DEFECT THIS GUARDS AGAINST WAS FOUND TWICE AND FIXED PARTIALLY BOTH TIMES. Twenty §15 functions have a
/// type that DEPENDS ON THEIR ARGUMENTS — "The type of this function depends on the type of argument-1 as
/// follows", a two-column table in the function's own §15.x.1 clause. The catalog stored ONE SCALAR type, so each
/// such function needed a hand-written exception in <c>IntrinsicBinder</c>. CA25 wrote one covering three names
/// (<c>RuntimeMethod is "UpperCase" or "LowerCase" or "Reverse"</c>); V54 wrote a second covering MAX and MIN.
/// Nothing reminded anyone of the other TEN, and nothing could: a name list has no way to say what it omits.
/// </para>
/// <para>
/// Every one is a SILENT under-rejection — a national result mislabelled alphanumeric walks
/// straight through the §2023:14.9.25.3 Table-16 MOVE guard, so <c>MOVE FUNCTION TRIM(national-item) TO PIC X</c>
/// compiled clean where the standard requires a diagnostic. Eight functions: TRIM, SUBSTITUTE, CONCAT,
/// BASECONVERT and the four FORMATTED-*.
/// </para>
/// <para>
/// ⭐ SO THIS TEST DOES NOT CARRY A LIST. It re-derives the population from <c>specs/ISO_COBOL_2023.md</c> on every
/// run, by the STRUCTURAL key — a markdown table in §15.x.1 whose header names the "Function type" column. A
/// future edition that gives an existing function a result-type table, or adds a function that has one, fails
/// this test until its catalog row declares a rule. That is what makes the next case automatic rather than
/// merely making this case small (CLAUDE.md rule 5).
/// </para>
/// <para>
/// ⚠ Keying on the TABLE and not on the sentence is deliberate: the clauses do not agree on wording. §2023:15.38.1
/// says "depends on the argument type", §2023:15.39.1 "depends on the type of argument-1", §2023:15.18.1 "depends upon the
/// argument types". A first cut of this scanner keyed on the prose and silently found ten of the twenty — the
/// dead-guard failure, inside the guard against a dead lookup.
/// </para>
/// </remarks>
[Trait("Sweep", "tree")]
public sealed class IntrinsicResultTypeDriftTests
{
    private static string CatalogSource() =>
        File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "IntrinsicCatalog.cs"));

    /// <summary>
    /// Every §15 function whose §15.x.1 "General" clause carries a Function-type TABLE — i.e. whose type is a
    /// function of its arguments. Derived from the standard itself, never from a list kept here.
    /// </summary>
    private static Dictionary<string, string> SpecArgumentDependentFunctions()
    {
        string[] lines = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2023.md"));

        // "### 15.39 FORMATTED-DATE function" → clause 15.39 = FORMATTED-DATE
        var names = new Dictionary<string, string>(StringComparer.Ordinal);
        var nameRx = new Regex(@"^### (?<c>15\.\d+) (?<n>[A-Z0-9-]+) function\s*$", RegexOptions.Compiled);
        foreach (string l in lines)
            if (nameRx.Match(l) is { Success: true } m)
                names[m.Groups["c"].Value] = m.Groups["n"].Value;

        Assert.True(names.Count >= 90,
            $"only {names.Count} §15 function headings parsed from the spec — the transcription's heading shape "
            + "changed and this guard has gone blind; fix the regex, do not lower the floor.");

        var generalRx = new Regex(@"^#### (?<c>15\.\d+)\.1 General\s*$", RegexOptions.Compiled);
        var headerRx = new Regex(@"\|\s*\**Function type\**\s*\|", RegexOptions.Compiled | RegexOptions.IgnoreCase);

        var found = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        for (int i = 0; i < lines.Length; i++)
        {
            if (generalRx.Match(lines[i]) is not { Success: true } g) continue;
            string clause = g.Groups["c"].Value;
            bool hasTable = false;
            for (int j = i + 1; j < lines.Length && !lines[j].StartsWith("###", StringComparison.Ordinal)
                                                 && !lines[j].StartsWith("#### ", StringComparison.Ordinal); j++)
                if (headerRx.IsMatch(lines[j])) { hasTable = true; break; }
            if (hasTable && names.TryGetValue(clause, out string? fn))
                found[fn] = clause + ".1";
        }
        return found;
    }

    /// <summary>Every catalog row, as (function, declared result rule — "Fixed" when the column is omitted).</summary>
    private static List<(string Name, string Rule)> CatalogRows()
    {
        var rx = new Regex(
            """Add\(new\("(?<n>[A-Z0-9-]+)",\s*IntrinsicType\.\w+,(?<body>[^;]*?)\)\);""",
            RegexOptions.Compiled);
        var ruleRx = new Regex(@"Result:\s*IntrinsicResultRule\.(?<r>\w+)", RegexOptions.Compiled);
        var rows = new List<(string, string)>();
        foreach (Match m in rx.Matches(CatalogSource()))
        {
            string body = m.Groups["body"].Value;
            rows.Add((m.Groups["n"].Value,
                      ruleRx.Match(body) is { Success: true } r ? r.Groups["r"].Value : "Fixed"));
        }
        return rows;
    }

    /// <summary>
    /// ⛔ THE CENTRAL ASSERTION, and the one that is impossible to satisfy with a hand-maintained list: every
    /// function the STANDARD gives an argument-dependent type declares a rule other than Fixed.
    /// </summary>
    [Fact]
    public void EveryFunctionWithASpecResultTypeTable_DeclaresARule()
    {
        var spec = SpecArgumentDependentFunctions();
        var rows = CatalogRows().ToDictionary(r => r.Name, r => r.Rule, StringComparer.OrdinalIgnoreCase);

        var missing = spec
            .Where(kv => rows.TryGetValue(kv.Key, out string? rule) && rule == "Fixed")
            .Select(kv => $"{kv.Key} ({kv.Value})")
            .OrderBy(s => s, StringComparer.Ordinal)
            .ToList();

        Assert.True(missing.Count == 0,
            "these §15 functions carry a RESULT-TYPE TABLE in the standard but their IntrinsicCatalog row still "
            + $"declares IntrinsicResultRule.Fixed: [{string.Join(", ", missing)}]. Their type DEPENDS ON THEIR "
            + "ARGUMENTS, so a scalar mislabels every call that selects another row of the table — silently, "
            + "because a mislabelled national result passes the §2023:14.9.25.3 Table-16 MOVE guard instead of being "
            + "rejected by it. Add the Result: column; do not add a name to a list in the binder (PB15).");
    }

    /// <summary>
    /// The converse, and the reason this cannot rot in the other direction: a row may not claim an
    /// argument-dependent rule the standard does not give it. An invented rule REJECTS LEGAL SOURCE, which
    /// CLAUDE.md rule 4 forbids outright — the same asymmetry <c>IntrinsicArgumentRules</c> documents.
    /// </summary>
    [Fact]
    public void NoRowClaimsARule_TheStandardDoesNotGiveIt()
    {
        var spec = SpecArgumentDependentFunctions();
        var invented = CatalogRows()
            .Where(r => r.Rule != "Fixed" && !spec.ContainsKey(r.Name))
            .Select(r => $"{r.Name} → {r.Rule}")
            .OrderBy(s => s, StringComparer.Ordinal)
            .ToList();

        Assert.True(invented.Count == 0,
            $"catalog row(s) declare an argument-dependent result rule with no §15.x.1 result-type table behind "
            + $"it: [{string.Join(", ", invented)}]. Either the standard grew a table this scanner cannot see "
            + "(fix the scanner) or the rule is a guess (delete it).");
    }
}
