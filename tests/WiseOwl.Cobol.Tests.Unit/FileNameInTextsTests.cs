// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A text a person reads, a run-time message or a comment of the generated C#, names a file as the source does, by the file-name its
/// SELECT clause declares (§2023:12.4.5.2). The key the run unit registers the file under also holds its program's name; it is the runtime's, and no such text prints it.
/// </summary>
public sealed class FileNameInTextsTests : WiseOwlCobolTestBase
{
    [Fact]
    public void ACommentNamesAFileByItsFileName()
    {
        string path = Path.Combine(TempDir, "gfn.cob");
        File.WriteAllText(path, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. GFNPROG.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT Work-File ASSIGN TO "gfn.wrk".
                       SELECT In-One ASSIGN TO "gfn1.dat".
                       SELECT In-Two ASSIGN TO "gfn2.dat".
                       SELECT Out-File ASSIGN TO "gfn3.dat" FILE STATUS IS FS.
                   DATA DIVISION.
                   FILE SECTION.
                   SD Work-File.
                   01 WR.
                      05 WK PIC X(4).
                   FD In-One.
                   01 R1 PIC X(4).
                   FD In-Two.
                   01 R2 PIC X(4).
                   FD Out-File.
                   01 R3 PIC X(4).
                   WORKING-STORAGE SECTION.
                   01 FS PIC XX.
                   PROCEDURE DIVISION.
                   DECLARATIVES.
                   D1 SECTION.
                       USE AFTER STANDARD ERROR PROCEDURE ON Out-File.
                   D1-P.
                       DISPLAY FS.
                   END DECLARATIVES.
                   MAIN SECTION.
                   MAIN-P.
                       SORT Work-File ON ASCENDING KEY WK
                           USING In-One GIVING Out-File.
                       MERGE Work-File ON ASCENDING KEY WK
                           USING In-One In-Two GIVING Out-File.
                       OPEN INPUT Out-File.
                       STOP RUN.
            """);
        var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(2023), Path.Combine(TempDir, "gfn.dll"),
            SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
        var comments = File.ReadLines(result.GeneratedSourcePath!).Where(l => l.Contains("// ", StringComparison.Ordinal))
            .Select(l => l[l.IndexOf("// ", StringComparison.Ordinal)..]).ToList();
        Assert.Contains(comments, c => c.StartsWith("// SORT Work-File ", StringComparison.OrdinalIgnoreCase));
        Assert.Contains(comments, c => c.StartsWith("// MERGE Work-File ", StringComparison.OrdinalIgnoreCase));
        Assert.DoesNotContain(comments, c => c.Contains("GFNPROG::", StringComparison.OrdinalIgnoreCase));
    }

    /// <summary>"If the file referenced by file-name-2 is in an open mode when this phase commences, the EC-SORT-MERGE-FILE-OPEN exception
    /// condition is set to exist" (§2023:14.9.40.4 GR9a). It is a fatal condition (§2002:14.5.12.1.5 Table 14), and with no USE procedure the run ends with its
    /// message; COBOL 2023 has the SORT statement alone end (§2023:14.6.13.1.3 GR2), so the program is one of 2002.</summary>
    [Fact]
    public void AConditionOfASortStatementNamesItsFiles()
    {
        var (ok, _, detail) = CompileAndRun("""
            >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. FNTPROG.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT Work-File ASSIGN TO "fnt.wrk".
                       SELECT In-One ASSIGN TO "fnt1.dat".
                       SELECT Out-File ASSIGN TO "fnt2.dat".
                   DATA DIVISION.
                   FILE SECTION.
                   SD Work-File.
                   01 WR.
                      05 WK PIC X(4).
                   FD In-One.
                   01 R1 PIC X(4).
                   FD Out-File.
                   01 R3 PIC X(4).
                   PROCEDURE DIVISION.
                   MAIN-P.
                       OPEN OUTPUT In-One.
                       SORT Work-File ON ASCENDING KEY WK
                           USING In-One GIVING Out-File.
                       STOP RUN.
            """, dialectLevel: 2002);
        Assert.False(ok);
        Assert.Contains("SORT/MERGE on Work-File: the USING/GIVING file In-One is open", detail, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("FNTPROG::", detail, StringComparison.OrdinalIgnoreCase);
    }
}
