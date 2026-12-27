// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A message that names a second line names the line the programmer wrote: the line of the source file, and for a line of a
/// copybook that line and the copybook. A COPY statement of a longer text stands before every line asked for here, so a line counted in the
/// text after COPY is another number.</summary>
public sealed class MessageLineAfterCopyTests : WiseOwlCobolTestBase
{
    /// <summary>Lines 1 to 6 of every program: five lines come out of the COPY statement on line 5.</summary>
    private const string Head = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. LINEAFT.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               COPY FIVE.
               PROCEDURE DIVISION.

        """;

    [Fact]
    public void ADirectiveInsideAStatement() => Says("""
               P1.
                   MOVE
               >>FLAG-14 ON
                     "a" TO C1.
                   STOP RUN.
        """, "COBOL2344", "directive on line 9 is written inside the MOVE statement starting on line 8 ");

    /// <summary>The same two lines, both of the copybook INSIDE.</summary>
    [Fact]
    public void ADirectiveInsideAStatementOfACopybook() => Says("""
               P1.
                   COPY INSIDE.
                   STOP RUN.
        """, "COBOL2344", "directive on line 3 of INSIDE.cpy is written inside the MOVE statement starting on line 2 of INSIDE.cpy ");

    [Fact]
    public void ADirectiveInsideAnExceptionCheckingPerform() => Says("""
               P1.
                   PERFORM
                       DISPLAY C1
               >>TURN EC-ALL CHECKING ON
                       DISPLAY C2
                   WHEN EC-ALL
                       CONTINUE
                   END-PERFORM.
                   STOP RUN.
        """, "COBOL2187", "directive on line 10 is written");

    [Fact]
    public void TwoParagraphsOfOneName() => Says("""
               P1.
                   DISPLAY C1.
               P1.
                   DISPLAY C2.
               P2.
                   PERFORM P1.
                   STOP RUN.
        """, "COBOL2121", "at line 7; paragraph 'P1' (in no section) at line 9)");

    [Fact]
    public void TwoSectionsOfOneName() => Says("""
               S1 SECTION.
               P1.
                   DISPLAY C1.
               S1 SECTION.
               P2.
                   DISPLAY C2.
               S2 SECTION.
               P3.
                   PERFORM S1.
                   STOP RUN.
        """, "COBOL2121", "section 'S1' at line 7; section 'S1' at line 10)");

    /// <summary>§2023:14.9.28.3 SR8: UNTIL EXIT in the range of a PERFORM with a TEST phrase.</summary>
    [Fact]
    public void UntilExitUnderAPerformWithTest() => Says("""
               P1.
                   PERFORM P2 WITH TEST AFTER UNTIL C1 = "a".
                   STOP RUN.
               P2.
                   PERFORM UNTIL EXIT
                       EXIT PERFORM
                   END-PERFORM.
        """, "COBOL2954", "the PERFORM statement at line 8,");

    private void Says(string rest, string code, string words)
    {
        string folder = Path.Combine(TempDir, Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(folder);
        File.WriteAllText(Path.Combine(folder, "FIVE.cpy"), string.Concat(Enumerable.Range(1, 5).Select(i => $"       01 C{i} PIC X.\n")));
        File.WriteAllText(Path.Combine(folder, "INSIDE.cpy"), "           DISPLAY C1.\n           MOVE\n       >>FLAG-14 ON\n             \"a\" TO C1.\n");
        string source = Path.Combine(folder, "m.cob");
        File.WriteAllText(source, (Head + rest).ReplaceLineEndings("\n") + "\n");
        var result = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Latest, CopyPaths: [folder], CheckOnly: true,
            SourceFormat: InitialReferenceFormat.Fixed), new WiseOwl.Cobol.Backend.CSharp.RoslynBackend());
        string said = string.Join("\n", result.Diagnostics);
        Assert.True(said.Split('\n').Any(line => line.Contains(code, StringComparison.Ordinal) && line.Contains(words, StringComparison.Ordinal)), $"no {code} says '{words}':\n{said}");
    }
}
