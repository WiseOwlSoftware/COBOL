// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// One sequential file written by programs that are compiled alone, and the end of the run unit in another module than the one that opened the file. An external file
/// connector is one for the run unit (§2023:13.18.22.4 GR4), so the records stand in the order of the WRITE statements, whichever module executed them. An abnormal end
/// performs the operations of normal termination that are possible (§2023:14.6.12), and those close every open file (§2023:14.6.11 GR2): the records of every successful
/// WRITE statement are in the file (docs/conformance/7/DOC-A.1-164.md), whatever module or load context the failure is in.
/// </summary>
public sealed class SeparatelyCompiledFileTests
{
    private const int RecordLength = 64;

    private static string FileOf(string clause) => $"""
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT XF ASSIGN TO "XF.dat" ORGANIZATION IS SEQUENTIAL.
        DATA DIVISION.
        FILE SECTION.
        FD XF {clause}.
        01 XF-REC PIC X({RecordLength}).
        """;

    /// <summary>1 writes an "S" record; 2 reads the next record and displays it; 3 writes an "S" record and ends the run unit abnormally; 4 only ends it.</summary>
    private static string Sub => $"""
        >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. XFSUB.
        {FileOf("IS EXTERNAL")}
        WORKING-STORAGE SECTION.
        01 TB.
           05 T PIC 9 OCCURS 3 VALUE 1.
        01 I PIC 9 VALUE 4.
        LINKAGE SECTION.
        01 HOW PIC 9.
        PROCEDURE DIVISION USING HOW.
        P1.
            IF HOW = 1 OR HOW = 3
                MOVE ALL "S" TO XF-REC
                WRITE XF-REC
            END-IF
            IF HOW = 2
                READ XF AT END DISPLAY "END" NOT AT END DISPLAY XF-REC(1:1) END-READ
            END-IF
            IF HOW > 2 DISPLAY T(I) END-IF
            GOBACK.
        END PROGRAM XFSUB.
        """;

    private const string Class = """
        >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
        IDENTIFICATION DIVISION.
        CLASS-ID. XFC.
        IDENTIFICATION DIVISION.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. FAIL.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 TB.
           05 T PIC 9 OCCURS 3 VALUE 1.
        01 I PIC 9 VALUE 4.
        PROCEDURE DIVISION.
        P1.
            DISPLAY T(I)
            GOBACK.
        END METHOD FAIL.
        END FACTORY.
        END CLASS XFC.
        """;

    private static string MainProgram(string fileClause, string statements, string repository = "") => $"""
        >>TURN EC-OO-METHOD CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. XFMAIN.
        {(repository.Length == 0 ? FileOf(fileClause) : FileOf(fileClause).Replace("INPUT-OUTPUT SECTION.",
            "CONFIGURATION SECTION.\nREPOSITORY. " + repository + ".\nINPUT-OUTPUT SECTION.", StringComparison.Ordinal))}
        WORKING-STORAGE SECTION.
        01 HOW PIC 9.
        PROCEDURE DIVISION.
        P1.
            OPEN OUTPUT XF
        {statements}
            CLOSE XF
            DISPLAY "CLOSED"
            GOBACK.
        END PROGRAM XFMAIN.
        """;

    private const string ThreeRecords = """
            MOVE ALL "M" TO XF-REC
            PERFORM 3 TIMES WRITE XF-REC END-PERFORM
        """;

    public static TheoryData<int, BackendId> Compilations()
    {
        var all = new TheoryData<int, BackendId>();
        foreach (int edition in (int[])[2002, 2014, 2023])
            foreach (var backend in (BackendId[])[BackendId.CSharp, BackendId.CilSrm, BackendId.CilCecil])
                all.Add(edition, backend);
        return all;
    }

    /// <summary>Two modules write and read through the one connector, and its record is one record.</summary>
    [Theory]
    [MemberData(nameof(Compilations))]
    public void AnExternalFile_IsOneConnector_OfEveryModule(int edition, BackendId backend)
    {
        string dir = ScratchDirectory.Create("separate-file");
        try
        {
            var (exit, stdout, stderr) = SeparateModules.RunIn(dir, edition, backend, null, ("XFSUB", Sub), ("XFMAIN", MainProgram("IS EXTERNAL", """
                    MOVE 1 TO HOW
                    MOVE ALL "M" TO XF-REC
                    WRITE XF-REC
                    CALL "XFSUB" USING HOW
                    MOVE ALL "N" TO XF-REC
                    WRITE XF-REC
                    CALL "XFSUB" USING HOW
                    CLOSE XF
                    OPEN INPUT XF
                    READ XF
                    DISPLAY XF-REC(1:1)
                    MOVE 2 TO HOW
                    CALL "XFSUB" USING HOW
                    DISPLAY XF-REC(1:1)
                    READ XF
                    DISPLAY XF-REC(1:1)
                    CALL "XFSUB" USING HOW
                    CALL "XFSUB" USING HOW
                """)));
            Assert.True(exit == 0, stderr);
            Assert.Equal("M\nS\nS\nN\nS\nEND\nCLOSED", CutRunner.Normalize(stdout).TrimEnd('\n'));
            Assert.Equal("MSNS", Records(dir));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The run unit ends abnormally in a called program of another module: while the external file both write is open, and while a file of the caller alone is.</summary>
    [Theory]
    [MemberData(nameof(Compilations))]
    public void AnAbnormalEndInACalledModule_LeavesEveryRecordInTheFile(int edition, BackendId backend)
    {
        Assert.Equal("MMMS", RecordsAfterAnAbnormalEnd(edition, backend, "EC-BOUND-SUBSCRIPT", null, ("XFSUB", Sub),
            ("XFMAIN", MainProgram("IS EXTERNAL", ThreeRecords + "\n    MOVE 3 TO HOW CALL \"XFSUB\" USING HOW"))));
        Assert.Equal("MMM", RecordsAfterAnAbnormalEnd(edition, backend, "EC-BOUND-SUBSCRIPT", null, ("XFSUB", Sub),
            ("XFMAIN", MainProgram("", ThreeRecords + "\n    MOVE 4 TO HOW CALL \"XFSUB\" USING HOW"))));
    }

    /// <summary>The run unit ends abnormally at an INVOKE of a class of another module, which fails in its method, is not deployed, or has a damaged file. In the last case the
    /// program runs in a load context of its own (kb/Work PB8495) and the called program does not, and the external file is still one.</summary>
    [Theory]
    [MemberData(nameof(Compilations))]
    public void AnAbnormalEndAtAnInvokeOfAnotherModule_LeavesEveryRecordInTheFile(int edition, BackendId backend)
    {
        string main = MainProgram("IS EXTERNAL", ThreeRecords + "\n    MOVE 1 TO HOW CALL \"XFSUB\" USING HOW\n    INVOKE XFC \"FAIL\"", "CLASS XFC");
        foreach (var (condition, state) in ((string, Action<string>?)[])[("EC-BOUND-SUBSCRIPT", null), ("EC-OO-METHOD", File.Delete), ("EC-OO-METHOD", Damage)])
            Assert.Equal("MMMS", RecordsAfterAnAbnormalEnd(edition, backend, condition, state is null ? null : dir => state(Path.Combine(dir, "XFC.dll")),
                ("XFSUB", Sub), ("XFC", Class), ("XFMAIN", main)));
    }

    private static void Damage(string file)
    {
        byte[] image = File.ReadAllBytes(file);
        File.WriteAllBytes(file, image[..(image.Length / 2)]);
    }

    private static string RecordsAfterAnAbnormalEnd(int edition, BackendId backend, string condition, Action<string>? beforeRun, params (string Name, string Source)[] modules)
    {
        string dir = ScratchDirectory.Create("separate-file");
        try
        {
            var (exit, stdout, stderr) = SeparateModules.RunIn(dir, edition, backend, beforeRun, modules);
            Assert.Contains(condition, stderr, StringComparison.Ordinal);
            Assert.True(exit != 0 && !stdout.Contains("CLOSED", StringComparison.Ordinal), $"the run unit was to end abnormally: {exit}\n{stdout}\n{stderr}");
            return Records(dir);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The first character of each record of the file, whose records are whole and hold one character throughout.</summary>
    private static string Records(string dir)
    {
        string content = File.ReadAllText(Path.Combine(dir, "XF.dat"));
        Assert.Equal(0, content.Length % RecordLength);
        var records = content.Chunk(RecordLength).ToList();
        Assert.All(records, r => Assert.Single(r.Distinct()));
        return string.Concat(records.Select(r => r[0]));
    }
}
