// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The extension <c>accept-from-environment</c> (docs/conformance/3.2) and the device-names of DOC-A.1-189 against a process that has arguments and variables: a suite test runs with neither. The
/// expected values are the extension's documented rules, which GnuCOBOL's behavior agrees with.
/// </summary>
public sealed class HostEnvironmentDeviceTests
{
    private static (int Exit, string Output, string Error) Run(string source, int edition, string[] arguments, params (string Name, string Value)[] variables)
    {
        string dir = ScratchDirectory.Create("hostenv");
        try
        {
            string dll = Path.Combine(dir, "prog.dll");
            string src = CompiledProgramCache.StageSource(Path.Combine(dir, "prog.cob"), source);
            var result = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), dll, SourceFormat: TestSourceFormat.Inline));
            Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
            var psi = new ProcessStartInfo("dotnet") { WorkingDirectory = dir };
            psi.ArgumentList.Add(dll);
            foreach (string argument in arguments) psi.ArgumentList.Add(argument);
            foreach (var (name, value) in variables) psi.Environment[name] = value;
            var run = ProcessObserver.ObserveOrThrow(psi, null, runDirectory: dir);
            return (run.ExitCode, CutRunner.Normalize(run.Stdout), CutRunner.Normalize(run.Stderr));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The arguments are read one after another from the first; ARGUMENT-NUMBER counts them and selects the next one, a number that is no argument's selecting nothing; an
    /// argument after the last is the exception and leaves the receiver. The command line has one space between two arguments, and a numeric receiver takes a number.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void TheArguments_AreReadInOrder_CountedAndSelected(int edition)
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. HENARGS.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 X PIC X(9).
            01 L PIC X(20).
            01 N PIC 9(4).
            PROCEDURE DIVISION.
            MAIN.
                ACCEPT N FROM ARGUMENT-NUMBER. DISPLAY N.
                ACCEPT L FROM COMMAND-LINE. DISPLAY "[" L "]".
                ACCEPT X FROM ARGUMENT-VALUE
                    ON EXCEPTION DISPLAY "NONE"
                    NOT ON EXCEPTION DISPLAY "1 " X.
                ACCEPT N FROM ARGUMENT-VALUE. DISPLAY "2 " N.
                ACCEPT X FROM ARGUMENT-VALUE. DISPLAY "3 " X.
                ACCEPT X FROM ARGUMENT-VALUE
                    ON EXCEPTION DISPLAY "NO FOURTH, " X
                    NOT ON EXCEPTION DISPLAY "4 " X.
                DISPLAY 2 UPON ARGUMENT-NUMBER
                    NOT ON EXCEPTION DISPLAY "SELECTED".
                DISPLAY 4 UPON ARGUMENT-NUMBER
                    ON EXCEPTION DISPLAY "NO FOURTH".
                ACCEPT X FROM ARGUMENT-VALUE. DISPLAY "2 " X.
                STOP RUN.
            """;
        var (exit, output, _) = Run(source, edition, ["first", "17", "a third"]);
        Assert.Equal("0003\n[first 17 a third    ]\n1 first\n2 0017\n3 a third\nNO FOURTH, a third\nSELECTED\nNO FOURTH\n2 17", output);
        Assert.Equal(0, exit);
    }

    /// <summary>A variable of the process's environment is read by its literal or its item name, trailing spaces of the item no part of it, under the statement and under the device
    /// pair; a value longer than the receiver is cut. A mnemonic-name of the device does the same.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void AVariableOfTheProcess_IsReadByItsName(int edition)
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. HENVARS.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SPECIAL-NAMES.
                ENVIRONMENT-NAME IS WHICH
                ENVIRONMENT-VALUE IS VAR-VALUE.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 V PIC X(30) VALUE "WISEOWL_TEST_VARIABLE".
            01 X PIC X(9).
            PROCEDURE DIVISION.
            MAIN.
                ACCEPT X FROM ENVIRONMENT "WISEOWL_TEST_VARIABLE". DISPLAY X.
                MOVE SPACE TO X.
                ACCEPT X FROM ENVIRONMENT V. DISPLAY X.
                MOVE SPACE TO X.
                DISPLAY V UPON WHICH.
                ACCEPT X FROM VAR-VALUE
                    NOT ON EXCEPTION DISPLAY X.
                STOP RUN.
            """;
        var (_, output, _) = Run(source, edition, [], ("WISEOWL_TEST_VARIABLE", "some value"));
        Assert.Equal("some valu\nsome valu\nsome valu", output);
    }

    /// <summary>SYSERR and STDERR with no SPECIAL-NAMES entry are standard error (DOC-A.1-189).</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void AnErrorDevice_WithoutAMnemonicName_IsStandardError(int edition)
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. HENERR.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "OUT".
                DISPLAY "ERR 1" UPON SYSERR.
                DISPLAY "ERR 2" UPON STDERR.
                STOP RUN.
            """;
        var (_, output, error) = Run(source, edition, []);
        Assert.Equal("OUT", output);
        Assert.Equal("ERR 1\nERR 2", error);
    }
}
