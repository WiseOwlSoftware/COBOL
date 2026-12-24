// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// THE RECORDS THAT WAIT IN A SEQUENTIAL CONNECTOR'S INPUT-OUTPUT AREAS GO TO THE OPERATING ENVIRONMENT BEFORE THE RUN UNIT WAITS AND AT
/// EVERY END OF IT (docs/conformance/7/DOC-A.1-164.md): §2023:14.9.51.4 GR12 releases the record of a successful WRITE to the operating
/// environment, and §2023:14.6.11 GR2 closes the files at the end of the run unit, however another module or the operating environment
/// brought it about. Each case is a process: what it leaves in the file is read after it ended.
/// </summary>
public sealed class WaitingRecordsHostTests
{
    private const string Programs = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. WRW.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT W ASSIGN TO "WAIT.dat"
                ORGANIZATION IS SEQUENTIAL
                FILE STATUS IS ST.
        DATA DIVISION.
        FILE SECTION.
        FD W.
        01 W-REC PIC X(64).
        WORKING-STORAGE SECTION.
        01 ST PIC XX.
        01 ANSWER PIC X(10).
        LINKAGE SECTION.
        01 STEP PIC 9.
        PROCEDURE DIVISION USING STEP.
        P1.
            OPEN OUTPUT W
            MOVE ALL "R" TO W-REC
            PERFORM 3 TIMES
                WRITE W-REC
            END-PERFORM
            EVALUATE STEP
                WHEN 1 ACCEPT ANSWER
                WHEN 2 CALL "WRS"
                WHEN 3 STOP RUN
                WHEN 4 CONTINUE
            END-EVALUATE
            GOBACK.
        END PROGRAM WRW.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. WRS.
        PROCEDURE DIVISION.
        P1.
            STOP RUN.
        END PROGRAM WRS.
        """;

    private const string Host = """
        using System;
        using System.IO;
        using Cobol.WRPROGS;

        public static class WrHostProgram
        {
            private sealed class Operator : StringReader
            {
                public Operator() : base("GO") { }

                public override string ReadLine()
                {
                    Console.WriteLine("ACCEPT " + new FileInfo("WAIT.dat").Length);
                    return base.ReadLine();
                }
            }

            public static int Main()
            {
                string how = Environment.GetEnvironmentVariable("WR_STEP");
                long step = how[0] - '0';
                Console.SetIn(new Operator());
                WRW.Call(ref step);
                Console.WriteLine("RETURNED " + new FileInfo("WAIT.dat").Length);
                if (how == "4F") throw new InvalidOperationException("no one handles this");
                if (how == "4T")
                {
                    System.Diagnostics.Process.Start("kill", "-TERM " + Environment.ProcessId);
                    System.Threading.Thread.Sleep(System.Threading.Timeout.Infinite);
                }
                if (how == "4") Environment.Exit(0);
                return 0;
            }
        }
        """;

    /// <summary>An ACCEPT; STOP RUN in another module and in the writer's; the host program's exit, its unhandled exception, and on a host
    /// that has the signal a termination request.</summary>
    public static TheoryData<string, string?> Ends()
    {
        var ends = new TheoryData<string, string?>
        {
            { "1", "ACCEPT 192" }, { "2", null }, { "3", null }, { "4", "RETURNED 0" }, { "4F", "RETURNED 0" },
        };
        if (!OperatingSystem.IsWindows()) ends.Add("4T", "RETURNED 0");
        return ends;
    }

    [Theory]
    [MemberData(nameof(Ends))]
    public void TheRecordsThatWait_AreInTheFile(string step, string? said)
    {
        string dir = ScratchDirectory.Create("waiting-records");
        try
        {
            NonCobolElement.CompileCobol(dir, "WRPROGS", Programs, 2023);
            NonCobolElement.CompileCSharp(dir, "WRHOST", Host, "WRPROGS", "WRPROGS");
            var (_, stdout, _) = CutRunner.RunExit(Path.Combine(dir, "WRHOST.dll"), dir, env: new Dictionary<string, string?> { ["WR_STEP"] = step });
            if (said is not null) Assert.StartsWith(said, stdout);
            Assert.Equal(3 * 64, new FileInfo(Path.Combine(dir, "WAIT.dat")).Length);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
