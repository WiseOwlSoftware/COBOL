// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The drift guard for the VALIDATE facility's data division grammar (<c>Grammar/Core/CobolValidation.g4</c>): every
/// COBOL word a rule's cited general format prints, that has a lexer token of its own, is an arm the rule reaches.
/// The keyword list is DERIVED from <c>specs/ISO_COBOL_2023.md</c> and the arm list from the grammar, so a hand list
/// cannot drift from either.
/// </summary>
public sealed class ValidationGrammarDriftTests
{
    private static string GrammarPath => TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar", "Core", "CobolValidation.g4");

    // ── EVERY PRINTED KEYWORD IS AN ARM ─────────────────────────────────────────────────────

    /// <summary>A parser rule as written: its name, the <c>//</c> comment block directly above it, and its body
    /// with comments, semantic predicates and quoted text removed (a word inside <c>{userWordHere("X")}?</c> is
    /// not an arm).</summary>
    private sealed record GrammarRule(string Name, string Comment, string Body);

    private static readonly Regex RuleHead = new(@"^([a-z][A-Za-z0-9_]*)\s*$");
    private static readonly Regex TokenRef = new(@"\b[A-Z][A-Z0-9_]*\b");
    private static readonly Regex RuleRef = new(@"\b[a-z][A-Za-z0-9_]*\b");
    private static readonly Regex PrintedWord = new(@"(?<![\w-])[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)*(?![\w-])");

    /// <summary>The rules of one grammar file's TEXT, keyed by name. A text, not a path, so the can-fail fact can
    /// run the same reader over a fabricated grammar.</summary>
    private static Dictionary<string, GrammarRule> ReadRules(string text)
    {
        var rules = new Dictionary<string, GrammarRule>(StringComparer.Ordinal);
        string[] lines = text.Replace("\r", "").Split('\n');
        for (int i = 0; i < lines.Length; i++)
        {
            var m = RuleHead.Match(lines[i]);
            if (!m.Success) continue;
            // The body opens with ':' on a following line; comment and blank lines may stand between (valueClause).
            int open = i + 1;
            while (open < lines.Length && (lines[open].Trim().Length == 0 || lines[open].TrimStart().StartsWith("//", StringComparison.Ordinal)))
                open++;
            if (open >= lines.Length || !lines[open].TrimStart().StartsWith(':')) continue;
            var comment = new List<string>();
            for (int j = i - 1; j >= 0 && lines[j].TrimStart().StartsWith("//", StringComparison.Ordinal); j--)
                comment.Insert(0, lines[j]);
            var body = new List<string>();
            int k = open;
            for (; k < lines.Length && !lines[k].TrimStart().StartsWith(';'); k++) body.Add(lines[k]);
            string code = Regex.Replace(string.Join("\n", body), @"//[^\n]*", "");
            code = Regex.Replace(code, @"\{[^}]*\}\??", "");
            code = Regex.Replace(code, "\"[^\"]*\"|'[^']*'", "");
            rules[m.Groups[1].Value] = new GrammarRule(m.Groups[1].Value, string.Join("\n", comment), code.TrimStart().TrimStart(':'));
            i = k;
        }
        return rules;
    }

    /// <summary>The keyword tokens a rule writes, itself and through every rule of the same file it reaches —
    /// never through <c>cobolWord</c>, which is the user-defined-word SINK this guard is about: a keyword that
    /// reaches the rule only through it is exactly the omission (cobolWord refuses a reserved word).</summary>
    private static HashSet<string> TokensReached(string start, Dictionary<string, GrammarRule> rules, string? skip = null)
    {
        var tokens = new HashSet<string>(StringComparer.Ordinal);
        var seen = new HashSet<string>(StringComparer.Ordinal);
        var work = new Stack<string>([start]);
        while (work.Count > 0)
        {
            string name = work.Pop();
            if (name == "cobolWord" || name == skip || !seen.Add(name) || !rules.TryGetValue(name, out var rule)) continue;
            foreach (Match t in TokenRef.Matches(rule.Body)) tokens.Add(t.Value);
            foreach (Match r in RuleRef.Matches(rule.Body)) work.Push(r.Value);
        }
        return tokens;
    }

    /// <summary>The general format a rule transcribes, from the comment block above it: the first
    /// <c>ISO §n</c> and an optional <c>FORMAT k</c>. Null for a rule that cites none.</summary>
    private static (string Clause, string? Format)? CitedFormat(GrammarRule rule)
    {
        var c = Regex.Match(rule.Comment, @"ISO §2023:(\d+(?:\.\d+)+)");
        if (!c.Success) return null;
        var f = Regex.Match(rule.Comment, @"\bFORMAT (\d+)\b");
        return (c.Groups[1].Value, f.Success ? f.Groups[1].Value : null);
    }

    /// <summary>Every COBOL word printed in a general format's figure (the transcription's <c>&lt;pre&gt;</c>
    /// blocks; <c>Format k (…):</c> selects one of several), underlined or not: a keyword and an optional word
    /// are both the format's OWN words (§2023:5.2.2, §2023:5.2.3), never a user-defined word. A lowercase metavariable
    /// (<c>identifier-1</c>, <c>alphabet-name-1</c>) is not a word here.</summary>
    private static HashSet<string> PrintedWords(string clause, string? format)
    {
        string[] region = SpecClauseText.ClauseRegion(SpecClauseText.Lines(), clause);
        var words = new HashSet<string>(StringComparer.Ordinal);
        string? label = null;
        bool inFigure = false;
        int figures = 0;
        foreach (string raw in region)
        {
            string line = raw.TrimEnd();
            if (!inFigure && Regex.Match(line, @"^Format (\d+)\b") is { Success: true } fm) label = fm.Groups[1].Value;
            bool selected = format is null || label == format;
            if (line.StartsWith("<pre", StringComparison.Ordinal))
            {
                inFigure = true;
                if (selected) figures++;
                continue;
            }
            if (line.StartsWith("</pre>", StringComparison.Ordinal)) { inFigure = false; continue; }
            if (!inFigure || !selected) continue;
            foreach (Match w in PrintedWord.Matches(Regex.Replace(line, "</?u>", " "))) words.Add(w.Value);
        }
        if (figures == 0)
            throw new Xunit.Sdk.XunitException($"§2023:{clause}{(format is null ? "" : $" Format {format}")} has no figure in "
                + "specs/ISO_COBOL_2023.md — the rule's citation is wrong or the figure reader is broken");
        return words;
    }

    /// <summary>For every rule of the validation grammar <paramref name="grammarText"/> that cites a general format,
    /// the printed words that have a lexer token of their own and are NOT an arm the rule reaches. A rule that is a
    /// TAIL of a supported construct (<c>validateValidPhrase</c>, hooked onto <c>valueClause</c>) also counts the
    /// tokens its HOST rule reaches (any grammar file, never through <c>cobolWord</c> or back through the tail), since
    /// the host parses the format's head — format 5's VALUE / THRU list is format 3's. That breadth cannot hide a
    /// tail keyword: <see cref="ThePrintedKeywordGuard_ReportsAnOmittedArm"/> removes one and requires the report.</summary>
    private static List<string> MissingPrintedKeywords(string grammarText, out int citedRules)
    {
        var rules = ReadRules(grammarText);
        var hosts = Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar"), "*.g4", SearchOption.AllDirectories)
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)
                && !f.EndsWith("CobolValidation.g4", StringComparison.Ordinal) && !f.EndsWith("CobolLexer.g4", StringComparison.Ordinal))
            .SelectMany(f => ReadRules(GrammarSource.Read(f)).Values)
            .ToDictionary(r => r.Name, StringComparer.Ordinal);   // one definition per name: GrammarRuleUniquenessDriftTests
        var missing = new List<string>();
        citedRules = 0;
        foreach (var rule in rules.Values)
        {
            if (CitedFormat(rule) is not { } cite) continue;
            citedRules++;
            var reached = TokensReached(rule.Name, rules);
            foreach (var host in hosts.Values.Where(h => RuleRef.Matches(h.Body).Any(r => r.Value == rule.Name)))
                reached.UnionWith(TokensReached(host.Name, hosts, skip: rule.Name));
            foreach (string word in PrintedWords(cite.Clause, cite.Format).Order(StringComparer.Ordinal))
            {
                if (!WiseOwl.Cobol.Frontend.Parsing.CobolKeywordTokens.TryTokenType(word, out int type)) continue;   // lexes as IDENTIFIER
                string token = WiseOwl.Cobol.Frontend.Parsing.CobolLexer.DefaultVocabulary.GetSymbolicName(type);
                if (!reached.Contains(token))
                    missing.Add($"{rule.Name}: §2023:{cite.Clause}{(cite.Format is null ? "" : $" Format {cite.Format}")} prints {word} (token {token})");
            }
        }
        return missing;
    }

    /// <summary>⛔ A KEYWORD THE ARMS OMIT FALLS TO <c>cobolWord</c>. A word with its own lexer token that no arm
    /// names reaches only the <c>cobolWord</c> sink, which refuses a §2023:8.9-reserved word, so the parse fails and
    /// the error listener answers COBOL0901, "is a reserved word … cannot be used as a user-defined word" — false,
    /// because the format prints it as the clause's own word — on legal source. Three keywords did it, one at a
    /// time: the class condition's BOOLEAN, VALIDATE-STATUS's FORMAT and the CLASS clause's BOOLEAN. The keyword list is DERIVED here from each rule's cited general format in
    /// <c>specs/ISO_COBOL_2023.md</c>, and the arm list from the grammar, so the next one fails here.</summary>
    [Fact]
    public void EveryPrintedKeyword_IsAnArmOfItsRule()
    {
        var missing = MissingPrintedKeywords(GrammarSource.Read(GrammarPath), out int cited);
        // Population (feedback_verdict_evidence_invariant): the eight clauses of the band each cite their format.
        Assert.True(cited >= 8, $"only {cited} rule(s) of CobolValidation.g4 cite a general format (`ISO §2023:<n>`) — the "
            + "citation reader is broken, or a rule lost the comment that ties it to its printed format");
        Assert.True(missing.Count == 0,
            "printed keyword(s) with a lexer token that no arm of the rule names — each falls to cobolWord, "
            + "which refuses a reserved word, so legal source draws a false COBOL0901. "
            + "Add the arm (ISO §2023:5.2.2): " + string.Join("; ", missing));
    }

    /// <summary>Every rule of the validation grammar that writes a keyword is covered by the fact above: it cites a
    /// general format itself, or it is reached from a rule that does. A rule that did neither would be checked
    /// against nothing.</summary>
    [Fact]
    public void EveryKeywordWritingRule_IsReachedFromACitedFormat()
    {
        var rules = ReadRules(GrammarSource.Read(GrammarPath));
        var covered = rules.Values.Where(r => CitedFormat(r) is not null)
            .SelectMany(r => ReachedRules(r.Name, rules)).ToHashSet(StringComparer.Ordinal);
        var uncovered = rules.Values.Where(r => TokenRef.IsMatch(r.Body) && !covered.Contains(r.Name)).Select(r => r.Name).ToList();
        Assert.True(rules.Count >= 8, $"CobolValidation.g4 parsed to only {rules.Count} rule(s) — the reader is broken");
        Assert.True(uncovered.Count == 0, "validation rule(s) that write keywords but neither cite a general format "
            + "(`// ISO §2023:<n>`) nor are reached from one: " + string.Join(", ", uncovered));
    }

    private static HashSet<string> ReachedRules(string start, Dictionary<string, GrammarRule> rules)
    {
        var seen = new HashSet<string>(StringComparer.Ordinal);
        var work = new Stack<string>([start]);
        while (work.Count > 0)
        {
            string name = work.Pop();
            if (!rules.TryGetValue(name, out var rule) || !seen.Add(name)) continue;
            foreach (Match r in RuleRef.Matches(rule.Body)) work.Push(r.Value);
        }
        return seen;
    }

    /// <summary>Prove the guard can FAIL on the very defect it was written for: the real grammar with the CLASS
    /// clause's BOOLEAN arm removed is reported, naming BOOLEAN and §2023:13.18.11.2 — and nothing else is. The second
    /// leg removes the VALID arm of the format-5 TAIL, whose host's tokens are also counted, and proves the host's
    /// reach does not hide it.</summary>
    [Theory]
    [InlineData(@"(?m)^(\s*)\|\s*BOOLEAN\s*$", "validateClassClause: §2023:13.18.11.2 prints BOOLEAN (token BOOLEAN)")]
    [InlineData(@"\(VALID \| INVALID\)", "validateValidPhrase: §2023:13.18.63.2 Format 5 prints VALID (token VALID)")]
    public void ThePrintedKeywordGuard_ReportsAnOmittedArm(string arm, string expected)
    {
        string text = GrammarSource.Read(GrammarPath);
        string mutated = Regex.Replace(text, arm, m => m.Value.StartsWith('(') ? "INVALID" : m.Groups[1].Value);
        Assert.NotEqual(text, mutated);
        var missing = MissingPrintedKeywords(mutated, out _);
        Assert.Equal(new[] { expected }, missing);
    }
}
