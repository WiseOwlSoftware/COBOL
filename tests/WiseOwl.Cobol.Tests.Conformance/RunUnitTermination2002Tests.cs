// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// THE END OF A COBOL-2002 RUN UNIT, seen from outside it. §2002:14.8.38.3 GR1 performs §2002:14.5.10's operations at a STOP statement, and
/// §2002:14.5.11 performs those of them that are possible at an abnormal end, which the operating system shall indicate. Every effect comes after the
/// run unit's last statement, so a conformance-suite case (the standard output of one run unit) shows none of them; here a second run unit, or the
/// host process, looks at what the first one left.
/// </summary>
public sealed class RunUnitTermination2002Tests
{
    private const int Edition = 2002;

    // ── The implicit CLOSE (§2002:14.5.10 GR1) ───────────────────────────────────────────────────────────────────────

    /// <summary>A program that writes one record and ends its run unit by <paramref name="ending"/> with the file open.</summary>
    private static string Leaver(string id, string ending) => $"""
        >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN TO "{id}.dat" ORGANIZATION IS SEQUENTIAL
                SHARING WITH NO OTHER FILE STATUS IS ST.
        DATA DIVISION.
        FILE SECTION.
        FD F.
        01 REC PIC X(8).
        WORKING-STORAGE SECTION.
        01 ST PIC XX.
        01 N PIC 9 VALUE 4.
        01 T.
           05 E PIC X OCCURS 3 TIMES.
        PROCEDURE DIVISION.
        P1.
            OPEN OUTPUT F.
            MOVE "REC-ONE" TO REC.
            WRITE REC.
            DISPLAY "{id} LEAVES " ST.
            {ending}
            DISPLAY "UNREACHED".
        """;

    /// <summary>The next run unit: it opens each file for exclusive use and reads it to its end.</summary>
    private const string Finder = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. TMFIND.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN USING FNAME ORGANIZATION IS SEQUENTIAL
                SHARING WITH NO OTHER FILE STATUS IS ST.
        DATA DIVISION.
        FILE SECTION.
        FD F.
        01 REC PIC X(8).
        WORKING-STORAGE SECTION.
        01 ST PIC XX.
        01 FNAME PIC X(12).
        PROCEDURE DIVISION.
        P1.
            MOVE "TMSTOP.dat" TO FNAME.
            PERFORM LOOK.
            MOVE "TMFATAL.dat" TO FNAME.
            PERFORM LOOK.
            GOBACK.
        LOOK.
            MOVE SPACES TO REC.
            OPEN I-O F.
            DISPLAY FNAME " OPEN " ST.
            READ F AT END MOVE "EMPTY" TO REC END-READ.
            DISPLAY FNAME " READ " ST " " REC.
            READ F AT END MOVE "END" TO REC END-READ.
            DISPLAY FNAME " READ " ST " " REC.
            CLOSE F.
        """;

    /// <summary>One process that activates the three programs as three run units. The process outlives the first two, so
    /// nothing but their termination can close their files: no end of a process releases a handle here.</summary>
    private const string Host = """
        using System;
        using WiseOwl.Cobol.Runtime.Control;

        public static class TmHost
        {
            private static void Enter(Action call)
            {
                try { call(); Console.WriteLine("RETURNED"); }
                catch (RunUnitEndedException ended) { Console.WriteLine("ENDED ABNORMAL=" + ended.Abnormal); }
            }

            public static void Main()
            {
                Enter(Cobol.TMSTOP.TMSTOP.Call);
                Enter(Cobol.TMFATAL.TMFATAL.Call);
                Enter(Cobol.TMFIND.TMFIND.Call);
            }
        }
        """;

    /// <summary>§2002:14.8.38.3 GR1 (STOP RUN) and §2002:14.5.11 p1 (a fatal EC-BOUND-SUBSCRIPT, "The runtime system performs all operations that are
    /// possible"): both ends execute §2002:14.5.10 GR1's "implicit CLOSE statement without any phrases ... for each file that is in the open mode". Each program
    /// holds its file in the sharing with no other mode, so a file it left open would refuse the next run unit's OPEN with '61' (§2002:9.1.12.8 GR1a);
    /// that OPEN is '00' and the file holds the one record written. COBOL-2014 gives the abnormal end the same operations,
    /// §2014:14.6.11 p1: "The runtime system performs all operations that are possible."</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void AStopRunAndAnAbnormalEnd_BothCloseTheOpenFile_BeforeTheNextRunUnitOpensIt(int edition)
    {
        string dir = ScratchDirectory.Create("term2002");
        try
        {
            NonCobolElement.CompileCobol(dir, "TMSTOP", Leaver("TMSTOP", "STOP RUN."), edition);
            NonCobolElement.CompileCobol(dir, "TMFATAL", Leaver("TMFATAL", "MOVE \"X\" TO E (N)."), edition);
            NonCobolElement.CompileCobol(dir, "TMFIND", Finder, edition);
            NonCobolElement.CompileCSharp(dir, "TMHOST", Host, "TMSTOP", "TMSTOP", "TMFATAL", "TMFIND");
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "TMHOST.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(
                "TMSTOP LEAVES 00\nENDED ABNORMAL=False\n" +
                "TMFATAL LEAVES 00\nENDED ABNORMAL=True\n" +
                "TMSTOP.dat   OPEN 00\nTMSTOP.dat   READ 00 REC-ONE\nTMSTOP.dat   READ 10 END\n" +
                "TMFATAL.dat  OPEN 00\nTMFATAL.dat  READ 00 REC-ONE\nTMFATAL.dat  READ 10 END\n" +
                "RETURNED", stdout);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>§2002:14.5.11 p2: "The operating system shall indicate an abnormal termination of the run unit if such a capability exists
    /// within the operating system." The capability is the process exit code: 1 for the abnormal end, with the condition named on
    /// stderr, where the same program ended by STOP RUN exits 0 with nothing there.</summary>
    [Theory]
    [InlineData("MOVE \"X\" TO E (N).", 1)]
    [InlineData("STOP RUN.", 0)]
    public void AnAbnormalEnd_IsIndicatedToTheOperatingSystem(string ending, int expectedExit)
    {
        var (exit, stdout, stderr) = new WiseOwlCobolCompiler(Edition).CompileAndRunExit(Leaver("TMEXIT", ending));
        Assert.Equal("TMEXIT LEAVES 00", stdout);
        Assert.Equal(expectedExit, exit);
        if (expectedExit == 0) Assert.Equal("", stderr);
        else Assert.Contains("EC-BOUND-SUBSCRIPT", stderr, StringComparison.Ordinal);
    }

    // ── A declarative whose activated element ends the run unit (§2002:14.5.12.1.1 GR2) ──────────────────────────────

    /// <summary>§2002:14.5.12.1.1: a declarative procedure completes normally if none of its two events occurs, the second being "Any directly or
    /// indirectly activated runtime element terminates the run unit". The fatal EC-SIZE-ZERO-DIVIDE's declarative CALLs a program. When that program, or one it
    /// CALLs, executes STOP RUN, the declarative has not completed normally, so the fatal condition's abnormal termination (§2002:14.5.12.1.2)
    /// does not follow: the run unit ended normally, exit 0 and nothing on stderr. When it returns, the declarative completes
    /// normally and the run unit ends abnormally, exit 1.</summary>
    [Theory]
    [InlineData("STOP RUN", "EXIT PROGRAM", "DECL|SUB1", 0)]                          // directly activated
    [InlineData("CALL \"TMSUB2\"", "STOP RUN", "DECL|SUB1|SUB2", 0)]                  // indirectly activated
    [InlineData("CALL \"TMSUB2\"", "EXIT PROGRAM", "DECL|SUB1|SUB2|DECL ENDS", 1)]    // the control: neither terminates the run unit
    public void ADeclarativesActivatedElementThatEndsTheRunUnit_IsNoNormalCompletion(string sub1, string sub2, string lines, int expectedExit)
    {
        var (exit, stdout, stderr) = new WiseOwlCobolCompiler(Edition).CompileAndRunExit($"""
            >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TMDECL.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 Z PIC 9 VALUE 0.
            01 R PIC 9.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D SECTION.
                USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
            D1.
                DISPLAY "DECL".
                CALL "TMSUB1".
                DISPLAY "DECL ENDS".
            END DECLARATIVES.
            MAIN SECTION.
            M1.
                DIVIDE 5 BY Z GIVING R.
                DISPLAY "AFTER".
                STOP RUN.
            END PROGRAM TMDECL.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TMSUB1.
            PROCEDURE DIVISION.
            S1.
                DISPLAY "SUB1".
                {sub1}.
            S2.
                EXIT PROGRAM.
            END PROGRAM TMSUB1.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TMSUB2.
            PROCEDURE DIVISION.
            S1.
                DISPLAY "SUB2".
                {sub2}.
            END PROGRAM TMSUB2.
            """);
        Assert.Equal(lines.Replace('|', '\n'), stdout);
        Assert.Equal(expectedExit, exit);
        if (expectedExit == 0) Assert.Equal("", stderr);
        else Assert.Contains("EC-SIZE-ZERO-DIVIDE", stderr, StringComparison.Ordinal);
    }

    // ── The message control system (§2002:14.5.10 GR2) ───────────────────────────────────────────────────────────────

    private const string DataDivision = """
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  BUF PIC X(4).
               01  Z PIC 9 VALUE 0.
               01  R PIC 9.
               COMMUNICATION SECTION.
               CD  CIN FOR INPUT
                   SYMBOLIC QUEUE IS IN-Q
                   END KEY IS IN-END
                   STATUS KEY IS IN-STAT
                   MESSAGE COUNT IS IN-CNT.
               CD  COUT FOR OUTPUT
                   DESTINATION COUNT IS OUT-N
                   TEXT LENGTH IS OUT-LEN
                   STATUS KEY IS OUT-STAT
                   SYMBOLIC DESTINATION IS OUT-D.
        """;

    private const string LeavesPortions = $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. TMMCSA.
        {DataDivision}
               PROCEDURE DIVISION.
               P1.
                   MOVE "Q1" TO IN-Q.
                   RECEIVE CIN MESSAGE INTO BUF.
                   DISPLAY "A RECEIVED " IN-STAT " " IN-END " " BUF.
                   ACCEPT CIN MESSAGE COUNT.
                   DISPLAY "A Q1 COUNT " IN-CNT.
                   MOVE 1 TO OUT-N.
                   MOVE 4 TO OUT-LEN.
                   MOVE "D2" TO OUT-D.
                   MOVE "PART" TO BUF.
                   SEND COUT FROM BUF WITH ESI.
                   SEND COUT FROM BUF.
                   DISPLAY "A SENT " OUT-STAT.
                   STOP RUN.
        """;

    private const string FindsNone = $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. TMMCSB.
        {DataDivision}
               PROCEDURE DIVISION.
               P1.
                   MOVE "Q1" TO IN-Q.
                   ACCEPT CIN MESSAGE COUNT.
                   DISPLAY "B Q1 COUNT " IN-CNT.
                   MOVE SPACES TO BUF.
                   RECEIVE CIN MESSAGE INTO BUF NO DATA DISPLAY "NO DATA".
                   DISPLAY "B RECEIVED " BUF.
                   MOVE "Q2" TO IN-Q.
                   ACCEPT CIN MESSAGE COUNT.
                   DISPLAY "B Q2 COUNT " IN-CNT.
                   MOVE 1 TO OUT-N.
                   MOVE 2 TO OUT-LEN.
                   MOVE "D2" TO OUT-D.
                   MOVE "OK" TO BUF.
                   SEND COUT FROM BUF WITH EMI.
                   MOVE SPACES TO BUF.
                   RECEIVE CIN MESSAGE INTO BUF NO DATA DISPLAY "NO DATA".
                   DISPLAY "B RECEIVED " BUF.
                   STOP RUN.
        """;

    /// <summary>§2002:14.5.10 GR2, both halves, over a STOP RUN of a compiled program. Run unit A receives four of the first message's ten characters
    /// (end key 0: the message is still in the queue, count 2) and sends one portion with an ESI and one with no indicator, neither ended by an EMI or EGI.
    /// It ends by STOP RUN or, §2002:14.5.11 ("The runtime system performs all operations that are possible"), by a fatal exception. After it ends, "remaining portions of any
    /// partially-received messages are eliminated from the queue": run unit B, another process, counts one message in Q1 and receives the
    /// second message, never the rest of the first. "Any portions of messages transferred from the run unit by a SEND statement, and not terminated by an EMI
    /// or EGI, are purged": B counts none in Q2, and the message it then sends arrives there without A's portion before it.</summary>
    [Theory]
    [InlineData("", 0)]
    [InlineData("""
               >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
                   DIVIDE 5 BY Z GIVING R.

        """, 1)]
    public void ThePortionsOfMessagesARunUnitLeaves_AreGoneForTheNextRunUnit(string fatalEnding, int expectedExit)
    {
        string dir = ScratchDirectory.Create("mcs2002");
        try
        {
            File.WriteAllText(Path.Combine(dir, "mcs.json"), """
                {
                  "queues": [ { "name": "Q1", "messages": [ { "segments": [ "HELLOWORLD" ] }, { "segments": [ "NEXT" ] } ] }, { "name": "Q2" } ],
                  "destinations": [ { "name": "D2", "deliverTo": "Q2" } ]
                }
                """);
            Assert.Equal("A RECEIVED 00 0 HELL\nA Q1 COUNT 000002\nA SENT 00", RunUnit(dir, "TMMCSA",
                LeavesPortions.Replace("           STOP RUN.", fatalEnding + "           STOP RUN.", StringComparison.Ordinal), expectedExit));
            Assert.Equal("B Q1 COUNT 000001\nB RECEIVED NEXT\nB Q2 COUNT 000000\nB RECEIVED OK", RunUnit(dir, "TMMCSB", FindsNone));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Compile <paramref name="source"/> and run it as a process of its own over the MCS directory <paramref name="dir"/>.</summary>
    private static string RunUnit(string dir, string name, string source, int expectedExit = 0)
    {
        NonCobolElement.CompileCobol(dir, name, source, Edition, InitialReferenceFormat.Fixed);
        var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, name + ".dll"), dir);
        Assert.True(exit == expectedExit, $"exit {exit}: {stderr}");
        return stdout;
    }
}
