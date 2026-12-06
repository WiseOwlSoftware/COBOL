// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A SCREEN OF THE SOURCE TEXT WALKS EVERY TEXT THE GROUP COMPILES, NOT ONLY THE WRITTEN TREE (kb/Work PB4483). The text of an expansion
/// of a skeleton read from the repository is lexed from the recorded text and parsed apart (<c>OoExpansion</c>), so the written tree does
/// not hold it. Every parse-tree screen walked <c>GroupBindContext.Tree</c>, and an expansion of such a skeleton in the group's own assembly
/// was therefore never asked the edition pass's parse-tree arm (COBOL0903 for NEXT SENTENCE), the expression-formation, declined-facility
/// or closed-format screens, while the same expansion in an assembly of its own got them from its own compilation. The walks now go over
/// <c>GroupBindContext.Texts</c>, and this guard keeps the next screen on it: a <c>CursorFollowingVisitor</c> walk of the compiler is
/// positioned at a member of <c>Texts</c> (the loop variable <c>text</c>), and <c>GroupBindContext.Tree</c> is read nowhere else, unless
/// the walk is named below with the reason it is about the written source and not its text.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class GroupTextScreenDriftTests
{
    private static readonly Regex Walk = new(@"\.VisitPositioned\((?<root>[^)]*)\)", RegexOptions.Compiled);
    private static readonly Regex GroupTree = new(@"\bgroup\.Tree\b", RegexOptions.Compiled);

    /// <summary>File-name → why its walk is of the written tree alone.</summary>
    private static readonly Dictionary<string, string> WrittenSourceOnly = new(StringComparer.Ordinal)
    {
        ["FlagConformancePass.cs"] = "the >>FLAG directives bracket lines the user wrote; a skeleton's recorded CompileState does not carry "
            + "them, so the expansion's own compilation flags nothing either",
    };

    [Fact]
    public void EveryTextScreenWalksTheGroupsTexts()
    {
        var offenders = new List<string>();
        foreach (string file in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories)))
        {
            string name = Path.GetFileName(file);
            if (name == "CursorFollowingVisitor.cs" || WrittenSourceOnly.ContainsKey(name)
                || file.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")) continue;
            string[] lines = File.ReadAllLines(file);
            for (int i = 0; i < lines.Length; i++)
            {
                if (Walk.Match(lines[i]) is { Success: true } walk && walk.Groups["root"].Value != "text")
                    offenders.Add($"{name}:{i + 1}: {lines[i].Trim()}");
                if (GroupTree.IsMatch(lines[i]))
                    offenders.Add($"{name}:{i + 1}: {lines[i].Trim()}");
            }
        }
        Assert.True(offenders.Count == 0,
            "A parse-tree screen walks the written tree only, so the text of an expansion of a skeleton read from the repository is never "
            + "screened by it: walk `foreach (var text in group.Texts) pass.VisitPositioned(text);`, or name the file in WrittenSourceOnly "
            + "with the reason its walk is about the written source. Offending sites:\n  " + string.Join("\n  ", offenders));
    }

    private static readonly Regex FusedWalk = new(@"\bFusedRuleWalk\.Run\(\s*\w+\s*,\s*(?<root>[^,]*?)\s*,", RegexOptions.Compiled);

    private static readonly Regex ScreenList = new(@"\[(?<items>[^\[\]]*)\]", RegexOptions.Compiled);

    private const string PreBind = "runs in the pre-bind walk, before any expansion exists, and is an error-only syntax screen the skeleton's "
        + "own compilation passed under the same state; the substitution changes only class-name words the written tree's screen asked "
        + "at the entry";

    /// <summary>
    /// "File-name: root list" → the screens (pass type → why it is about the written source) a fused walk (<c>FusedRuleWalk.Run</c>,
    /// kb/Work PB6816) of that file over the written tree alone may carry. The exemption is of those screens, not of the walk: a screen
    /// added to it (a folded expression-formation screen, the edition pass's parse-tree arm) fails the guard until it is named here.
    /// </summary>
    private static readonly Dictionary<string, Dictionary<string, string>> WrittenSourceOnlyFusedWalks = new(StringComparer.Ordinal)
    {
        ["BinderDriver.cs: [tree]"] = new(StringComparer.Ordinal)
        {
            ["LevelNumberPass"] = "a level-number outside its section's set " + PreBind,
            ["AreaPlacementPass"] = "COBOL-85's areas A and B are where the user's fixed-form lines begin; it " + PreBind,
            ["IntegerOperandPass"] = "a zero integer-n " + PreBind,
            ["ProcedureFormatPass"] = "the procedure division's general formats " + PreBind,
        },
    };

    /// <summary>
    /// ⛔ kb/Work PB4483, PB6816: a fused walk (<c>FusedRuleWalk.Run(edition, roots, screens)</c>) is a parse-tree screen too, so its root
    /// list is every text of the group (<c>ctx.Texts</c>), unless the walk is named in <see cref="WrittenSourceOnlyFusedWalks"/>; a named
    /// walk carries only the screens named there (each item of a list in its screen argument, resolved to the pass type of its
    /// <c>var x = …Pass.For(</c> local), and each named walk must still exist.
    /// </summary>
    [Fact]
    public void EveryFusedScreenWalkWalksTheGroupsTexts()
    {
        var offenders = new List<string>();
        var seen = new HashSet<string>(StringComparer.Ordinal);
        int calls = 0;
        foreach (string file in Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Compiler"), "*.cs", SearchOption.AllDirectories))
        {
            if (file.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")) continue;
            string[] lines = File.ReadAllLines(file);
            for (int i = 0; i < lines.Length; i++)
            {
                if (lines[i].TrimStart().StartsWith("//", StringComparison.Ordinal) || FusedWalk.Match(lines[i]) is not { Success: true } walk) continue;
                calls++;
                string root = walk.Groups["root"].Value;
                string key = $"{Path.GetFileName(file)}: {root}";
                if (WrittenSourceOnlyFusedWalks.TryGetValue(key, out var exempt))
                {
                    seen.Add(key);
                    string body = string.Join("\n", lines, i, lines.Length - i);
                    string text = string.Join("\n", lines);
                    var screens = ScreensOf(body, body.IndexOf(walk.Value, StringComparison.Ordinal) + walk.Length).ToList();
                    if (screens.Count == 0)
                        offenders.Add($"{Path.GetFileName(file)}:{i + 1}: no screen list read from the written-tree walk {key} (reshaped? update this guard)");
                    foreach (string screen in screens)
                    {
                        var local = Regex.Match(text, $@"\bvar\s+{Regex.Escape(screen)}\s*=\s*[\w.:]*?\b(?<type>\w+)\.For\(");
                        string type = local.Success ? local.Groups["type"].Value : $"<unresolved {screen}>";
                        if (!exempt.ContainsKey(type))
                            offenders.Add($"{Path.GetFileName(file)}:{i + 1}: screen `{screen}` ({type}) in the written-tree walk {key}, which "
                                + "exempts only " + string.Join(", ", exempt.Keys));
                    }
                }
                else if (root != "ctx.Texts") offenders.Add($"{Path.GetFileName(file)}:{i + 1}: {lines[i].Trim()}");
            }
        }
        Assert.True(calls >= 2, "The binder driver's fused walks (FusedRuleWalk.Run) are no longer found (renamed? update this guard).");
        Assert.True(offenders.Count == 0,
            "A fused parse-tree walk runs a screen over the written tree only, so the text of an expansion of a skeleton read from the "
            + "repository is never screened by it: pass `ctx.Texts` (or move the screen to such a walk), or name the walk and the screen in "
            + "WrittenSourceOnlyFusedWalks with the reason it is about the written source. Offending sites:\n  " + string.Join("\n  ", offenders));
        var stale = WrittenSourceOnlyFusedWalks.Keys.Where(k => !seen.Contains(k)).ToList();
        Assert.True(stale.Count == 0, "Exempt fused walks that no longer exist (drop them): " + string.Join(", ", stale));
    }

    /// <summary>The items of every list literal in a fused walk's screen argument: from after its root list to the call's close.</summary>
    private static IEnumerable<string> ScreensOf(string text, int from)
    {
        int depth = 1, end = from;
        for (; end < text.Length && depth > 0; end++)
            depth += text[end] switch { '(' => 1, ')' => -1, _ => 0 };
        foreach (Match list in ScreenList.Matches(text[from..(end - 1)]))
            foreach (string item in list.Groups["items"].Value.Split(','))
                if (item.Trim() is { Length: > 0 } screen) yield return screen;
    }

    private static readonly Regex FrontendScreen = new(@"\b(?:LiteralScreen\.Run|WordCharacterScreen\.RunOnTree)\((?<root>[^,)]*)", RegexOptions.Compiled);

    /// <summary>
    /// ⛔ kb/Work PB4649: the frontend's token screens (<c>LiteralScreen</c>, <c>WordCharacterScreen</c>) are screens of the source text too.
    /// The binder driver ran them over the written tree alone, so a COBOL-2023 word-character removal under <c>--permissive</c> in the
    /// text of an expansion of a repository skeleton was printed when that expansion was placed in an assembly of its own (its own
    /// compilation walked the text as its written tree) and never when it was placed in the group's. A compiler call of one of them
    /// takes the loop variable <c>text</c> of a walk of <c>GroupBindContext.Texts</c>, so a word's once-per-word rule is per text.
    /// </summary>
    [Fact]
    public void EveryFrontendTokenScreenTheCompilerRunsWalksTheGroupsTexts()
    {
        var offenders = new List<string>();
        int calls = 0;
        foreach (string file in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories)))
        {
            if (file.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")) continue;
            string[] lines = File.ReadAllLines(file);
            for (int i = 0; i < lines.Length; i++)
            {
                if (lines[i].TrimStart().StartsWith("//", StringComparison.Ordinal) || FrontendScreen.Match(lines[i]) is not { Success: true } call) continue;
                calls++;
                if (call.Groups["root"].Value != "text") offenders.Add($"{Path.GetFileName(file)}:{i + 1}: {lines[i].Trim()}");
            }
        }
        Assert.True(calls >= 2, "The binder driver's calls of LiteralScreen.Run and WordCharacterScreen.RunOnTree are no longer found (renamed? update this guard).");
        Assert.True(offenders.Count == 0,
            "A frontend token screen runs over the written tree only, so the text of an expansion of a skeleton read from the repository "
            + "is never screened by the group: `foreach (var text in ctx.Texts) Screen.Run(text, ...)`. Offending sites:\n  " + string.Join("\n  ", offenders));
    }

    private static readonly Regex TokenPositionedCursor = new(@"\.At\(\s*[\w.?]+\.Line\s*,\s*[\w.?]+\.Column\s*\)", RegexOptions.Compiled);

    /// <summary>
    /// ⛔ kb/Work PB4649: a reporter positions a sink at a TOKEN by <c>ExpansionToken.CursorOf</c>, which carries the expansion's region, and
    /// never by the token's line and column alone (<c>sink.At(token.Line, token.Column)</c>): that form prints a repository text's
    /// position in a file it never was in, and the group can neither name the expansion nor withdraw the report.
    /// </summary>
    [Fact]
    public void NoReporterPositionsASinkAtATokensLineAndColumnAlone()
    {
        var offenders = new List<string>();
        foreach (string project in new[] { "WiseOwl.Cobol.Frontend", "WiseOwl.Cobol.Compiler", "WiseOwl.Cobol.Lowering", "WiseOwl.Cobol.Backend.CSharp" })
            foreach (string file in Directory.EnumerateFiles(TestRepo.Src(project), "*.cs", SearchOption.AllDirectories))
            {
                if (file.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")) continue;
                string[] lines = File.ReadAllLines(file);
                for (int i = 0; i < lines.Length; i++)
                    if (!lines[i].TrimStart().StartsWith("//", StringComparison.Ordinal) && TokenPositionedCursor.IsMatch(lines[i]))
                        offenders.Add($"{Path.GetFileName(file)}:{i + 1}: {lines[i].Trim()}");
            }
        Assert.True(offenders.Count == 0,
            "Position the sink at a token with `sink.At(ExpansionToken.CursorOf(token))`, so a token of an expansion's text carries its region. "
            + "Offending sites:\n  " + string.Join("\n  ", offenders));
    }

    [Fact]
    public void TheWrittenSourceWalksStillExist()
    {
        var present = new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => File.ReadAllText(f).Contains(".VisitPositioned(", StringComparison.Ordinal))
            .Select(Path.GetFileName).ToHashSet(StringComparer.Ordinal);
        var stale = WrittenSourceOnly.Keys.Where(k => !present.Contains(k)).ToList();
        Assert.True(stale.Count == 0, "Exempt files that no longer walk a tree (drop them): " + string.Join(", ", stale));
    }
}
