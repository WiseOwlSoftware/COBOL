// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE POST-COPY DIRECTIVE STAGES READ ONE DIRECTIVE-LINE PASS, DirectiveLines, AND NONE OF THEM HOLDS THE TEXT (kb/Work
/// PB6438). Before PB6438 each of the seven stages split the text itself, parsed every line as a directive line again,
/// blanked its own lines and handed a new string to the next, and the pipeline asserted after each one that the line
/// count was unchanged (hazard H3: every directive event line is a parser token line). Now the text is split and parsed
/// once, a stage takes the directives of its own word and consumes them, and a consumed line is blanked by the one type
/// that can change a line, so the count is held by construction.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class DirectiveLinesDriftTests
{
    private static readonly string[] Stages =
    [
        "DirectiveSiteProcessor", "TurnDirectiveProcessor", "PropagateDirectiveProcessor", "RefModZeroLengthDirectiveProcessor",
        "FlagDirectiveProcessor", "CobolWordsDirectiveProcessor", "LeapSecondDirectiveProcessor", "OnOffDirectiveStage",
    ];

    private static string Read(string repoRelative) => File.ReadAllText(TestRepo.Within("src/", repoRelative));

    /// <summary>No stage splits a text, parses a directive line or joins lines itself: each takes <see cref="DirectiveLines"/>.</summary>
    [Fact]
    public void NoStage_SplitsOrParsesTheTextItself()
    {
        var own = new Regex(@"\.Split\(\s*'\\n'|CompilerDirectiveLine\s*\.\s*TryParse\s*\(|string\s*\.\s*Join\(\s*'\\n'");
        var offenders = Stages
            .Where(stage => own.IsMatch(Read($"src/WiseOwl.Cobol.Frontend/Preprocessor/{stage}.cs")))
            .ToList();
        Assert.True(offenders.Count == 0,
            "a post-COPY directive stage reads the one directive-line pass, DirectiveLines (kb/Work PB6438); these split, "
            + "parse or join the text themselves: " + string.Join(", ", offenders));
        foreach (var stage in Stages)
            Assert.Contains("DirectiveLines", Read($"src/WiseOwl.Cobol.Frontend/Preprocessor/{stage}.cs"), StringComparison.Ordinal);
    }

    /// <summary>The pipeline keeps no per-stage line-count guard: the count is DirectiveLines' invariant.</summary>
    [Fact]
    public void ThePipeline_HasNoPerStageLineCountGuard()
        => Assert.DoesNotContain("changed the line count", Read("src/WiseOwl.Cobol.Frontend/Pipeline/FrontendDriver.cs"), StringComparison.Ordinal);

    [Fact]
    public void AConsumedLine_IsBlanked_AndNoLongerADirective()
    {
        var lines = DirectiveLines.Read(">>TURN EC-ALL CHECKING ON\nMOVE 1 TO X.\n  >> LEAP-SECOND ON *> c\n");
        Assert.Equal(["TURN", "LEAP-SECOND"], lines.All.Select(d => d.Parsed.Word));
        var turn = Assert.Single(lines.Of("turn"));   // a directive word is a keyword (§2023:7.3.3 SR6)
        Assert.Equal(1, turn.Line);
        var leap = Assert.Single(lines.Of("LEAP-SECOND"));
        Assert.Equal((3, 2, "ON"), (leap.Line, leap.Column, leap.Parsed.Operand));
        lines.Consume(turn);
        Assert.Empty(lines.Of("TURN"));
        Assert.Equal("", lines[0]);
        Assert.Equal("\nMOVE 1 TO X.\n  >> LEAP-SECOND ON *> c\n", lines.Text);
        Assert.Equal(4, lines.LineCount);
        Assert.Throws<InvalidOperationException>(() => lines.Consume(turn));
    }

    [Fact]
    public void ATextWithoutTheIndicator_HasNoDirectives_AndIsUnchanged()
    {
        const string text = "MOVE 1 TO X.\nDISPLAY X.";
        var lines = DirectiveLines.Read(text);
        Assert.False(lines.Any);
        Assert.Same(text, lines.Text);
        Assert.Equal("DISPLAY X.", lines[1]);
    }
}
