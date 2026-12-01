// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY WHOLE-GROUP PARSE IS THE ONE PASS, AND ONLY THE §2023:8.9 GATE LOOP RUNS IT (kb/Work PB655, PB6253; ISO
/// §2023:8.3.2.1 SR1). A reservation-gated word is not a <c>cobolWord</c> alternative, so a front end that calls
/// <c>compilationUnit()</c> WITHOUT <c>ReservationGateRewriter.ParseToFixpoint</c> can never read a word §2023:8.9 leaves
/// free at its edition as a name: a program naming a table <c>COL</c> at COBOL-85 dies with "no viable alternative". And
/// which words a round frees depends on the offenders its error recovery reports, so a second copy of the pass under
/// another error strategy reads the same text two ways (a recorded skeleton's re-parse once did, kb/Work PB6253). So the
/// whole-group parse is written once, <c>CobolTokenStream.ParsePass</c>, and its one caller is the gate loop: a new front
/// end that parses a compilation group gets the loop and the pass by calling the loop.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ReservationGateParseEntryDriftTests
{
    private const string ThePass = "src/WiseOwl.Cobol.Frontend/Parsing/CobolTokenStream.cs";
    private const string TheLoop = "src/WiseOwl.Cobol.Frontend/Parsing/ReservationGateRewriter.cs";

    private static readonly Regex WholeGroupParse = new(@"\.compilationUnit\(\)", RegexOptions.Compiled);
    private static readonly Regex PassCall = new(@"\bCobolTokenStream\.ParsePass\(", RegexOptions.Compiled);

    private static readonly TreeScope ProductSources = new(Under: ["src/"], Except: ["src/WiseOwl.Cobol.Frontend/Generated/"], Kinds: [".cs"]);

    [Fact]
    public void EveryWholeGroupParse_IsTheOnePass_RunByTheGateLoop()
    {
        var files = TrackedTree.Files(ProductSources);
        // The population is asserted, never assumed: the pass and the loop must be found, or the scan is blind.
        Assert.Contains(ThePass, files);
        Assert.Contains(TheLoop, files);
        Assert.Matches(WholeGroupParse, File.ReadAllText(TestRepo.Within("src/", ThePass)));
        Assert.Matches(PassCall, File.ReadAllText(TestRepo.Within("src/", TheLoop)));

        string[] parses = [.. Lines(files, WholeGroupParse, except: ThePass)];
        Assert.True(parses.Length == 0,
            "a whole compilation group is parsed outside CobolTokenStream.ParsePass (kb/Work PB655, PB6253): call "
            + "ReservationGateRewriter.ParseToFixpoint, which runs the one pass, so a word §2023:8.9 leaves free at the "
            + "edition reads as a user-defined word and every reading recovers from an error alike:\n  " + string.Join("\n  ", parses));
        string[] passes = [.. Lines(files, PassCall, except: TheLoop)];
        Assert.True(passes.Length == 0,
            "CobolTokenStream.ParsePass is called outside the gate loop (kb/Work PB6253): a pass run without "
            + "ReservationGateRewriter.ParseToFixpoint never frees a gated word:\n  " + string.Join("\n  ", passes));
    }

    private static IEnumerable<string> Lines(IEnumerable<string> files, Regex pattern, string except) =>
        files.Where(rel => rel != except)
            .SelectMany(rel => File.ReadAllLines(TestRepo.Within("src/", rel))
                .Select((line, i) => (rel, line, i))
                .Where(x => pattern.IsMatch(x.line))
                .Select(x => $"{x.rel}:{x.i + 1}: {x.line.Trim()}"));
}
