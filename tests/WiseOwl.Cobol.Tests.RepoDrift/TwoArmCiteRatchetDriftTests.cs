// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ A TWO-ARM <c>EditionInfo.Cite</c> / <c>CiteRule</c> CALL GIVES --std 2002 AND 2014 THE §2023 CLAUSE (kb/Work PB6488, root of PB5978).
/// <para>Each edition stands on its own text (CLAUDE.md rule 1), so a call that names only the 1985 and the §2023 text cites another
/// edition's clause at 2002 and 2014. This test counts the two-arm calls and fails when the count RISES: a new call names its 2002
/// and 2014 clauses (<c>y2002</c>, <c>y2014</c>, each checked with <c>scripts/spec/cite.py --check</c>); filling an existing site
/// lowers <see cref="Baseline"/> in the same change, so the ratchet only tightens until it reaches zero.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class TwoArmCiteRatchetDriftTests
{
    private static readonly TreeScope Sources = new(Under: ["src/"], Kinds: [".cs"]);

    /// <summary>A two-arm call, and a chain call (<c>CiteByChain</c> / <c>CiteRuleByChain</c>, kb/Work PB6385), whose one argument is
    /// the §2023 rule and whose 1985 arm the rule lineage derives: it too gives 2002 and 2014 the §2023 clause until the lineage
    /// links those editions (kb/Work PB5256, PB5922), so it counts as a two-arm call.</summary>
    private static readonly Regex Call = new(@"\.Cite(?:Rule)?(?<chain>ByChain)?\(", RegexOptions.Compiled | RegexOptions.CultureInvariant);

    /// <summary>The two-arm calls on the tree; only ever lowered (671 when PB6488 landed; PB6452's closed formats cite through
    /// GeneralFormat). Raised once, from 663 to 689, by no new site: kb/Work PB6385 deleted <c>StringUnstringBinder.Sr</c>, a hand
    /// map whose ONE two-arm call stood for the 26 STRING / UNSTRING citations that now each name their rule (24 chain calls, two
    /// by hand), and turned one <c>CiteAt</c> helper pair, which this scan does not read, into a chain call. Lowered to 688 by kb/Work
    /// PB6712: ConditionBinder's class-name arm of a misplaced class word now names §2002:8.8.4.1.3 and §2014:8.8.4.1.3. Lowered to 683
    /// when PB6219's edition-pinned sweep (DeclarationFact, IntrinsicBinder) turned five two-arm calls into pinned ones. Lowered to
    /// 681 by kb/Work PB6851: StringUnstringBinder's two chain calls of STRING's integer rule became one call naming
    /// §2002:14.8.39.2 SR7 and §2014:14.9.39.2 SR8, the source of the rule number the message's words print as well. Lowered to
    /// 680 by kb/Work PB6423: VersionConformancePass's reserved-word report cited §2023:8.9 (the list) through its own two-arm
    /// call, and now prints EditionInfo.ReservedWordProhibitionRule, the one citation of §2023:8.3.2.1 SR1 at every edition.</summary>
    private const int Baseline = 680;

    /// <summary>Each two-arm call in <paramref name="text"/>, as its line number.</summary>
    internal static IEnumerable<int> TwoArmCalls(string text)
    {
        foreach (Match m in Call.Matches(text))
            if (CiteRuleArgumentDriftTests.ArgumentsAt(text, m.Index + m.Length).Count == (m.Groups["chain"].Success ? 1 : 2))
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

    [Theory]
    [InlineData("edition.Cite(\"§1985:VI.5.8.3 SR13\", \"§2023:8.4.3.1.2\")", 1)]
    [InlineData("edition.CiteRule(\"a\", \"b\", \"c\")", 0)]
    [InlineData("edition.Cite(\"a\", \"b\", \"c\", \"d\")", 0)]
    [InlineData("edition.Cite(\"a, b\", F(1, 2))", 1)]   // commas inside a literal or a nested call
    [InlineData("edition.Cite(\"a\", \"b\", y2014: \"d\")", 0)]
    [InlineData("edition.CiteRuleByChain(\"§2023:14.9.43.3 SR4\")", 1)]  // the 1985 arm derived, 2002 and 2014 still the §2023 clause
    public void TheScan_CountsArms(string code, int expected) => Assert.Equal(expected, TwoArmCalls(code).Count());
}
