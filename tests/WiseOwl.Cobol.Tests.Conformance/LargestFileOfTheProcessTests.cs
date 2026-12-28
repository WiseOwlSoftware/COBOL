// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;                             // ProcessObserver — the ONE child-process observer
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// A program whose file reaches the largest size its process may write (the host's EFBIG). The refusal is an I-O status in every organization and never the end of the run unit: a sequential
/// file's boundary violation is '34' (§2023:9.1.13.6 GR3), and a relative or indexed file's is '24' (§2023:9.1.13.5 GR4). The records whose WRITE was successful before it, the connector sharing
/// the file with all so that none waits in the input-output areas, are read back. The limit is the process's own (<c>ulimit -f</c>), which only a Unix host has.
/// </summary>
public sealed class LargestFileOfTheProcessTests
{
    /// <summary>The file description of one organization, its phrases in place of the marks.</summary>
    private const string Source = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. EFBIG.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN TO "f.dat" ORGANIZATION IS @ORGANIZATION@
                SHARING WITH ALL OTHER LOCK MODE IS AUTOMATIC FILE STATUS IS FS.
        DATA DIVISION.
        FILE SECTION.
        FD F.
        01 R.
           05 K PIC X(6).
           05 T PIC X(94).
        WORKING-STORAGE SECTION.
        01 FS PIC XX.
        01 S1 PIC XX VALUE "00".
        01 G PIC 9(6) VALUE 0.
        01 P PIC 9(6) VALUE 0.
        01 N PIC 9(6).
        PROCEDURE DIVISION.
        MAIN-P.
            OPEN OUTPUT F
            PERFORM UNTIL S1 NOT = "00" OR G > 5000
              ADD 1 TO G
              MOVE G TO K MOVE ALL "x" TO T
              WRITE R
              MOVE FS TO S1
            END-PERFORM
            DISPLAY "WRITE " S1
            CLOSE F
            OPEN INPUT F
            MOVE "00" TO S1
            PERFORM UNTIL S1 NOT = "00"
              READ F NEXT RECORD
              MOVE FS TO S1
              IF S1 = "00"
                COMPUTE N = P + 1
                IF K NOT = N OR T NOT = ALL "x" DISPLAY "WRONG " R END-IF
                ADD 1 TO P
              END-IF
            END-PERFORM
            CLOSE F
            IF P = G - 1 DISPLAY "READ BACK" ELSE DISPLAY "WRITTEN " G " READ " P END-IF
            STOP RUN.
        """;

    [FullMediumTheory]
    [InlineData("SEQUENTIAL", "34")]
    [InlineData("LINE SEQUENTIAL", "34")]
    [InlineData("RELATIVE", "24")]
    [InlineData("INDEXED RECORD KEY IS K", "24")]
    public void AWritePastTheLargestFileOfTheProcess_IsAnIOStatus_AndTheRecordsBeforeItStay(string organization, string status)
    {
        string dir = ScratchDirectory.Create("efbig");
        try
        {
            string dll = Path.Combine(dir, "prog.dll");
            string src = CompiledProgramCache.StageSource(Path.Combine(dir, "prog.cob"), Source.Replace("@ORGANIZATION@", organization, StringComparison.Ordinal));
            var result = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(2023), dll, SourceFormat: TestSourceFormat.Inline));
            Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));

            // The signal the host sends with the refusal is ignored, as a .NET process does itself; 200 blocks of 1024 bytes.
            var psi = new ProcessStartInfo("bash") { WorkingDirectory = dir };
            psi.ArgumentList.Add("-c");
            psi.ArgumentList.Add("trap '' XFSZ; ulimit -f 200; exec dotnet \"$0\"");
            psi.ArgumentList.Add(dll);
            psi.Environment["DOTNET_EnableWriteXorExecute"] = "0";   // the runtime's own double mapping is a file of more than the limit
            var run = ProcessObserver.ObserveOrThrow(psi, null, runDirectory: dir);
            Assert.True(run.ExitCode == 0, run.Stderr);
            Assert.Equal($"WRITE {status}\nREAD BACK", CutRunner.Normalize(run.Stdout));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
