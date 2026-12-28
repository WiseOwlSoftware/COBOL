// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ISO §2023:7.3.3 SR8b: a compiler directive may be specified anywhere in a compilation group EXCEPT
/// "within a source text manipulation statement". The merged driver takes every directive line out of the text, so the
/// only place the violation is visible is there: the text since a COPY or REPLACE keyword has no separator period yet.
/// <c>OpenStatementReader</c> answers that question for both statements; every case here runs the real
/// merged driver. The directive that logical conversion consumes adds a case (<c>&gt;&gt;SOURCE FORMAT</c>, §2023:6.5 GR1):
/// it leaves a blank line, which the driver recognizes through the converted text's reference-format map, and inside a
/// REPLACING operand's pseudo-text the diagnostic names §2023:7.2.3.3 SR10 / §2023:7.2.4.3 SR10 too.
/// </summary>
public sealed class DirectiveWithinStatementTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("WiseOwlCobol_PB1384_");

    public void Dispose() { ScratchDirectory.Remove(_dir); }

    private (string Text, DiagnosticBag Diags) Run(string mainText)
    {
        File.WriteAllText(Path.Combine(_dir, "cb1.cpy"), " DISPLAY \"CB1\".\n");
        var bag = new DiagnosticBag();
        var copy = new CopyProcessor([_dir], bag, EditionInfo.Of(2023, false));
        string text = ManipulatedText.Of(mainText, copy,
            WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, diagnostics: bag, sourcePath: "t.cob", dialectLevel: 2023);
        return (text, bag);
    }

    [Theory]
    [InlineData(" DISPLAY A.", null)]                                          // no statement at all
    [InlineData(" COPY cb1.", null)]                                           // finished by its period
    [InlineData(" COPY cb1", "COPY")]                                          // open: no period yet
    [InlineData(" COPY", "COPY")]
    [InlineData(" COPY cb1 REPLACING ==A== BY ==B==", "COPY")]                 // open after its pseudo-text
    [InlineData(" COPY cb1 REPLACING ==A. B== BY ==C==.", null)]               // a period INSIDE pseudo-text ends nothing
    [InlineData(" COPY cb1 REPLACING ==A. B== BY ==C. D==", "COPY")]           // ... so this one is still open
    [InlineData(" REPLACE ==A== BY", "REPLACE")]
    [InlineData(" REPLACE ==A== BY ==B==.", null)]
    [InlineData(" REPLACE OFF.", null)]
    [InlineData(" REPLACE ==A== BY ==B==. COPY cb1", "COPY")]                  // the LAST statement decides
    [InlineData(" COPY cb1. REPLACE ==A== BY ==B==", "REPLACE")]
    [InlineData(" DISPLAY \"COPY\".", null)]                                    // a literal is not a keyword
    public void TheStatementTheTextEndsInside_IsNamedByTheDirectiveThatInterruptsIt(string text, string? expected)
    {
        // The text, then a directive line: the driver asks whether the text so far is inside a statement.
        var (_, bag) = Run(" PROCEDURE DIVISION.\n" + text + "\n >>DEFINE VV AS 1\n");
        var found = bag.Diagnostics.Where(x => x.Code == "COBOL2697").ToArray();
        if (expected is null) Assert.Empty(found);
        else Assert.Contains(expected + " statement", Assert.Single(found).Message);
    }

    [Fact] // the open statement's text is carried from its KEYWORD, not from the start of the block: a finished statement
           // earlier in the same block does not make a later directive look interrupted
    public void AFinishedStatementEarlierInTheBlock_IsNotCarried()
    {
        var (_, bag) = Run(" PROCEDURE DIVISION.\n COPY cb1.\n DISPLAY A. COPY cb1\n >>DEFINE VV AS 1\n .\n >>DEFINE WW AS 2\n");
        Assert.Equal([3], bag.Diagnostics.Where(x => x.Code == "COBOL2697").Select(x => x.Location!.Value.Line).ToArray());   // 0-based
    }

    [Theory] // §2023:7.3.3 SR8b: each is COBOL2697, at the directive's own line
    [InlineData(" PROCEDURE DIVISION.\n COPY\n >>DEFINE VV AS 1\n cb1.\n", "COPY")]
    [InlineData(" PROCEDURE DIVISION.\n COPY cb1\n >>DEFINE VV AS 1\n .\n", "COPY")]
    [InlineData(" PROCEDURE DIVISION.\n REPLACE ==AA== BY\n >>DEFINE VV AS 1\n ==BB==.\n DISPLAY \"AA\".\n", "REPLACE")]
    [InlineData(" PROCEDURE DIVISION.\n REPLACE ==AA== BY ==BB==\n >>DEFINE VV AS 1\n .\n", "REPLACE")]
    [InlineData(" PROCEDURE DIVISION.\n REPLACE ==AA== BY\n >>TURN EC-ALL ON\n ==BB==.\n", "REPLACE")]   // a directive a downstream stage keeps
    public void DirectiveInsideAStatement_IsDiagnosedByName(string source, string keyword)
    {
        var (_, bag) = Run(source);
        var d = Assert.Single(bag.Diagnostics, x => x.Code == "COBOL2697");
        Assert.Contains(keyword + " statement", d.Message);
        Assert.Equal(2, d.Location!.Value.Line);   // 0-based: the directive is the third physical line
    }

    /// <summary>One statement with directive lines in it is one fault: the first line is reported, the message names the line the statement
    /// begins on and, inside pseudo-text, the line of the delimiter that is open there, and nothing else is reported of the statement.</summary>
    [Theory]
    [InlineData(" PROCEDURE DIVISION.\n\n COPY\n >>DEFINE VV AS 1\n >>DEFINE WW AS 2\n cb1.\n", 3, "begins at line 3 and has no separator period before this line")]
    [InlineData(" PROCEDURE DIVISION.\n COPY cb1\n >>DEFINE VV AS 1\n REPLACING ==A== BY\n >>TURN EC-ALL OFF\n ==B==.\n", 2, "begins at line 2 and has no separator period")]
    [InlineData(" PROCEDURE DIVISION.\n COPY cb1\n >>IF 1 = 2\n REPLACING ==A== BY\n >>END-IF\n .\n", 2, "begins at line 2 and has no separator period")]
    [InlineData(" REPLACE ==A== BY\n == B.\n DISPLAY A.\n >>TURN EC-ALL OFF\n DISPLAY A.\n >>TURN EC-ALL ON\n STOP RUN.\n", 3, "begins at line 1 and the pseudo-text that == opens at line 2 is not closed before this line")]
    [InlineData(" COPY cb1 REPLACING ==A==\n BY == B.\n DISPLAY A.\n >>TURN EC-ALL OFF\n COPY cb1.\n >>TURN EC-ALL ON\n COPY cb1.\n", 3, "begins at line 1 and the pseudo-text that == opens at line 2 is not closed")]
    [InlineData(" REPLACE ==A== BY == B.\n >>TURN EC-ALL OFF\n IF A ==B DISPLAY A.\n >>TURN EC-ALL ON\n STOP RUN.\n", 1, "begins at line 1 and the pseudo-text that == opens at line 1 is not closed")]
    [InlineData(" REPLACE ==A== BY ==B==\n >>TURN EC-ALL OFF\n DISPLAY \"X\".\n", 1, "begins at line 1 and has no separator period")]
    [InlineData(" REPLACE ==A== BY == >>\n B\n >>TURN EC-ALL OFF\n >>TURN EC-ALL ON\n ==.\n", 2, "== opens at line 1 is not closed")]
    public void DirectivesInOneStatement_AreOneReport(string source, int line, string says)
    {
        var d = Assert.Single(Run(source).Diags.Diagnostics);
        Assert.Equal("COBOL2697", d.Code);
        Assert.Equal(line, d.Location!.Value.Line);   // 0-based
        Assert.Contains(says, d.Message);
    }

    [Fact] // an error the statement has before its first directive line is a fault of its own
    public void AnErrorBeforeTheDirective_IsReportedToo()
    {
        var (_, bag) = Run(" REPLACE ==A B== TO ==B==\n >>TURN EC-ALL OFF\n .\n");
        Assert.Equal(["COBOL2449", "COBOL2697"], bag.Diagnostics.Select(x => x.Code).Order());
    }

    [Fact] // two statements, each with a directive line in it, are two faults
    public void TwoStatements_AreTwoReports()
    {
        var (_, bag) = Run(" PROCEDURE DIVISION.\n COPY\n >>DEFINE VV AS 1\n cb1. REPLACE ==A==\n >>DEFINE WW AS 2\n BY ==B==.\n");
        Assert.Equal([2, 4], bag.Diagnostics.Where(x => x.IsError).Select(x => x.Location!.Value.Line).ToArray());
    }

    [Fact] // §2023:7.2.4.3 SR10: a directive line that library text puts into the pseudo-text of a REPLACE statement
    public void ADirectiveLineOfLibraryTextInPseudoText_IsRefused()
    {
        File.WriteAllText(Path.Combine(_dir, "cb3.cpy"), " DISPLAY \"X\"\n >>TURN EC-ALL OFF\n");
        var (_, bag) = Run(" REPLACE ==A== BY ==\n COPY cb3.\n ==.\n");
        Assert.Equal("COBOL2572", Assert.Single(bag.Diagnostics).Code);
    }

    [Theory] // the text since the statement began is read once, however many directive lines ask of it: the bytes allocated count the work
    [InlineData(" REPLACE ==AAA== BY ==BBB.\n")]
    [InlineData(" REPLACE ==AAA== BY ==BBB==.\n")]
    [InlineData(" COPY cb1 REPLACING ==AAA== BY ==BBB.\n")]
    public void ManyDirectiveLines_ReadTheStatementOnce(string statement)
    {
        long Read(int count)
        {
            string source = statement + string.Concat(Enumerable.Repeat(" DISPLAY A.\n >>TURN EC-SIZE CHECKING ON\n", count));
            long before = GC.GetAllocatedBytesForCurrentThread();
            Run(source);
            return GC.GetAllocatedBytesForCurrentThread() - before;
        }
        Read(100);
        var (few, many) = (Read(500), Read(4000));
        Assert.True(many < 12 * few, $"{many} bytes for 4000 directive lines, {few} for 500");
    }

    [Theory] // the converse: a directive BETWEEN statements, or after a finished one, is anywhere else a directive may be
    [InlineData(" PROCEDURE DIVISION.\n COPY cb1.\n >>DEFINE VV AS 1\n DISPLAY \"X\".\n")]
    [InlineData(" PROCEDURE DIVISION.\n REPLACE ==AA== BY ==BB==.\n >>DEFINE VV AS 1\n DISPLAY \"AA\".\n")]
    [InlineData(" PROCEDURE DIVISION.\n >>DEFINE VV AS 1\n COPY cb1.\n >>IF VV = 1\n DISPLAY \"X\".\n >>END-IF\n")]
    [InlineData(" PROCEDURE DIVISION.\n DISPLAY\n >>DEFINE VV AS 1\n \"X\".\n")]   // §2023:7.3.3 SR8 allows it inside a DISPLAY statement
    public void DirectiveOutsideAStatement_IsNotDiagnosed(string source)
        => Assert.DoesNotContain(Run(source).Diags.Diagnostics, x => x.Code == "COBOL2697");

    /// <summary>The compilation group as the front end reads it: raw fixed-form text through the §2023:6.5 logical conversion
    /// (which DISCARDS a <c>&gt;&gt;SOURCE FORMAT</c> line, §2023:6.5 GR1), the conversion's reference-format map registered with
    /// the COPY processor, then the merged driver over the converted text.</summary>
    private (string Text, DiagnosticBag Diags) RunConverted(string fixedFormText, string? copybook = null)
    {
        File.WriteAllText(Path.Combine(_dir, "cb1.cpy"), " DISPLAY \"CB1\".\n");
        if (copybook is not null) File.WriteAllText(Path.Combine(_dir, "cb2.cpy"), copybook);
        var bag = new DiagnosticBag();
        var copy = new CopyProcessor([_dir], bag, EditionInfo.Of(2023, false));
        var converted = LogicalLineConverter.NormalizeToFreeFormMapped(fixedFormText, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob", true, out var formats);
        copy.RegisterReferenceFormat("t.cob", formats);
        var text = ManipulatedText.Mapped(converted, copy,
            WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, bag, "t.cob", 2023).Text;
        return (text, bag);
    }

    [Theory] // §2023:7.3.3 SR8b for the directive logical conversion consumes: the line is blank by the time the driver walks it
    [InlineData("       COPY cb1 REPLACING ==A\n       >>SOURCE FORMAT FIXED\n       == BY ==B==.\n", "COPY", "§2023:7.2.3.3 SR10")]
    [InlineData("       REPLACE ==A== BY ==B\n       >>SOURCE FORMAT FIXED\n       C==.\n", "REPLACE", "§2023:7.2.4.3 SR10")]
    [InlineData("       REPLACE LEADING ==A\n       >>SOURCE FORMAT FIXED\n       == BY ==B==.\n", "REPLACE", "§2023:7.2.4.3 SR10")]
    [InlineData("       COPY\n       >>SOURCE FORMAT FIXED\n       cb1.\n", "COPY", null)]                  // inside the statement, not inside pseudo-text
    [InlineData("       REPLACE ==A== BY ==B==\n       >>SOURCE FORMAT FIXED\n       .\n", "REPLACE", null)]
    public void SourceFormatDirectiveInsideAStatement_IsDiagnosed(string statement, string keyword, string? pseudoTextRule)
    {
        var (_, bag) = RunConverted("       PROCEDURE DIVISION.\n" + statement);
        var d = Assert.Single(bag.Diagnostics, x => x.Code == "COBOL2697");
        Assert.Contains(keyword + " statement", d.Message);
        Assert.Equal(2, d.Location!.Value.Line);   // 0-based: the directive is the third physical line
        if (pseudoTextRule is null) Assert.DoesNotContain("pseudo-text, which", d.Message);
        else Assert.Contains("inside pseudo-text, which " + pseudoTextRule + " also forbids", d.Message);
    }

    [Fact] // a statement split by two discarded directive lines is reported once, like one split by two kept ones
    public void StatementSplitByTwoSourceFormatDirectives_IsReportedOnce()
    {
        var (_, bag) = RunConverted("       PROCEDURE DIVISION.\n       COPY\n       >>SOURCE FORMAT FIXED\n       >>SOURCE FORMAT FIXED\n       cb1.\n");
        Assert.Equal([2], bag.Diagnostics.Where(x => x.Code == "COBOL2697").Select(x => x.Location!.Value.Line).ToArray());
    }

    [Fact] // the discarded line of LIBRARY text is asked of the library text's own map
    public void SourceFormatDirectiveInsideAStatementOfLibraryText_IsDiagnosed()
    {
        var (_, bag) = RunConverted("       PROCEDURE DIVISION.\n       COPY cb2.\n",
            copybook: "       REPLACE ==A== BY\n       >>SOURCE FORMAT FIXED\n       ==B==.\n");
        var d = Assert.Single(bag.Diagnostics, x => x.Code == "COBOL2697");
        Assert.Contains("REPLACE statement", d.Message);
    }

    [Theory] // the converse: a >>SOURCE FORMAT line between statements is where a directive may be
    [InlineData("       COPY cb1.\n       >>SOURCE FORMAT FIXED\n       DISPLAY \"X\".\n")]
    [InlineData("       REPLACE ==AA== BY ==BB==.\n       >>SOURCE FORMAT FIXED\n       DISPLAY \"AA\".\n")]
    [InlineData("       DISPLAY\n       >>SOURCE FORMAT FIXED\n       \"X\".\n")]   // §2023:7.3.3 SR8 allows it inside a DISPLAY statement
    public void SourceFormatDirectiveOutsideAStatement_IsNotDiagnosed(string statement)
        => Assert.DoesNotContain(RunConverted("       PROCEDURE DIVISION.\n" + statement).Diags.Diagnostics,
            x => x.Code == "COBOL2697");
}
