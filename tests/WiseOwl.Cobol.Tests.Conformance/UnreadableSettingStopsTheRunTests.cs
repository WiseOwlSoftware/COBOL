// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ AN UNREADABLE IMPLEMENTOR SETTING ENDS THE RUN THROUGH THE ABNORMAL-TERMINATION SURFACE, END TO END (docs/conformance/3/D-SWK.md (a),
/// docs/conformance/7/DOC-A.1-129.md). The runtime's settings readers sit inside the run-unit activation boundary (<c>SortFileTable.Memory</c> at the first SORT or MERGE,
/// <c>FileRegistration.KeyCheck</c> at the first keyed file's registration, <c>CollationRuntime.Initialize</c> at the boundary's
/// entry) each stop the run with <c>EnvironmentSetting.Unreadable</c>'s message, a <c>CobolImplementorFatalException</c>
/// that raises no exception condition (an implementor-defined stop). Each case runs a compiled program as its own process with
/// one setting outside its vocabulary and asserts what the boundary owes it: the termination status of an abnormal
/// run-unit termination (1, §2023:14.6.12; <c>RunUnit.ErrorTerminationStatus</c>), the one report
/// <c>abnormal run-unit termination: </c> naming the variable, its value and what it accepts, and no raw .NET exception.
/// A read outside the boundary (an eager read in the <c>RunUnit</c>, <c>SortFileTable</c> or
/// <c>FileRegistry</c> constructor) escapes as an unhandled CLR exception and fails each case; a read earlier than
/// its statement fails the SORT case, whose DISPLAY before the SORT must have run.
/// <para>The unit tests of each vocabulary (<c>FixedFileAttributeFormatTests.TheKeyCheckVariablesVocabulary</c>,
/// <c>SortMemory.From</c>'s and <c>CacheConfig.Parse</c>'s) prove the parse; these prove the stop reaches the user.</para>
/// </summary>
public sealed class UnreadableSettingStopsTheRunTests
{
    private const string SortMemoryVariable = "WISEOWL_COBOL_SORT_MEMORY";
    private const string KeyCheckVariable = "WISEOWL_COBOL_KEYCHECK";
    private const string CollationCacheVariable = "WISEOWL_COBOL_COLLATION_CACHE";
    private const string CollationEvictionVariable = "WISEOWL_COBOL_COLLATION_CACHE_EVICTION";
    private const string CollationWarmupVariable = "WISEOWL_COBOL_COLLATION_WARMUP";

    /// <summary>The report's prefix (<c>ProgramTable.AbnormalTerminationReport</c>).</summary>
    private const string Report = "abnormal run-unit termination: ";

    /// <summary>The on/off vocabulary <c>EnvironmentSetting.Switch</c> names in its stop.</summary>
    private const string SwitchVocabulary = "ON, 1, TRUE or YES (on) or OFF, 0, FALSE or NO (off)";

    private const string SortProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB5918SM.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT SW ASSIGN TO "SW".
        DATA DIVISION.
        FILE SECTION.
        SD SW.
        01 SR PIC X(8).
        PROCEDURE DIVISION.
        MAIN-LINE.
            DISPLAY "BEFORE SORT"
            SORT SW ON ASCENDING KEY SR
                INPUT PROCEDURE RELEASE-ONE
                OUTPUT PROCEDURE RETURN-ALL
            DISPLAY "AFTER SORT"
            STOP RUN.
        RELEASE-ONE.
            MOVE "RECORD01" TO SR
            RELEASE SR.
        RETURN-ALL.
            PERFORM UNTIL 1 = 0
                RETURN SW AT END EXIT PERFORM END-RETURN
                DISPLAY SR
            END-PERFORM.
        END PROGRAM PB5918SM.
        """;

    private const string KeyedProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB5918KC.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT IX ASSIGN TO "PB5918KC.DAT"
                ORGANIZATION IS INDEXED
                ACCESS MODE IS DYNAMIC
                RECORD KEY IS IX-KEY.
        DATA DIVISION.
        FILE SECTION.
        FD IX.
        01 IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(4).
        PROCEDURE DIVISION.
        MAIN-LINE.
            OPEN OUTPUT IX
            MOVE "K001DATA" TO IX-REC
            WRITE IX-REC
            CLOSE IX
            DISPLAY "AFTER OPEN"
            STOP RUN.
        END PROGRAM PB5918KC.
        """;

    private const string PlainProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB5918CO.
        PROCEDURE DIVISION.
        MAIN-LINE.
            DISPLAY "RAN"
            STOP RUN.
        END PROGRAM PB5918CO.
        """;

    /// <summary>Compile <paramref name="program"/> (PROGRAM-ID <paramref name="programId"/>) at --std 2023 in a scratch
    /// directory and run it once with <paramref name="variable"/> set to <paramref name="value"/>.</summary>
    private static (int Exit, string Stdout, string Detail) Run(string programId, string program, string variable, string value)
    {
        string dir = ScratchDirectory.Create("pb5918");
        try
        {
            string src = CompiledProgramCache.StageSource(Path.Combine(dir, programId + ".cob"), program);
            string dll = Path.Combine(dir, programId + ".dll");
            var compiled = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(2023), dll,
                SourceFormat: TestSourceFormat.Inline));
            Assert.True(compiled.Success, string.Join("\n", compiled.Diagnostics.Errors()));
            return CutRunner.RunExit(dll, dir, null, new Dictionary<string, string?> { [variable] = value });
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The abnormal termination every case owes: status 1, the one report carrying <paramref name="message"/>,
    /// and no CLR exception text (an unhandled exception would also exit non-zero and print the message).</summary>
    private static void AssertStopped(int exit, string detail, string message)
    {
        Assert.Equal(1, exit);
        Assert.Contains(Report + message, detail, StringComparison.Ordinal);
        Assert.DoesNotContain("Unhandled exception", detail, StringComparison.Ordinal);
    }

    /// <summary>D-SWK (a): a sort memory limit that is not a size stops the run at the run unit's FIRST SORT, so the
    /// statements before it have run and none after it does.</summary>
    [Fact]
    public void ASortMemoryThatIsNotASize_StopsTheRunAtItsFirstSort()
    {
        var (exit, stdout, detail) = Run("PB5918SM", SortProgram, SortMemoryVariable, "lots");
        AssertStopped(exit, detail, $"{SortMemoryVariable}='lots' is not a byte count with an optional K, M or G suffix "
            + "(powers of 1024); unset it to keep the default (128M)");
        Assert.Equal("BEFORE SORT", stdout);
    }

    /// <summary>DOC-A.1-129: a key check switch outside the on/off vocabulary stops the run before the keyed file is
    /// used, so no statement after its OPEN runs.</summary>
    [Fact]
    public void AKeyCheckSwitchOutsideItsVocabulary_StopsTheRun()
    {
        var (exit, stdout, detail) = Run("PB5918KC", KeyedProgram, KeyCheckVariable, "maybe");
        AssertStopped(exit, detail, $"{KeyCheckVariable}='maybe' is not {SwitchVocabulary}; unset it to leave it on");
        Assert.DoesNotContain("AFTER OPEN", stdout, StringComparison.Ordinal);
    }

    /// <summary>The collation key cache's three settings are read at the boundary's entry
    /// (<c>CollationRuntime.Initialize</c>), before the program's first statement.</summary>
    [Theory]
    [InlineData(CollationCacheVariable, "many", "is not off, false, 0 or a positive number of keys; unset it to keep the default (")]
    [InlineData(CollationEvictionVariable, "random", "is not lru or fifo; unset it to keep the default (lru)")]
    [InlineData(CollationWarmupVariable, "soon", "is not " + SwitchVocabulary + "; unset it to leave it off")]
    public void ACollationSettingOutsideItsVocabulary_StopsTheRunBeforeItsFirstStatement(string variable, string value, string rest)
    {
        var (exit, stdout, detail) = Run("PB5918CO", PlainProgram, variable, value);
        AssertStopped(exit, detail, $"{variable}='{value}' {rest}");
        Assert.Equal("", stdout);
    }

    /// <summary>A default locale the environment names and the runtime does not have is not taken for the root's order (DOC-A.1-118): the run stops before its first statement.</summary>
    [Theory]
    [InlineData("WISEOWL_COBOL_USER_LOCALE", "the culture of the process")]
    [InlineData("WISEOWL_COBOL_SYSTEM_LOCALE", "the installed culture of the host")]
    public void ADefaultLocaleThatIsNotAvailable_StopsTheRunBeforeItsFirstStatement(string variable, string unset)
    {
        var (exit, stdout, detail) = Run("PB5918CO", PlainProgram, variable, "xx-NOWHERE@none");
        AssertStopped(exit, detail, $"{variable}='xx-NOWHERE@none' is not the name of a locale that is available here (such as es-ES, or C for the root); unset it to use {unset}");
        Assert.Equal("", stdout);
    }

    /// <summary>The controls: the spellings of a locale that is there, and of the root.</summary>
    [Theory]
    [InlineData("es-ES")]
    [InlineData(" de_AT.UTF-8 ")]
    [InlineData("C")]
    [InlineData("")]
    public void ADefaultLocaleThatIsAvailable_Runs(string value)
    {
        var (exit, stdout, detail) = Run("PB5918CO", PlainProgram, "WISEOWL_COBOL_USER_LOCALE", value);
        Assert.True(exit == 0, detail);
        Assert.Equal("RAN", stdout);
    }

    /// <summary>A program whose only event of the I-O status trace is the end of its run unit.</summary>
    private const string SilentProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB5918SI.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9.
        PROCEDURE DIVISION.
        MAIN-LINE.
            MOVE 1 TO A.
        END PROGRAM PB5918SI.
        """;

    /// <summary>A trace whose only event is the end of the run unit: the program has ended, so the failure is no termination of it. It is reported once, and the status is
    /// that of a run unit that ends in error, or the one its STOP RUN gave.</summary>
    [Theory]
    [InlineData("MOVE 1 TO A.", 1)]
    [InlineData("STOP RUN.", 1)]
    [InlineData("STOP RUN WITH ERROR STATUS 7.", 7)]
    [InlineData("STOP RUN WITH NORMAL STATUS 0.", 0)]
    public void ATraceThatCannotBeWrittenAtTheEnd_IsReportedOnce(string ending, int status)
    {
        string path = Path.Combine("no-such-directory", "trace.txt");
        var (exit, stdout, detail) = Run("PB5918SI", SilentProgram.Replace("MOVE 1 TO A.", ending, StringComparison.Ordinal), "WISEOWL_COBOL_IO_TRACE", path);
        Assert.True(exit == status, detail);
        Assert.Equal(2, detail.Split($"Wise Owl COBOL: the end of the run unit failed: WISEOWL_COBOL_IO_TRACE='{path}': the I-O status trace cannot be written: ").Length);
        Assert.DoesNotContain(Report, detail, StringComparison.Ordinal);
        Assert.Equal("", stdout);
    }

    /// <summary>An I-O status trace that cannot be written stops the run at its first event, with the one report and the status of an
    /// abnormal termination: the end of the run unit, which traces too, does not fail a second time and no exception leaves the process.</summary>
    [Theory]
    [InlineData("PB5918KC", KeyedProgram)]
    [InlineData("PB5918CO", PlainProgram)]
    public void ATraceThatCannotBeWritten_StopsTheRunWithOneReport(string programId, string program)
    {
        string path = Path.Combine("no-such-directory", "trace.txt");
        var (exit, stdout, detail) = Run(programId, program, "WISEOWL_COBOL_IO_TRACE", path);
        AssertStopped(exit, detail, $"WISEOWL_COBOL_IO_TRACE='{path}': the I-O status trace cannot be written: ");
        Assert.Equal(2, detail.Split(Report).Length);
        Assert.Equal("", stdout);
    }
}
