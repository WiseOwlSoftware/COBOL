// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE TOKEN-STREAM AND PARSE-TREE OBSERVATION HEARS EVERY READING OF A COMPILE, THE SAME WAY EVERY TIME (kb/Work
/// PB2350; docs/rearchitecture/DESIGN-architecture-review.md §4 item 3, §4.2). The grammar waves' oracle is
/// <see cref="ParseReadings"/> over <c>ArchOracle.Population</c> (the population <c>ArchOracleDriftTests</c> pins, so a
/// new golden is observed with no edit); this holds what makes its comparison mean something: a reading a compile makes
/// besides the whole-group parse (a directive's expression fragment) is heard; a reading the process memoizes is not
/// (it would make one case's observation depend on which case asked first); two observations of one case are
/// identical and name no machine path; and every section is well formed (a stream ends at EOF, a tree's depth grows a
/// level at a time).
/// </summary>
/// <remarks>Nothing is committed for this to pin (kb/Work PB3107): <c>compare_oracle.py --parse</c> compares a change
/// with the capture of its own base commit.</remarks>
public sealed class ParseOracleDriftTests
{
    private const string DirectiveProgram =
        "       >>DEFINE PB2350-FLAG AS 1\n"
        + "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB2350A.\n       PROCEDURE DIVISION.\n"
        + "       >>IF PB2350-FLAG = 1\n           DISPLAY \"ON\".\n       >>END-IF\n           STOP RUN.\n";

    private static ParseReadings.Observation ObserveSource(string source)
    {
        string dir = ScratchDirectory.Create("pb2350-");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            File.WriteAllText(src, source);
            return ParseReadings.Observe(() =>
                CompiledProgramCache.CompileCold(new CompilerDriver.Options(src, EditionInfo.Of(2023), Path.Combine(dir, "prog.dll"))));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static readonly Regex StreamHeader = new(@"^== stream \d+: (?<count>\d+) tokens$", RegexOptions.CultureInvariant);
    private static readonly Regex ParseHeader = new(@"^== parse \d+: (?<rule>\w+) (?:\(syntax errors \d+\)|SLL bailed at @-?\d+)$",
        RegexOptions.CultureInvariant);

    /// <summary>A directive's expression is read by a fragment parse of its own (<c>DirectiveExpressionFragment</c>): the
    /// compile is heard preparing that stream and parsing it, besides the whole-group stream and parse.</summary>
    [Fact]
    public void AFragmentReading_IsObserved_BesideTheWholeGroupParse()
    {
        var o = ObserveSource(DirectiveProgram);
        string[] streams = [.. o.Tokens.Split('\n').Where(l => l.StartsWith("== stream ", StringComparison.Ordinal))];
        string[] rules = [.. o.Trees.Split('\n').Select(l => ParseHeader.Match(l)).Where(m => m.Success).Select(m => m.Groups["rule"].Value)];
        Assert.Contains("compilationUnit", rules);
        Assert.True(rules.Any(r => r != "compilationUnit") && streams.Length >= 2,
            $"the directive's fragment reading was not observed: {streams.Length} streams, parses of [{string.Join(", ", rules)}]");
        Assert.Contains(o.Tokens.Split('\n'), l => l.EndsWith("\"PB2350-FLAG\"", StringComparison.Ordinal));
    }

    /// <summary>The keyword probe's answer is memoized for the process (<c>CobolKeywordTokens</c>), so its reading is
    /// unobserved (<see cref="IReadingObserver.Unobserved"/>): the first case to ask would otherwise carry a stream the
    /// others lack, and the capture would depend on the order the cases ran in.</summary>
    [Fact]
    public void AMemoizedProbe_IsNoReadingOfTheCompile()
    {
        string word = "PB2350W" + Guid.NewGuid().ToString("N")[..8].ToUpperInvariant();   // a word no probe has asked yet
        var o = ParseReadings.Observe(() => CobolKeywordTokens.TryTokenType(word, out _));
        Assert.Equal("", o.Tokens);
        Assert.Equal("", o.Trees);
        Assert.Null(IReadingObserver.Current.Value);
    }

    /// <summary>A lexer error is observed with the stream of the lexer that reported it, through the listener the one
    /// preparation attaches (<see cref="CobolTokenStream.Lexer"/>). The lexer is total over every suite source
    /// (<c>LexerTotalityDriftTests</c>), so no case of the population reports one; this is the error a mode that stops
    /// being total would show.</summary>
    [Fact]
    public void ALexerError_IsObserved_WithItsStream()
    {
        var o = ParseReadings.Observe(() =>
        {
            var lexer = CobolTokenStream.Lexer("DISPLAY X.", TokenRetypes.None, EditionInfo.Of(2023), new SyntaxErrorFlag());
            lexer.ErrorListenerDispatch.SyntaxError(TextWriter.Null, lexer, 0, 1, 8, "token recognition error at: 'X'", null);
            var stream = new Antlr4.Runtime.CommonTokenStream(lexer);
            stream.Fill();
            IReadingObserver.Current.Value!.Prepared(stream, lexer);
        });
        Assert.Contains("lexer-error \"1:8 token recognition error at: 'X'\"\n", o.Tokens);
        AssertWellFormed(o);
    }

    /// <summary>Two observations of one case are identical, and neither names this machine's repository or temporary
    /// directory, over the shapes of the population: a positive golden, a refusal, a NIST program and a matrix cell.</summary>
    [Fact]
    public void AnObservation_IsRepeatable_AndPortable()
    {
        var population = ArchOracle.Population();
        string[] prefixes = ["suite/2023/", "refusal/", "nist/", "matrix/"];
        string[] machineSpecific = [TestRepo.Root, Path.GetTempPath()];
        foreach (string prefix in prefixes)
        {
            var c = population.First(c => c.Id.StartsWith(prefix, StringComparison.Ordinal));
            var first = ParseReadings.Observe(() => c.Observe());
            var second = ParseReadings.Observe(() => c.Observe());
            Assert.Equal(first, second);
            Assert.NotEqual("", first.Tokens);
            foreach (string text in new[] { first.Tokens, first.Trees })
            {
                foreach (string path in machineSpecific)
                {
                    string trimmed = Path.TrimEndingDirectorySeparator(path);
                    Assert.False(text.Contains(trimmed, StringComparison.OrdinalIgnoreCase)
                                 || text.Contains(trimmed.Replace(@"\", @"\\"), StringComparison.OrdinalIgnoreCase),
                        $"{c.Id}: the observation carries the machine path {trimmed}");
                }
            }
        }
    }

    /// <summary>Every section is well formed: a stream section holds the count of token lines its header names, the
    /// last of them EOF, then its lexer errors and the mode line; a parse section is a bailed SLL pass (no shape) or a
    /// shape whose first line is the header's rule at depth 0 and whose depth grows one level at a time.</summary>
    [Fact]
    public void EverySection_IsWellFormed()
    {
        var o = ObserveSource(DirectiveProgram);
        AssertWellFormed(o);
    }

    internal static void AssertWellFormed(ParseReadings.Observation o)
    {
        string[] tokenLines = o.Tokens.Split('\n');
        Assert.Equal("", tokenLines[^1]);
        for (int i = 0; i < tokenLines.Length - 1;)
        {
            var header = StreamHeader.Match(tokenLines[i]);
            Assert.True(header.Success, $"tokens line {i + 1} is no stream header: {tokenLines[i]}");
            int count = int.Parse(header.Groups["count"].Value, System.Globalization.CultureInfo.InvariantCulture);
            Assert.True(count > 0, $"tokens line {i + 1}: an empty stream (a filled stream ends at EOF)");
            for (int t = 0; t < count; t++)
                Assert.StartsWith($"{t} ", tokenLines[i + 1 + t]);
            Assert.Contains(" EOF ", tokenLines[i + count]);
            i += count + 1;
            while (tokenLines[i].StartsWith("lexer-error ", StringComparison.Ordinal)) i++;
            Assert.StartsWith("mode ", tokenLines[i]);
            i++;
        }

        string[] treeLines = o.Trees.Split('\n');
        Assert.Equal("", treeLines[^1]);
        for (int i = 0; i < treeLines.Length - 1;)
        {
            var header = ParseHeader.Match(treeLines[i]);
            Assert.True(header.Success, $"trees line {i + 1} is no parse header: {treeLines[i]}");
            i++;
            if (treeLines[i - 1].Contains(" SLL bailed at @", StringComparison.Ordinal)) continue;
            Assert.Equal(header.Groups["rule"].Value, treeLines[i]);
            int depth = 0;
            for (i++; i < treeLines.Length - 1 && !treeLines[i].StartsWith("== ", StringComparison.Ordinal); i++)
            {
                int d = treeLines[i].Length - treeLines[i].TrimStart(' ').Length;
                Assert.True(d >= 1 && d <= depth + 1, $"trees line {i + 1}: depth {d} after depth {depth}");
                depth = d;
            }
        }
    }
}
