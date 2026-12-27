// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// COPY REPLACING compares the lines conditional compilation has selected, and no others (kb/Work PB7902; determination
/// D-FALSE-PATH-NOT-COMPARED): §2023:7.2.1 step 1 lets the lines of a false path "be omitted from the expanded compilation
/// group", before step 2 replaces, and §2023:7.3.16.4 GR3 omits them from the resultant text; §2002:7.1 and §2014:7.2 are the
/// same. What the compiled program does is the conformance cases'; these tests ask what the stage keeps beside the text:
/// where each line came from, where each directive stands, and what stays illegal.
/// </summary>
public sealed class CopyReplacingSelectedLinesTests : WiseOwlCobolTestBase
{
    public static readonly TheoryData<int> Editions = new() { 2002, 2014, 2023 };

    private (ConditionalCompilationResult Result, DiagnosticBag Diagnostics, TextStageTrace Trace) Manipulate(string library,
        string text, int edition, bool listing = false)
    {
        File.WriteAllText(Path.Combine(TempDir, "SEL.cpy"), ">>SOURCE FORMAT IS FREE\n" + library);
        var bag = new DiagnosticBag();
        var trace = listing ? new TextStageTrace() : TextStageTrace.None;
        var copy = new CopyProcessor([TempDir], bag, EditionInfo.Of(edition, false), trace: trace);
        var result = TextManipulationDriver.Manipulate(MappedText.Identity(text, "t.cob"), copy,
            WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, bag, "t.cob", EditionInfo.Of(edition), inputs: null,
            implicitOps: []);
        return (result, bag, trace);
    }

    /// <summary>The 1-based resultant line that holds <paramref name="word"/>.</summary>
    private static int LineOf(MappedText text, string word) => text.LineIndexAt(text.Text.IndexOf(word, StringComparison.Ordinal)) + 1;

    private static (string File, int Line, int Column) PlaceOf(MappedText text, string word)
    {
        var at = text.LocateAt(text.Text.IndexOf(word, StringComparison.Ordinal));
        return (Path.GetFileName(at.FileName), at.Line + 1, at.Column + 1);
    }

    /// <summary>Library text of 8 physical lines (the format directive is line 1): the match runs from line 2 to line 6
    /// across the omitted line 4.</summary>
    private const string Across = "  AA BB\n>>IF V = 2\n  DEAD\n>>END-IF\n  CC DD\n  EE FF\n";
    private const string CopyAcross = ">>DEFINE V AS 1\nCOPY SEL REPLACING ==BB CC== BY ==NEW==.\n  AFTER\n";

    [Theory, MemberData(nameof(Editions))]
    public void EveryWordKeepsItsPlace_AfterAMatchAcrossAFalsePath(int edition)
    {
        var (result, diagnostics, _) = Manipulate(Across, CopyAcross, edition);
        Assert.False(diagnostics.HasErrors, string.Join("\n", diagnostics.Diagnostics));
        Assert.Equal(["AA", "NEW", "DD", "EE", "FF", "AFTER"], result.Text.Text.Split([' ', '\n'], StringSplitOptions.RemoveEmptyEntries));
        Assert.Equal(("SEL.cpy", 2, 3), PlaceOf(result.Text, "AA"));
        Assert.Equal(("SEL.cpy", 2, 6), PlaceOf(result.Text, "NEW"));   // text a stage writes stands at the text it replaced
        Assert.Equal(("SEL.cpy", 6, 6), PlaceOf(result.Text, "DD"));
        Assert.Equal(("SEL.cpy", 7, 3), PlaceOf(result.Text, "EE"));
        Assert.Equal(("t.cob", 3, 3), PlaceOf(result.Text, "AFTER"));
    }

    [Theory, MemberData(nameof(Editions))]
    public void AnOmittedLineInsideAMatch_IsStillKnownAsOmitted(int edition)
    {
        // The listing marks each omitted line by its place in the resultant text, so a replacement does not swallow one.
        var (result, _, _) = Manipulate(Across, CopyAcross, edition);
        var omitted = result.Text.Lines.Where(l => l.Omitted).Select(l => l.Origin.Line);
        Assert.Equal([4], omitted);
    }

    [Theory, MemberData(nameof(Editions))]
    public void ADefineInsideAMatch_StandsOnItsOwnLine_BetweenTheTextBeforeAndAfterIt(int edition)
    {
        var (result, _, _) = Manipulate("  AA\n>>DEFINE W AS 5\n  BB CC\n", "COPY SEL REPLACING ==AA BB== BY ==NEW==.\n", edition);
        var define = Assert.Single(result.CompilationVariables);
        Assert.Equal("W", define.Name);
        Assert.InRange(define.Line, LineOf(result.Text, "NEW") + 1, LineOf(result.Text, "CC") - 1);
        Assert.Equal(define.Line, Assert.Single(result.Encounters).Line);
        Assert.Equal(3, result.Text.Lines[define.Line - 1].Origin.Line);
    }

    [Theory, MemberData(nameof(Editions))]
    public void ReplaceStatement_KeepsADefineInsideItsMatchTheSameWay(int edition)
    {
        var (result, _, _) = Manipulate("", "REPLACE ==AA BB== BY ==NEW==.\n  AA\n>>DEFINE W AS 5\n  BB CC\n", edition);
        var define = Assert.Single(result.CompilationVariables);
        Assert.InRange(define.Line, LineOf(result.Text, "NEW") + 1, LineOf(result.Text, "CC") - 1);
    }

    [Fact]
    public void WithAListing_TheChangedLineAndTheNestedInclusionKeepTheirPlaces()
    {
        // §2023:7.2.3.4 GR10 refuses the nested COPY; the listing of the refused program still places its text.
        File.WriteAllText(Path.Combine(TempDir, "INNER.cpy"), ">>SOURCE FORMAT IS FREE\n  INNER-1\n  INNER-2\n");
        var (result, diagnostics, trace) = Manipulate("  AA\n>>IF V = 1\n  BB\n>>END-IF\n  CC\nCOPY INNER.\n  DD\n",
            ">>DEFINE V AS 1\nCOPY SEL REPLACING ==AA BB CC== BY ==NEW==.\n", 2023, listing: true);
        Assert.Contains(diagnostics.Diagnostics, d => d.Code == "COBOL1640");
        Assert.Equal(2, trace.Inclusions.Count);
        var (outer, inner) = (trace.Inclusions[0], trace.Inclusions[1]);
        Assert.True(outer.Holds(LineOf(result.Text, "NEW")) && outer.Holds(LineOf(result.Text, "DD")));
        Assert.True(inner.Holds(LineOf(result.Text, "INNER-1")) && inner.Holds(LineOf(result.Text, "INNER-2")));
        Assert.False(inner.Holds(LineOf(result.Text, "NEW")) || inner.Holds(LineOf(result.Text, "DD")));
        var replaced = Assert.Single(trace.ReplacedLines);
        Assert.Equal((outer.Id, 2), (replaced.Inclusion, replaced.Origin.Line));
    }

    [Fact]
    public void TheDivisionAfterTheCopy_IsTheOneTheReplacedTextEndsIn()
    {
        // The library text enters the PROCEDURE DIVISION only once it is replaced, so REMARKS in the library text after it is a
        // paragraph-name, not the comment-entry paragraph of an IDENTIFICATION DIVISION. LEADING names no whole word the
        // cursor reads, so nothing else would tell it.
        File.WriteAllText(Path.Combine(TempDir, "PARA.cpy"), ">>SOURCE FORMAT IS FREE\nREMARKS. DISPLAY \"R\".\n");
        var (result, diagnostics, _) = Manipulate("PROCEDURE DIVX.\n",
            "IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\nCOPY SEL REPLACING TRAILING ==X== BY ==ISION==.\nCOPY PARA.\n", 2002);
        Assert.False(diagnostics.HasErrors, string.Join("\n", diagnostics.Diagnostics));
        Assert.Contains("PROCEDURE DIVISION.", result.Text.Text);
        string[] lines = result.Text.Text.Split('\n');
        Assert.Contains("REMARKS. DISPLAY \"R\".", lines);
        Assert.DoesNotContain(lines, TextCarrier.CommentEntry.IsLine);
    }

    [Theory, MemberData(nameof(Editions))]
    public void TheFalsePathOfLibraryText_IsJudgedAsWritten(int edition)
    {
        // The rule is of "the initial source text and library text" (§2023:7.2.1), so a constant entry with a FROM phrase that only
        // the replacing action would make correct is refused, and the replacing action is not asked.
        var (_, diagnostics, _) = Manipulate(">>IF V = 2\n01 C CONSTANT FROM :V:.\n>>END-IF\n",
            ">>DEFINE V AS 1\nCOPY SEL REPLACING ==:V:== BY ==V==.\n", edition);
        Assert.Equal("COBOL0001", Assert.Single(diagnostics.Diagnostics, d => d.IsError).Code);
    }

    [Theory, MemberData(nameof(ElementsAReplacingActionWouldCorrect))]
    public void AnElementAReplacingActionWouldCorrect_IsRefusedAsWritten_OnEitherPath(int edition, string element, string phrase, string code)
    {
        // §2023:7.2.1, §2014:7.2, §2002:7.1: literals and constant entries specifying a FROM phrase "shall be syntactically correct in
        // the initial source text and library text", so on the compiled path too the phrase comes too late, and the refusal names the rule.
        foreach (string text in new[] { element, ">>IF V = 2\n" + element + "\n>>END-IF" })
        {
            var (_, diagnostics, _) = Manipulate(text + "\n", $">>DEFINE V AS 1\nCOPY SEL REPLACING {phrase}.\n", edition);
            var error = Assert.Single(diagnostics.Diagnostics, d => d.IsError);
            Assert.Equal(code, error.Code);
            Assert.Contains("shall be syntactically correct in the initial source text and library text", error.Message);
        }
    }

    public static readonly TheoryData<int, string, string, string> ElementsAReplacingActionWouldCorrect = Cross(
        ("01 C CONSTANT FROM :V:.", "==:V:== BY ==V==", "COBOL0001"),
        ("01 C CONSTANT IS GLOBAL FROM V :P:.", "==:P:== BY ====", "COBOL0001"),
        ("01 :N: CONSTANT FROM V.", "==:N:== BY ==C==", "COBOL0001"),
        ("01 C-:N:-X CONSTANT FROM V.", "==:N:== BY ==C==", "COBOL0001"),
        (":L: C CONSTANT FROM V.", "==:L:== BY ==01==", "COBOL0001"),
        ("05 C CONSTANT FROM V.", "==05== BY ==01==", "COBOL0001"),
        ("01 CONSTANT FROM V.", "==01== BY ==01 C==", "COBOL0001"),
        ("01 C CONSTANT :G: FROM V.", "==:G:== BY ==GLOBAL==", "COBOL0001"));

    [Theory, MemberData(nameof(IncorrectLiteralsOfAReplacingPhrase))]
    public void AnIncorrectLiteralOfAReplacingPhrase_IsRefusedWhereItIsWritten(int edition, string literal, string phrase, string code)
    {
        // The statement is initial source text itself, so its literals are held to the same sentence whether they match the library
        // text or not, and in the false path of an IF directive too, where nothing is replaced. A literal of the library text that
        // matches is a second one.
        foreach (string text in new[] { "DISPLAY " + literal + ".", "DISPLAY 1." })
            foreach (string condition in new[] { "V = 1", "V = 2" })
            {
                var (_, diagnostics, _) = Manipulate(text + "\n", $">>DEFINE V AS 1\n>>IF {condition}\nCOPY SEL REPLACING {phrase}.\n>>END-IF\n", edition);
                var errors = diagnostics.Diagnostics.Where(d => d.IsError).ToList();
                bool replaced = condition == "V = 1" && text != "DISPLAY 1." && !phrase.Contains("X\"41\"== BY");
                Assert.Equal(replaced ? 2 : 1, errors.Count);
                Assert.Contains("(3,", errors[0].ToString(), StringComparison.Ordinal);
                Assert.All(errors, error => Assert.Equal(code, error.Code));
                Assert.All(errors, error => Assert.Contains("shall be syntactically correct in the initial source text and library text", error.Message));
            }
    }

    public static readonly TheoryData<int, string, string, string> IncorrectLiteralsOfAReplacingPhrase = Cross(
        ("X\"ZZ\"", "==X\"ZZ\"== BY ==X\"41\"==", "COBOL2630"),
        ("B\"12\"", "==B\"12\"== BY ==B\"11\"==", "COBOL2630"),
        ("X\"41\"", "==X\"41\"== BY ==X\"4\"==", "COBOL1635"));

    [Theory, MemberData(nameof(TextTheRuleDoesNotReach))]
    public void TextTheRuleDoesNotReach_IsReplaced(int edition, string text, string phrase, string expected)
    {
        var (result, diagnostics, _) = Manipulate(text + "\n", $">>DEFINE V AS 1\nCOPY SEL REPLACING {phrase}.\n", edition);
        Assert.False(diagnostics.HasErrors, string.Join("\n", diagnostics.Diagnostics));
        Assert.Contains(expected, result.Text.Text);
    }

    public static readonly TheoryData<int, string, string, string> TextTheRuleDoesNotReach = Cross(
        ("01 C CONSTANT FROM V.", "==C== BY ==D==", "01 D CONSTANT FROM V."),               // correct as written
        ("01 :N: CONSTANT AS 7.", "==:N:== BY ==D==", "01 D CONSTANT AS 7."),               // no FROM phrase
        ("01 C CONSTANT FROM V", "==C== BY ==D==", "01 D CONSTANT FROM V"),                 // the period follows the COPY statement
        ("01 :R: PIC X.\n01 C CONSTANT FROM V.", "==:R:== BY ==D==", "01 D PIC X."),        // the match is in another entry
        ("MOVE :A: TO CONSTANT FROM.", "==:A:== BY ==D==", "MOVE D TO"));                   // no constant entry

    private static TheoryData<int, string, string, string> Cross(params (string A, string B, string C)[] cases)
    {
        var data = new TheoryData<int, string, string, string>();
        foreach (int edition in new[] { 2002, 2014, 2023 })
            foreach (var (a, b, c) in cases) data.Add(edition, a, b, c);
        return data;
    }
}
