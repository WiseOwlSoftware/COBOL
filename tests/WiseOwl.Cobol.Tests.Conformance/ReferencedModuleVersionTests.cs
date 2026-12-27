// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A MODULE COMPILED FOR ANOTHER CALL ABI IS REFUSED BY EVERY REFERENCE TO IT (DESIGN-external-repository §15.4): a class,
/// a factory, an interface and an exception object are .NET references the CLR binds with no run-unit step, so the module that
/// names one states the module it lives in at its own registration, and the run unit refuses it there, before any statement
/// runs. Each case compiles a library and a client against it, then puts a module of the same assembly name that states the
/// preceding call ABI in the library's place. A program or function is found by the sibling probe, which makes the same
/// refusal at the activation (<see cref="RunTimeLocateFaultTests"/>).
/// </summary>
public sealed class ReferencedModuleVersionTests
{
    private const string Library = """
        IDENTIFICATION DIVISION.
        CLASS-ID. K INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. NEXTNO.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9(4).
        PROCEDURE DIVISION RETURNING R.
            MOVE 6 TO R.
        END METHOD NEXTNO.
        END FACTORY.
        END CLASS K.
        IDENTIFICATION DIVISION.
        INTERFACE-ID. I.
        PROCEDURE DIVISION.
        METHOD-ID. M.
        PROCEDURE DIVISION.
        END METHOD M.
        END INTERFACE I.
        """;

    private static string Client(string repository, string data, string procedure) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P8493C.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            {repository}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9(4) VALUE 0.
        {data}
        PROCEDURE DIVISION.
        {procedure}
        END PROGRAM P8493C.
        """;

    private static void Compile(string dir, string name, string source)
    {
        var r = CompiledProgramCache.Compile(new CompilerDriver.Options(CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source),
            EditionInfo.Of(2002), Path.Combine(dir, name + ".dll"), SourceFormat: InitialReferenceFormat.Free));
        Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
    }

    /// <summary>Replace the module <paramref name="name"/> by one whose registration member states the preceding call ABI. It holds nothing else, because
    /// the run unit asks for its versions before anything of it is used.</summary>
    private static void ReplaceByAnEarlierAbi(string dir, string name)
    {
        File.Delete(Path.Combine(dir, name + ".dll"));
        NonCobolElement.CompileCSharp(dir, name, $$"""
            namespace Cobol.{{name}}
            {
                public static class __CobolModule
                {
                    public static void EnsureRegistered() => WiseOwl.Cobol.Runtime.Control.RunUnit.Current.Programs.RegisterModule(
                        "Cobol.{{name}}.__CobolModule", "{{RuntimeAbi.Version}}", {{RuntimeAbi.CallAbi - 1}}, static () => { });
                }
            }
            """, runtimeConfigOf: null);
    }

    private static void AssertRefused(string dir, string module)
    {
        var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P8493C.dll"), dir);
        Assert.NotEqual(0, exit);
        Assert.DoesNotContain("START", stdout, StringComparison.Ordinal);
        Assert.Contains($"Cobol.{module}.__CobolModule", stderr, StringComparison.Ordinal);
        Assert.Contains($"call ABI {RuntimeAbi.CallAbi - 1}", stderr, StringComparison.Ordinal);
        Assert.Contains($"call ABI {RuntimeAbi.CallAbi} ", stderr, StringComparison.Ordinal);
    }

    private static string Lines(string stdout) => stdout.ReplaceLineEndings("\n").TrimEnd('\n');

    [Theory]
    [InlineData("factory", "CLASS K", "", "    DISPLAY \"START\". INVOKE K \"NEXTNO\" RETURNING A. STOP RUN.")]
    [InlineData("object", "CLASS K", "01 O OBJECT REFERENCE K.", "    DISPLAY \"START\". INVOKE K \"NEW\" RETURNING O. STOP RUN.")]
    [InlineData("universal", "CLASS K", "01 O OBJECT REFERENCE.", "    DISPLAY \"START\". SET O TO K. INVOKE O \"NEXTNO\" RETURNING A. STOP RUN.")]
    [InlineData("interface", "INTERFACE I", "01 O OBJECT REFERENCE I.", "    DISPLAY \"START\". IF O = NULL DISPLAY \"NULL\". STOP RUN.")]
    [InlineData("exception", "CLASS K", "", "DECLARATIVES.\nD SECTION.\n    USE AFTER EXCEPTION OBJECT K.\nD-P.\n    DISPLAY \"D\".\nEND DECLARATIVES.\nM SECTION.\nM-P.\n    DISPLAY \"START\". STOP RUN.")]
    [InlineData("unexecuted", "CLASS K", "", "    DISPLAY \"START\". IF A = 1 INVOKE K \"NEXTNO\" RETURNING A. STOP RUN.")]
    public void AReferenceToATypeOfAModuleOfAnotherCallAbi_IsRefused(string kind, string repository, string data, string procedure)
    {
        string dir = ScratchDirectory.Create("abi-" + kind);
        try
        {
            Compile(dir, "P8493L", Library);
            Compile(dir, "P8493C", Client(repository, data, procedure));
            Assert.Equal(0, CutRunner.RunExit(Path.Combine(dir, "P8493C.dll"), dir).exitCode);
            ReplaceByAnEarlierAbi(dir, "P8493L");
            AssertRefused(dir, "P8493L");
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]   // The client names a type of P8493M alone, whose class inherits the replaced module's: the modules a module names are asked in turn.
    public void AModuleReachedThroughAnotherModule_IsRefused()
    {
        string dir = ScratchDirectory.Create("abi-transitive");
        try
        {
            Compile(dir, "P8493L", Library);
            Compile(dir, "P8493M", """
                IDENTIFICATION DIVISION.
                CLASS-ID. MID INHERITS FROM K.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS K.
                END CLASS MID.
                """);
            Compile(dir, "P8493C", Client("CLASS MID", "", "    DISPLAY \"START\". INVOKE MID \"NEXTNO\" RETURNING A. DISPLAY A. STOP RUN."));
            var (exit, stdout, _) = CutRunner.RunExit(Path.Combine(dir, "P8493C.dll"), dir);
            Assert.Equal((0, "START\n0006"), (exit, Lines(stdout)));
            ReplaceByAnEarlierAbi(dir, "P8493L");
            AssertRefused(dir, "P8493L");
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]   // The same reference from a module the run unit loads for a CALL: the program is not made available (§2023:14.9.4.4 GR3b), at each CALL.
    public void ACalledProgramWhoseModuleNamesARefusedOne_IsNotLocated()
    {
        string dir = ScratchDirectory.Create("abi-called");
        try
        {
            Compile(dir, "P8493L", Library);
            Compile(dir, "P8493P", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P8493P.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS K.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 A PIC 9(4).
                PROCEDURE DIVISION.
                    INVOKE K "NEXTNO" RETURNING A. DISPLAY A. GOBACK.
                END PROGRAM P8493P.
                """);
            Compile(dir, "P8493C", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P8493C.
                PROCEDURE DIVISION.
                    CALL "P8493P" ON EXCEPTION DISPLAY "NOT AVAILABLE" END-CALL.
                    CALL "P8493P" ON EXCEPTION DISPLAY "NOT AVAILABLE" END-CALL.
                    STOP RUN.
                END PROGRAM P8493C.
                """);
            Assert.Equal("0006\n0006", Lines(CutRunner.RunExit(Path.Combine(dir, "P8493C.dll"), dir).stdout));
            ReplaceByAnEarlierAbi(dir, "P8493L");
            var (exit, stdout, _) = CutRunner.RunExit(Path.Combine(dir, "P8493C.dll"), dir);
            Assert.Equal((0, "NOT AVAILABLE\nNOT AVAILABLE"), (exit, Lines(stdout)));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]   // A module that is not deployed has no version to refuse: a run unit that executes no statement needing it runs.
    public void AReferenceNoStatementExecutes_ToAModuleThatIsNotDeployed_RefusesNothing()
    {
        string dir = ScratchDirectory.Create("abi-absent");
        try
        {
            Compile(dir, "P8493L", Library);
            Compile(dir, "P8493C", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P8493C.
                PROCEDURE DIVISION.
                    DISPLAY "START". STOP RUN.
                END PROGRAM P8493C.
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P8493D.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS K.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 A PIC 9(4).
                PROCEDURE DIVISION.
                    INVOKE K "NEXTNO" RETURNING A. GOBACK.
                END PROGRAM P8493D.
                """);
            File.Delete(Path.Combine(dir, "P8493L.dll"));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P8493C.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("START", Lines(stdout));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
