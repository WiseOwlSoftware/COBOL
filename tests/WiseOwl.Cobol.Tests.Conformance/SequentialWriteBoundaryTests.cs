// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// §1985:VII.4.7.4 GR14 (kb/Work PB5373 class 4): "When an attempt is made to write beyond the externally defined boundaries of a sequential file, an exception condition exists and the contents of the
/// record area are unaffected": (a) the I-O status is set "to a value indicating a boundary violation" and (b) "If a USE AFTER STANDARD EXCEPTION declarative is explicitly or implicitly specified for the
/// file-name ..., that declarative procedure will then be executed." Clause (c), no declarative: "the result is undefined", so nothing is asserted for it.
/// <para>What the boundary IS belongs to the implementor, and docs/CONFORMANCE.md DOC-A.1-108 states it: the capacity of the host medium, answered at the WRITE with status 34 (§1985:VII.1.3.5 GRL2.3 b: "A permanent error exists because of a boundary violation; an attempt is made to
/// write beyond the externally defined boundaries of a sequential file"). The one host medium that is full by construction is Linux's <c>/dev/full</c>, as in
/// <see cref="ReportLineRefusalConformanceTests"/>; a host without it reports the test as skipped (<see cref="FullMediumTheoryAttribute"/>). On Windows the boundary that needs no full medium is the largest file of
/// a volume (<see cref="LargestFile"/>, kb/Work PB9190), which OPEN EXTEND starts at.</para>
/// <para>COBOL-2002 names the value: "the execution of the WRITE statement is unsuccessful and the I-O status value of the write file connector is set to '34'"
/// (§2002:14.8.47.3 GR19; §2002:9.1.12.5 GR3). COBOL-2014 says the same: §2014:14.9.47.3 GR20, "the I-O status value of the write file
/// connector is set to '34'", and §2014:9.1.12.5 GR3, a boundary violation is "an attempt is made to write outside the
/// externally-defined boundaries of a physical sequential file".</para>
/// </summary>
public sealed class SequentialWriteBoundaryTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB5373B.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT F ASSIGN TO "/dev/full" ORGANIZATION IS SEQUENTIAL
                       FILE STATUS IS FS.
               DATA DIVISION.
               FILE SECTION.
               FD  F.
               01  REC PIC X(512).
               WORKING-STORAGE SECTION.
               01  FS PIC XX.
               01  N PIC 9(6) VALUE 0.
               01  USE-COUNT PIC 9 VALUE 0.
               PROCEDURE DIVISION.
               DECLARATIVES.
               U SECTION.
                   USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
               U1.
                   ADD 1 TO USE-COUNT.
               END DECLARATIVES.
               MAIN SECTION.
               M1.
                   OPEN OUTPUT F.
                   DISPLAY "OPEN FS=" FS " USE=" USE-COUNT.
                   MOVE ALL "X" TO REC.
                   PERFORM W1 UNTIL FS NOT = "00" OR N > 100000.
                   DISPLAY "WRITE FS=" FS " USE=" USE-COUNT.
                   IF REC = ALL "X" DISPLAY "RECORD AREA UNAFFECTED".
                   STOP RUN.
               W1.
                   ADD 1 TO N.
                   WRITE REC.
        """;

    /// <summary>The write that meets the full medium ends with status 34, runs the file's USE procedure once, and leaves the record area as the program set it.</summary>
    [FullMediumTheory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    public void AWriteBeyondTheBoundary_SetsTheBoundaryStatus_RunsTheUseDeclarative_AndLeavesTheRecordAreaAlone(int edition)
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition, InitialReferenceFormat.Fixed).CompileAndRun(Source);
        Assert.True(ok, $"WiseOwl COBOL failed: {detail}");
        Assert.Equal("OPEN FS=00 USE=0\nWRITE FS=34 USE=1\nRECORD AREA UNAFFECTED", stdout.ReplaceLineEndings("\n").TrimEnd('\n'));
    }

    /// <summary>The write past the largest file of a Windows volume, by a connector that shares the file with no other and, from COBOL-2002 on, by one that shares it with all.</summary>
    [LargestFileTheory]
    [InlineData(85, false)]
    [InlineData(2002, false)]
    [InlineData(2002, true)]
    [InlineData(2014, false)]
    [InlineData(2014, true)]
    [InlineData(2023, false)]
    [InlineData(2023, true)]
    public void AWritePastTheLargestFile_SetsTheBoundaryStatus_RunsTheUseDeclarative_AndLeavesTheRecordAreaAlone(int edition, bool shared)
    {
        using var file = new LargestFile();
        string assign = $"SELECT F ASSIGN TO\n                   \"{file.Path}\"\n                   ORGANIZATION IS SEQUENTIAL" + (shared ? "\n                   SHARING WITH ALL OTHER LOCK MODE IS AUTOMATIC" : "");
        string source = Source.Replace("SELECT F ASSIGN TO \"/dev/full\" ORGANIZATION IS SEQUENTIAL", assign, StringComparison.Ordinal).Replace("OPEN OUTPUT F", "OPEN EXTEND F", StringComparison.Ordinal);
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition, InitialReferenceFormat.Free).CompileAndRun(source);
        Assert.True(ok, $"WiseOwl COBOL failed: {detail}");
        Assert.Equal("OPEN FS=00 USE=0\nWRITE FS=34 USE=1\nRECORD AREA UNAFFECTED", stdout.ReplaceLineEndings("\n").TrimEnd('\n'));
        Assert.Equal(LargestFile.Bytes, new FileInfo(file.Path).Length);
    }
}
