// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>An imported skeleton is expanded under the compilation variables recorded at its definition (§2023:7.3.11.4 GR1: a
/// compilation variable "may be used ... in a constant entry where the FROM phrase is specified" in the text that follows its DEFINE;
/// the entry is text of the defining group, so the importing group's directives do not reach it).</summary>
public sealed class ExpansionCompilationVariablesTests
{
    private const string Box = """
        IDENTIFICATION DIVISION.
        CLASS-ID. BOX INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW.
        PROCEDURE DIVISION.
            DISPLAY "BOX".
        END METHOD SHOW.
        END OBJECT.
        END CLASS BOX.

        """;

    private static string Hold(bool defineInside) => $"""
        {(defineInside ? "" : ">>DEFINE XV AS 5\n")}IDENTIFICATION DIVISION.
        CLASS-ID. HOLD INHERITS FROM BASE USING ELEM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE
            CLASS ELEM.
        {(defineInside ? ">>DEFINE XV AS 5\n" : "")}OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 K CONSTANT FROM XV.
        01 ITEM USAGE OBJECT REFERENCE ELEM.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW-IT.
        PROCEDURE DIVISION.
            DISPLAY "K " K.
        END METHOD SHOW-IT.
        END OBJECT.
        END CLASS HOLD.
        """;

    private static string Client(string id, string directives) => $"""
        {directives}IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BOX
            CLASS HOLD
            CLASS HOLD-BOX EXPANDS HOLD USING BOX.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 HB USAGE OBJECT REFERENCE HOLD-BOX.
        PROCEDURE DIVISION.
            INVOKE HOLD-BOX "NEW" RETURNING HB
            INVOKE HB "SHOW-IT"
            STOP RUN.
        END PROGRAM {id}.
        """;

    private static CompilerDriver.Result Compile(string dir, string name, string source)
    {
        string src = Path.Combine(dir, name + ".cob");
        File.WriteAllText(src, source);
        return CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(2023, false), Path.Combine(dir, name + ".dll"),
            SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
    }

    [Theory]   // §2023:7.3.11.4 GR1
    [InlineData(false, "")]
    [InlineData(true, "")]
    [InlineData(false, ">>DEFINE XV AS 9\n")]
    [InlineData(true, ">>DEFINE XV AS 9\n")]
    public void AnImportedSkeleton_IsExpandedUnderTheVariablesOfItsDefinition(bool defineInside, string clientDirectives)
    {
        string dir = ScratchDirectory.Create("expansion-variables");
        try
        {
            var lib = Compile(dir, "LIBX", Box + Hold(defineInside));
            Assert.True(lib.Success, string.Join("\n", lib.Errors));
            var r = Compile(dir, "CLIENT", Client("CLIENT", clientDirectives));
            Assert.True(r.Success, string.Join("\n", r.Errors.Concat(r.Warnings)));
            var run = ProcessObserver.ObserveOrThrow(new ProcessStartInfo("dotnet", $"\"{Path.Combine(dir, "CLIENT.dll")}\"") { WorkingDirectory = dir },
                null, runDirectory: dir);
            Assert.True(run.ExitCode == 0, run.Stderr);
            Assert.Equal("K 5", run.Stdout.ReplaceLineEndings("\n").TrimEnd('\n'));   // the library's 5, never the client's 9
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
