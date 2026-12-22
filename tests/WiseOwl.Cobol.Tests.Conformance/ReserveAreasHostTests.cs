// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// THE RESERVE CLAUSE'S COUNT OF INPUT-OUTPUT AREAS, AS A HOST PROGRAM SEES IT. §2023:12.4.5.14.3 GR1 (§2014:12.4.4.13.2 GR1,
/// §2002:12.3.4.14.2 GR1): "If the RESERVE clause is specified, the number of input-output areas allocated is equal to the value of
/// integer-1. If the RESERVE clause is not specified, the number of input-output areas allocated is specified by the implementor."
/// <para>No COBOL program observes the count: a connector whose sharing mode admits another releases each record at its WRITE, and one
/// that admits none admits no COBOL reader either (docs/CONFORMANCE.md DOC-A.1-164). A host asks the operating environment
/// for the length of the file, which no sharing mode refuses. DOC-A.1-164 determines the rest: an area is 4,096 bytes, one is allocated
/// when the clause is omitted, and a sequential connector with <c>SHARING WITH NO OTHER</c> releases its records as its areas fill and
/// at CLOSE.</para>
/// <para>So with 64-byte records, 100 WRITEs (6,400 bytes) fill one area once (4,096) and two areas not at all (0); 200 WRITEs
/// (12,800 bytes) fill one area three times (12,288) and two areas, 8,192 bytes, once (8,192); CLOSE releases the rest (12,800).</para>
/// </summary>
public sealed class ReserveAreasHostTests
{
    private static string Program(string id, string reserve) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT W ASSIGN TO "{id}.dat"
                ORGANIZATION IS SEQUENTIAL
                {reserve}
                SHARING WITH NO OTHER
                FILE STATUS IS ST.
        DATA DIVISION.
        FILE SECTION.
        FD W.
        01 W-REC PIC X(64).
        WORKING-STORAGE SECTION.
        01 ST PIC XX.
        LINKAGE SECTION.
        01 STEP PIC 9.
        01 RST PIC XX.
        PROCEDURE DIVISION USING STEP RETURNING RST.
        P1.
            EVALUATE STEP
                WHEN 1 OPEN OUTPUT W
                WHEN 2
                    MOVE ALL "R" TO W-REC
                    PERFORM 100 TIMES
                        WRITE W-REC
                    END-PERFORM
                WHEN 3 CLOSE W
            END-EVALUATE
            MOVE ST TO RST
            GOBACK.
        END PROGRAM {id}.
        """;

    private const string Host = """
        using System;
        using System.IO;
        using Cobol.RSVPROGS;

        public static class RsvHostProgram
        {
            private delegate string Activation(ref long step);

            private static void Run(string id, Activation call)
            {
                string line = id;
                foreach (long wanted in new long[] { 1, 2, 2, 3 })
                {
                    long step = wanted;
                    string status = call(ref step);
                    line += $" {status}/{new FileInfo(id + ".dat").Length}";
                }
                Console.WriteLine(line);
            }

            public static int Main()
            {
                Run("RSVNONE", RSVNONE.Call);
                Run("RSVONE", RSVONE.Call);
                Run("RSVTWO", RSVTWO.Call);
                return 0;
            }
        }
        """;

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TheCountOfAreas_DecidesWhatAHostSeesInTheFileBeforeTheClose(int edition)
    {
        string dir = ScratchDirectory.Create("reserve-host");
        try
        {
            NonCobolElement.CompileCobol(dir, "RSVPROGS",
                Program("RSVNONE", "") + "\n" + Program("RSVONE", "RESERVE 1 AREA") + "\n" + Program("RSVTWO", "RESERVE 2 AREAS"), edition);
            NonCobolElement.CompileCSharp(dir, "RSVHOST", Host, "RSVPROGS", "RSVPROGS");
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "RSVHOST.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(
                "RSVNONE 00/0 00/4096 00/12288 00/12800\n" +
                "RSVONE 00/0 00/4096 00/12288 00/12800\n" +
                "RSVTWO 00/0 00/0 00/8192 00/12800", stdout);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
