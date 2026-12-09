// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ A RULE CITATION NAMES A RULE AT EVERY EDITION: NO CALL OF <c>EditionInfo.CiteRule</c> PASSES AN EMPTY EDITION TEXT (kb/Work
/// PB6175, PB4950).
/// <para><c>CiteRule(y1985, later, y2002, y2014)</c> prints the rule of the edition compiled at, so an empty argument prints an
/// empty citation, <c>()</c>, at that edition: the >>TURN repetition messages did so at <c>--std 85</c>. Where an edition has no
/// such rule because it lacks the construct, the caller asks <c>EditionInfo.CiteRuleFrom2002</c> (the introducing edition's
/// rule stands for COBOL-85, whose construct gate refuses the construct) or, as the >>TURN stage does below COBOL-2002, does
/// not report the message at all. <c>EditionInfo.Cite</c>, which chooses message TEXT, may still choose an empty phrase.</para>
/// <para>EVERY CITATION A CALL WRITES FOR AN EDITION IS THAT EDITION'S OWN RULE (kb/Work PB6219, the PB4950 rule). The argument a
/// call writes for an edition is printed at that edition and no other, so a citation there that names another edition's rule
/// (<c>CiteRule("§2023:12.4.5.2 SR7", ...)</c> for COBOL-85) sends the reader of a <c>--std 85</c> diagnostic to a rule of a different
/// standard. <see cref="MisplacedEditionCitations"/> reads each call's constant citation (a text that begins with <c>§</c>) and asks
/// that it begin with the edition its parameter stands for; an edition with no rule of its own passes the introducing edition's,
/// through <c>CiteRuleFrom2002</c> or <c>CiteRuleFrom2014</c>, whose first parameter names that edition.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class CiteRuleArgumentDriftTests
{
    private static readonly TreeScope Sources = new(Under: ["src/"], Kinds: [".cs"]);

    private static readonly Regex Call = new(@"\bCiteRule(?:From\d{4})?\(", RegexOptions.Compiled | RegexOptions.CultureInvariant);

    /// <summary>The arguments of the call whose opening parenthesis ends at <paramref name="open"/>, as written (a named
    /// argument keeps its name): split at the commas of its own depth, past string literals and nested brackets.</summary>
    internal static List<string> ArgumentsAt(string text, int open)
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

    /// <summary>Whether a written argument is an empty text: <c>""</c>, <c>$""</c> or <c>string.Empty</c>, named or not.</summary>
    internal static bool IsEmptyText(string argument)
    {
        string value = Regex.Replace(argument, @"^\w+\s*:\s*", "");
        return value is "\"\"" or "$\"\"" or "string.Empty" or "String.Empty";
    }

    /// <summary>Each call in <paramref name="text"/> with an empty edition text, as its line number.</summary>
    internal static IEnumerable<int> EmptyArgumentCalls(string text)
    {
        foreach (Match m in Call.Matches(text))
            if (ArgumentsAt(text, m.Index + m.Length).Any(IsEmptyText))
                yield return text.AsSpan(0, m.Index).Count('\n') + 1;
    }

    /// <summary>The edition each parameter of a citing method stands for, in order; COBOL-85's text is <c>§1985:</c> (or its 1989
    /// amendment <c>§1989:</c>).</summary>
    private static readonly Dictionary<string, string[]> SlotEditions = new(StringComparer.Ordinal)
    {
        ["Cite"] = ["1985", "2023", "2002", "2014"],
        ["CiteRule"] = ["1985", "2023", "2002", "2014"],
        ["CiteRuleFrom2002"] = ["2002", "2023", "2014"],
        ["CiteFrom2002"] = ["2002", "2023", "2014"],
        ["CiteRuleFrom2014"] = ["2014", "2023"],
        ["CiteFrom2014"] = ["2014", "2023"],
        ["CiteRuleRemoved2014"] = ["1985", "2002", "2014"],
        ["CiteRemoved2014"] = ["1985", "2002", "2014"],
    };

    private static readonly Regex Citing = new(@"\b(Cite(?:Rule)?(?:From\d{4}|Removed\d{4})?)\(", RegexOptions.Compiled | RegexOptions.CultureInvariant);

    private static readonly Regex LeadingCitation = new(@"^\$?""§(\d{4}):", RegexOptions.Compiled | RegexOptions.CultureInvariant);

    private static readonly Regex NamedArgument = new(@"^(\w+)\s*:\s*", RegexOptions.Compiled | RegexOptions.CultureInvariant);

    /// <summary>Each citing call in <paramref name="text"/> with a constant citation under another edition's parameter, as
    /// <c>line: method slot edition wrote §other</c>. A named argument (<c>y2002:</c>, <c>later:</c>) takes its slot by name.</summary>
    internal static IEnumerable<string> MisplacedEditionCitations(string text)
    {
        foreach (Match m in Citing.Matches(text))
        {
            string method = m.Groups[1].Value;
            if (!SlotEditions.TryGetValue(method, out string[]? slots)) continue;
            var args = ArgumentsAt(text, m.Index + m.Length);
            for (int i = 0; i < args.Count; i++)
            {
                string arg = args[i];
                int slot = i;
                Match named = NamedArgument.Match(arg);
                if (named.Success)
                {
                    slot = Array.IndexOf(slots, named.Groups[1].Value switch
                    {
                        "y1985" => "1985",
                        "y2002" => "2002",
                        "y2014" => "2014",
                        "later" => "2023",
                        _ => "",
                    });
                    arg = arg[named.Length..];
                }
                if (slot < 0 || slot >= slots.Length) continue;
                Match lead = LeadingCitation.Match(arg);
                if (!lead.Success) continue;
                string want = slots[slot], got = lead.Groups[1].Value;
                if (got == want || (want == "1985" && got == "1989")) continue;
                yield return $"{text.AsSpan(0, m.Index).Count('\n') + 1}: {method} slot {want} wrote §{got}";
            }
        }
    }

    [Fact]
    public void NoCiteCall_PassesAnotherEditionsRuleAsAnEditionText()
    {
        var files = TrackedTree.Files(Sources).Where(f => !f.EndsWith(".g.cs", StringComparison.Ordinal)).ToList();
        Assert.True(files.Count > 500, $"the source listing found only {files.Count} C# files; it is broken");
        int calls = 0;
        var found = new List<string>();
        foreach (string f in files)
        {
            string text = File.ReadAllText(Path.Combine(TestRepo.Root, f));
            calls += Citing.Matches(text).Count;
            found.AddRange(MisplacedEditionCitations(text).Select(x => $"{f}:{x}"));
        }
        Assert.True(calls > 100, $"only {calls} citing calls found; the scan is broken");
        Assert.True(found.Count == 0, "a Cite or CiteRule call writes another edition's rule as an edition's text, so a diagnostic at that "
            + "edition cites a rule of a different standard (kb/Work PB6219, PB4950): pass the edition's own rule, or ask CiteRuleFrom2002 / "
            + "CiteRuleFrom2014 where the construct began later:\n  " + string.Join("\n  ", found));
    }

    [Theory]
    [InlineData("e.CiteRule(\"§2023:12.4.5.2 SR7\", \"§2023:12.4.5.2 SR7\")", 1)] // citation-audit: example
    [InlineData("e.CiteRule(\"§1985:VI.4 SR1\", \"§2023:12.4.5.2 SR7\")", 0)] // citation-audit: example
    [InlineData("e.CiteRule(\"§1989:A.2.2\", \"§2023:13.7 SR1\")", 0)] // citation-audit: example
    [InlineData("e.CiteRule(\"§1985:VI.4 SR1\", \"§2023:12.4.5.2\", \"§2023:12.4.5.2\")", 1)] // citation-audit: example
    [InlineData("e.CiteRule(\"§1985:VI.4 SR1\", \"§2023:12.4.5.2\", y2014: \"§2002:12.4.5.2\")", 1)] // citation-audit: example
    [InlineData("e.CiteRule(\"§1985:VI.4 SR1\", later: \"§2002:12.4.5.2\")", 1)] // citation-audit: example
    [InlineData("e.CiteRuleFrom2002(\"§2002:12.4.5.2\", \"§2023:12.4.5.2\", \"§2014:12.4.5.2\")", 0)] // citation-audit: example
    [InlineData("e.CiteRuleFrom2002(\"§2023:12.4.5.2\", \"§2023:12.4.5.2\")", 1)] // citation-audit: example
    [InlineData("e.CiteRuleFrom2014(\"§2002:12.4.5.2\", \"§2023:12.4.5.2\")", 1)] // citation-audit: example
    [InlineData("e.CiteRuleFrom2014(\"§2014:12.4.5.2\", \"§2023:12.4.5.2\")", 0)] // citation-audit: example
    [InlineData("e.CiteFrom2014(\"§2023:12.4.5.2\", \"§2023:12.4.5.2\")", 1)] // citation-audit: example
    [InlineData("e.CiteRuleRemoved2014(\"§1985:VII.2.7.4 GR6\", \"§2002:12.3.4.3 GR1h\", \"§2014:E.2 item 19\")", 0)] // citation-audit: example
    [InlineData("e.CiteRuleRemoved2014(\"§1985:VII.2.7.4 GR6\", \"§2002:12.3.4.3 GR1h\", \"§2002:G.2 item 3\")", 1)] // citation-audit: example
    [InlineData("e.CiteRemoved2014(\"§2002:A.2.6.1\", \"§2002:A.2.6.1\", \"§2014:E.2 item 19\")", 1)] // citation-audit: example
    [InlineData("e.Cite(\"§2014:12.4.5.2 text\", \"§2023:12.4.5.2\")", 1)] // citation-audit: example
    [InlineData("e.CiteRule($\"{a} text\", \"§2023:12.4.5.2\")", 0)]   // a text that does not begin with a citation is not read // citation-audit: example
    [InlineData("e.CiteRule(\"a\", \"§2023:12.4.5.2\", y2002: x ? \"§2002:1\" : \"§2023:1\")", 0)]   // a computed argument is the message's own // citation-audit: example
    public void TheEditionScan_SeesAMisplacedCitation_AndNothingElse(string code, int expected) =>
        Assert.Equal(expected, MisplacedEditionCitations(code).Count());

    [Fact]
    public void NoCiteRuleCall_PassesAnEmptyEditionText()
    {
        var files = TrackedTree.Files(Sources).Where(f => !f.EndsWith(".g.cs", StringComparison.Ordinal)).ToList();
        Assert.True(files.Count > 500, $"the source listing found only {files.Count} C# files; it is broken");
        int calls = 0;
        var found = new List<string>();
        foreach (string f in files)
        {
            string text = File.ReadAllText(Path.Combine(TestRepo.Root, f));
            calls += Call.Matches(text).Count;
            found.AddRange(EmptyArgumentCalls(text).Select(line => $"{f}:{line}"));
        }
        Assert.True(calls > 100, $"only {calls} CiteRule calls found; the scan is broken");
        Assert.True(found.Count == 0, "a CiteRule call passes an empty edition text, which prints an empty citation at that edition; "
            + "cite the edition's own rule, ask CiteRuleFrom2002 for a construct COBOL-85 lacks, or do not report the message where the "
            + "edition has no such rule (kb/Work PB6175):\n  " + string.Join("\n  ", found));
    }

    [Theory]
    [InlineData("edition.CiteRule(\"\", \"§2023:7.3.25.3 SR3\", \"§2002:7.2.19.2 SR4\")", 1)]
    [InlineData("edition.CiteRule(\"§1985:X.5.1 GR4\", \"§2023:13.7.3 SR4\", y2002: \"\")", 1)]
    [InlineData("e.CiteRuleFrom2002(\"§2002:7.2.19.2 SR3\", $\"§2023:{c} SR{n}\", y2014: string.Empty)", 1)] // citation-audit: example
    [InlineData("e.CiteRuleFrom2014(\"\", \"§2023:11.3.3 SR9\")", 1)] // citation-audit: example
    [InlineData("edition.CiteRule(F(\"\", 1), \"§2023:13.7.3 SR4\")", 0)]   // an empty text inside a nested call is not an argument
    [InlineData("edition.CiteRule(\"§1985:X.5.1 GR4\", \"a, b (\\\"\\\")\")", 0)]   // a comma and quotes inside a literal
    [InlineData("edition.Cite(\"\", \", which is a qualified-data-name\")", 0)]   // Cite chooses text and may choose none
    public void TheScan_SeesAnEmptyArgument_AndNothingElse(string code, int expected) =>
        Assert.Equal(expected, EmptyArgumentCalls(code).Count());
}
