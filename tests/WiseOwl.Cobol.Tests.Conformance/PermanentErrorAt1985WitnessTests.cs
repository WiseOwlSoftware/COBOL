// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The permanent error of COBOL-85 through a compiled program, for each file organization: §1985:VII.1.3.5 (sequential),
/// §1985:VIII.1.3.4 (relative) and §1985:IX.1.3.4 (indexed) state one rule in the same words. <i>"The input-output
/// statement was unsuccessfully executed as the result of an error that precluded further processing of the file. Any
/// specified exception procedures are executed. The permanent error condition remains in effect for all subsequent
/// input-output operations on the file unless an implementor-defined technique is invoked to correct the permanent error
/// condition"</i>. The technique is CLOSE (docs/CONFORMANCE.md DOC-A.1-105).
///
/// <para>The suite's own programs cannot make a device fail, so these tests do: a torn record of the keyed store, and a host
/// that refuses the read of a sequential file. Every expected value is derived from the rule: '30' at the failing statement
/// and at each later one, the USE procedure run each time, '00' from the CLOSE and from the next OPEN.</para>
/// </summary>
public sealed class PermanentErrorAt1985WitnessTests
{
    /// <summary>Only record 4 is torn, in the page or the slot a READ takes it from. Record 3000 is read before the error and again after the
    /// CLOSE and a new OPEN ('00'), so its '30' in between is the condition in effect and no fault of its own page. The OPEN
    /// of the open file answers '30' and not '41' for the same reason.</summary>
    [Theory]
    [InlineData(85, FileOrg.Relative, "RELATIVE", "RELATIVE KEY RK", "RK")]
    [InlineData(85, FileOrg.Indexed, "INDEXED", "RECORD KEY RVK", "RVK")]
    public void APermanentErrorOfAKeyedFile_StaysInEffect_AndRunsTheUseProcedure_UntilTheClose(
        int edition, FileOrg organization, string organizationName, string keyClause, string key)
    {
        string host = FileHarness.Tmp($"permanent-error-85-{organizationName}");
        FileHarness.SeedRecords(host, organization, 3000);
        FileHarness.TearRecord(host, organization, "0004AAAA"u8);
        try
        {
            var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRun($"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PERM85{organizationName[..3]}.
                ENVIRONMENT DIVISION.
                INPUT-OUTPUT SECTION.
                FILE-CONTROL.
                    SELECT RV ASSIGN TO "{host}"
                        ORGANIZATION {organizationName} ACCESS DYNAMIC
                        {keyClause} FILE STATUS FS.
                DATA DIVISION.
                FILE SECTION.
                FD RV.
                01 RVR.
                    02 RVK PIC X(4).
                    02 RVD PIC X(4).
                WORKING-STORAGE SECTION.
                01 FS PIC XX VALUE "--".
                01 RK PIC 9(4).
                PROCEDURE DIVISION.
                DECLARATIVES.
                ERR-S SECTION.
                    USE AFTER STANDARD ERROR PROCEDURE ON RV.
                ERR-P.
                    DISPLAY "USE " FS.
                END DECLARATIVES.
                MAIN-S SECTION.
                MAIN-P.
                    OPEN I-O RV.
                    PERFORM READ-3000.
                    MOVE "0004" TO {key}.
                    READ RV.
                    DISPLAY "READ4 " FS.
                    PERFORM READ-3000.
                    START RV KEY IS EQUAL TO {key}.
                    DISPLAY "START " FS.
                    READ RV NEXT.
                    DISPLAY "NEXT " FS.
                    MOVE "3000" TO {key}.
                    REWRITE RVR.
                    DISPLAY "REWRITE " FS.
                    DELETE RV.
                    DISPLAY "DELETE " FS.
                    MOVE "3005" TO {key}.
                    WRITE RVR.
                    DISPLAY "WRITE " FS.
                    OPEN I-O RV.
                    DISPLAY "OPEN " FS.
                    CLOSE RV.
                    DISPLAY "CLOSE " FS.
                    OPEN I-O RV.
                    DISPLAY "OPEN " FS.
                    PERFORM READ-3000.
                    DISPLAY RVR.
                    MOVE "3005" TO {key}.
                    READ RV INVALID KEY DISPLAY "NO RECORD 3005".
                    CLOSE RV.
                    STOP RUN.
                READ-3000.
                    MOVE "3000" TO {key}.
                    READ RV.
                    DISPLAY "READ3000 " FS.
                """);
            Assert.True(ok, detail);
            Assert.Equal("READ3000 00\nUSE 30\nREAD4 30\nUSE 30\nREAD3000 30\nUSE 30\nSTART 30\nUSE 30\nNEXT 30\nUSE 30\nREWRITE 30\n"
                + "USE 30\nDELETE 30\nUSE 30\nWRITE 30\nUSE 30\nOPEN 30\nCLOSE 00\nOPEN 00\nREAD3000 00\n3000AAAA\nNO RECORD 3005", stdout);
        }
        finally { File.Delete(host); }
    }

    /// <summary>The host refuses the read of a sequential file: Linux fails a read of <c>/proc/self/mem</c> at address 0 with
    /// EIO, and Windows a read of a byte range another handle has locked. The later READ is '30' and not the '46' of a READ
    /// after an unsuccessful READ, the OPEN of the open file '30' and not '41', the CLOSE '00', and the next OPEN '00'. A host
    /// offering neither failure is neither of them, so the test cannot pass on a CI host by not running.</summary>
    [Theory]
    [InlineData(85)]
    public void APermanentErrorOfASequentialFile_StaysInEffect_AndRunsTheUseProcedure_UntilTheClose(int edition)
    {
        string path;
        FileStream? locker = null;
        if (OperatingSystem.IsLinux() && File.Exists("/proc/self/mem")) path = "/proc/self/mem";
        else if (OperatingSystem.IsWindows())
        {
            path = FileHarness.Tmp("permanent-error-85-sequential");
            File.WriteAllText(path, new string('A', 64));
            locker = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
            locker.Lock(0, 64);
        }
        else
        {
            Assert.False(OperatingSystem.IsLinux() || OperatingSystem.IsWindows(), "the host failure was not exercised");
            return;
        }
        try
        {
            var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRun($"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PERM85SEQ.
                ENVIRONMENT DIVISION.
                INPUT-OUTPUT SECTION.
                FILE-CONTROL.
                    SELECT SF ASSIGN TO "{path}" FILE STATUS FS.
                DATA DIVISION.
                FILE SECTION.
                FD SF.
                01 SFR PIC X(16).
                WORKING-STORAGE SECTION.
                01 FS PIC XX VALUE "--".
                PROCEDURE DIVISION.
                DECLARATIVES.
                ERR-S SECTION.
                    USE AFTER STANDARD ERROR PROCEDURE ON SF.
                ERR-P.
                    DISPLAY "USE " FS.
                END DECLARATIVES.
                MAIN-S SECTION.
                MAIN-P.
                    OPEN INPUT SF.
                    DISPLAY "OPEN " FS.
                    READ SF AT END DISPLAY "AT END".
                    DISPLAY "READ " FS.
                    READ SF AT END DISPLAY "AT END".
                    DISPLAY "READ " FS.
                    OPEN INPUT SF.
                    DISPLAY "OPEN " FS.
                    CLOSE SF.
                    DISPLAY "CLOSE " FS.
                    OPEN INPUT SF.
                    DISPLAY "OPEN " FS.
                    CLOSE SF.
                    STOP RUN.
                """);
            Assert.True(ok, detail);
            Assert.Equal("OPEN 00\nUSE 30\nREAD 30\nUSE 30\nREAD 30\nUSE 30\nOPEN 30\nCLOSE 00\nOPEN 00", stdout);
        }
        finally
        {
            if (locker is not null)
            {
                locker.Dispose();
                File.Delete(path);
            }
        }
    }
}
