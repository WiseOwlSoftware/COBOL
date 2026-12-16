// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ A TWO-ARM <c>EditionInfo.Cite</c> / <c>CiteRule</c> CALL GIVES --std 2002 AND 2014 THE §2023 CLAUSE.
/// <para>Each edition stands on its own text (CLAUDE.md rule 1), so a call that names only the 1985 and the §2023 text cites another
/// edition's clause at 2002 and 2014. This test counts the two-arm calls and fails when the count RISES: a new call names its 2002
/// and 2014 clauses (<c>y2002</c>, <c>y2014</c>, each checked with <c>scripts/spec/cite.py --check</c>); filling an existing site
/// lowers <see cref="Baseline"/> in the same change, so the ratchet only tightens until it reaches zero.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class TwoArmCiteRatchetDriftTests
{
    private static readonly TreeScope Sources = new(Under: ["src/"], Kinds: [".cs"]);

    /// <summary>A two-arm call, and a chain call (<c>CiteByChain</c> / <c>CiteRuleByChain</c>), whose one argument is
    /// the §2023 rule and whose 1985 arm the rule lineage derives: it too gives 2002 and 2014 the §2023 clause until the lineage
    /// links those editions (kb/Work PB5256), so it counts as a two-arm call.</summary>
    private static readonly Regex Call = new(@"\.Cite(?:Rule)?(?<chain>ByChain)?\(", RegexOptions.Compiled | RegexOptions.CultureInvariant);

    /// <summary>The two-arm <c>EditionInfo</c> calls on the tree. Only ever lowered: a change that fills a site lowers it in
    /// the same change, and one that removes a call for another reason lowers it too.</summary>
    private const int Baseline = 327;

    /// <summary>The arguments of the call whose opening parenthesis ends at <paramref name="open"/>, as written (a named
    /// argument keeps its name): split at the commas of its own depth, past string literals and nested brackets.</summary>
    private static List<string> ArgumentsAt(string text, int open)
    {
        var args = new List<string>();
        int depth = 0, start = open;
        for (int i = open; i < text.Length; i++)
        {
            char c = text[i];
            if (c == '"')
            {
                for (i++; i < text.Length && text[i] != '"'; i++)
                    if (text[i] == '\\') i++;
                continue;
            }
            if (c is '(' or '[' or '{') depth++;
            else if (c is ')' or ']' or '}')
            {
                if (depth-- == 0)
                {
                    args.Add(text[start..i].Trim());
                    return args;
                }
            }
            else if (c == ',' && depth == 0)
            {
                args.Add(text[start..i].Trim());
                start = i + 1;
            }
        }
        return args;
    }

    /// <summary>Each two-arm call in <paramref name="text"/>, as its line number.</summary>
    internal static IEnumerable<int> TwoArmCalls(string text)
    {
        foreach (Match m in Call.Matches(text))
            if (ArgumentsAt(text, m.Index + m.Length).Count == (m.Groups["chain"].Success ? 1 : 2))
                yield return text.AsSpan(0, m.Index).Count('\n') + 1;
    }

    [Fact]
    public void TheNumberOfTwoArmCiteCalls_NeverRises()
    {
        var files = TrackedTree.Files(Sources).Where(f => !f.EndsWith(".g.cs", StringComparison.Ordinal)).ToList();
        Assert.True(files.Count > 500, $"the source listing found only {files.Count} C# files; it is broken");
        var found = new List<string>();
        foreach (string f in files)
            found.AddRange(TwoArmCalls(File.ReadAllText(Path.Combine(TestRepo.Root, f))).Select(line => $"{f}:{line}"));
        Assert.True(found.Count > 100, $"only {found.Count} two-arm calls found; the scan is broken");
        Assert.True(found.Count <= Baseline,
            $"{found.Count} two-arm Cite/CiteRule calls, the ratchet allows {Baseline}: a call names its 2002 and 2014 clauses "
            + "(y2002:, y2014:), each checked in its own edition (kb/Work PB6488)");
        Assert.True(found.Count >= Baseline, $"{found.Count} two-arm calls remain, below the baseline {Baseline}: lower Baseline to {found.Count}");
    }

    /// <summary>A method named <c>Cite</c>, <c>CiteRule</c>, <c>CiteByChain</c> or <c>CiteRuleByChain</c> declared anywhere but
    /// <c>EditionInfo</c>.</summary>
    private static readonly Regex OtherDeclaration = new(
        @"^\s*(?:(?:public|internal|private|protected|static|sealed|override|virtual|abstract|new|partial)\s+)*(?!(?:return|await|throw|yield|else|case|var)\b)[\w.]+(?:<[\w<>?,.\s\[\]]*>)?\??(?:\[\])?\s+(?:Cite|CiteRule|CiteByChain|CiteRuleByChain)\s*[<(]",
        RegexOptions.Compiled | RegexOptions.CultureInvariant | RegexOptions.Multiline);

    /// <summary>⛔ THE SCAN NAMES <c>EditionInfo</c>'s CALLS BY THEIR METHOD NAME, so no other type may declare one.
    /// A wrapper named <c>Cite</c> taking an edition and one rule (as <c>EcRaiseSite</c> and <c>SpecialNamesBinder</c>'s literal
    /// rules did) is counted as a two-arm call it is not, and the baseline then cannot reach zero.</summary>
    [Fact]
    public void OnlyEditionInfo_DeclaresACiteMethod()
    {
        var files = TrackedTree.Files(Sources).Where(f => !f.EndsWith(".g.cs", StringComparison.Ordinal)).ToList();
        Assert.True(files.Count > 500, $"the source listing found only {files.Count} C# files; it is broken");
        var others = new List<string>();
        bool editionInfoSeen = false;
        foreach (string f in files)
        {
            string text = File.ReadAllText(Path.Combine(TestRepo.Root, f));
            bool isEditionInfo = f.EndsWith("/EditionInfo.cs", StringComparison.Ordinal);
            foreach (Match m in OtherDeclaration.Matches(text))
            {
                if (isEditionInfo) { editionInfoSeen = true; continue; }
                others.Add($"{f}:{text.AsSpan(0, m.Index).Count('\n') + 1}");
            }
        }
        Assert.True(editionInfoSeen, "EditionInfo's own Cite declarations were not found; the declaration scan is broken");
        Assert.True(others.Count == 0, "a method named Cite/CiteRule/CiteByChain/CiteRuleByChain outside EditionInfo makes the two-arm scan "
            + $"count calls that are not EditionInfo's; give it a name of its own: {string.Join(", ", others)}");
    }

    [Theory]
    [InlineData("    public string Cite(EditionInfo edition, EcRaiseRule rule, string sub = \"\")", true)]
    [InlineData("        private string CiteRule(SyntaxRule rule) =>", true)]
    [InlineData("    public string Citation(EditionInfo edition, char item) => edition.Cite(", false)]
    [InlineData("        string cite = site.Citation(ctx.Edition.Edition, EcRaiseRule.Object);", false)]
    [InlineData("    string Cite(EditionInfo e, Rule r);", true)]  // an interface member declares no modifier
    [InlineData("    IReadOnlyList<string> CiteRule(EditionInfo e) => [];", true)]
    [InlineData("    string? Cite<T>(T rule)", true)]
    [InlineData("        return Cite(edition, rule);", false)]
    [InlineData("        string s = edition.Cite(\"a\", \"b\");", false)]
    [InlineData("    /// the formats Cite(x) admits", false)]
    public void TheDeclarationScan_FindsADeclaration(string line, bool expected) => Assert.Equal(expected, OtherDeclaration.IsMatch(line));

    [Theory]
    [InlineData("edition.Cite(\"§1985:VI.5.8.3 SR13\", \"§2023:8.4.3.1.2\")", 1)]
    [InlineData("edition.CiteRule(\"a\", \"b\", \"c\")", 0)]
    [InlineData("edition.Cite(\"a\", \"b\", \"c\", \"d\")", 0)]
    [InlineData("edition.Cite(\"a, b\", F(1, 2))", 1)]   // commas inside a literal or a nested call
    [InlineData("edition.Cite(\"a\", \"b\", y2014: \"d\")", 0)]
    [InlineData("edition.CiteRuleByChain(\"§2023:14.9.43.3 SR4\")", 1)]  // the 1985 arm derived, 2002 and 2014 still the §2023 clause
    public void TheScan_CountsArms(string code, int expected) => Assert.Equal(expected, TwoArmCalls(code).Count());
}
