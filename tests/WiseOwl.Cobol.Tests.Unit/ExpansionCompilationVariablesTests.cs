// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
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
            Assert.True(lib.Success, string.Join("\n", lib.Diagnostics.Errors()));
            var r = Compile(dir, "CLIENT", Client("CLIENT", clientDirectives));
            Assert.True(r.Success, string.Join("\n", r.Diagnostics));
            var run = ProcessObserver.ObserveOrThrow(new ProcessStartInfo("dotnet", $"\"{Path.Combine(dir, "CLIENT.dll")}\"") { WorkingDirectory = dir },
                null, runDirectory: dir);
            Assert.True(run.ExitCode == 0, run.Stderr);
            Assert.Equal("K 5", run.Stdout.ReplaceLineEndings("\n").TrimEnd('\n'));   // the library's 5, never the client's 9
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A skeleton whose OBJECT data reads XV before and after <paramref name="inside"/>, a run of directive lines written between
    /// its constant entries, under <paramref name="head"/>, the directives before the definition: KA reads the 5 they leave XV at, KB and
    /// KC are written after the directives inside.</summary>
    private static string Positional(string head, string inside, string kb, string kc) => $"""
        {head}
        IDENTIFICATION DIVISION.
        CLASS-ID. HOLD INHERITS FROM BASE USING ELEM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE
            CLASS ELEM.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 KA CONSTANT FROM XV.
        {inside}
        01 KB CONSTANT {kb}.
        {kc}
        01 ITEM USAGE OBJECT REFERENCE ELEM.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW-IT.
        PROCEDURE DIVISION.
            DISPLAY "KA " KA " KB " KB " KC " KC.
        END METHOD SHOW-IT.
        END OBJECT.
        END CLASS HOLD.
        """;

    private const string Five = ">>DEFINE XV AS 5";

    /// <summary>The directives before and inside the definition, what KB and KC are written as, and what the run displays: each constant
    /// entry reads the value in force where it stands (§2023:7.3.11.4 GR1), after an OVERRIDE (GR3), an OFF (GR2) or a POP that restores
    /// the table a PUSH saved (§2023:7.3.20.4 GR1); a name defined AS an arithmetic expression keeps the value the expression had at its
    /// DEFINE (GR6: it "references the resultant value"), whatever its operands' names come to reference later, before the definition
    /// (an OFF, an OVERRIDE) or inside it.</summary>
    public static TheoryData<string, string, string, string, string> PositionalCases => new()
    {
        { Five, ">>DEFINE XV AS 7 OVERRIDE", "FROM XV", "01 KC CONSTANT FROM XV.", "KA 5 KB 7 KC 7" },
        { Five, ">>DEFINE XV OFF", "AS 7", "01 KC CONSTANT AS 8.", "KA 5 KB 7 KC 8" },
        { Five, ">>PUSH DEFINE\n>>DEFINE XV AS 7 OVERRIDE", "FROM XV", ">>POP DEFINE\n01 KC CONSTANT FROM XV.", "KA 5 KB 7 KC 5" },
        { Five + "\n>>DEFINE WV AS 1\n>>DEFINE YV AS WV + 1\n>>DEFINE WV OFF", "", "FROM YV", "01 KC CONSTANT AS 8.", "KA 5 KB 2 KC 8" },
        { ">>DEFINE XV AS 1\n>>DEFINE YV AS XV + 1\n>>DEFINE XV AS 5 OVERRIDE", "", "FROM YV", "01 KC CONSTANT AS 8.", "KA 5 KB 2 KC 8" },
        { Five, ">>DEFINE YV AS XV * 2\n>>DEFINE XV AS 1 OVERRIDE", "FROM YV", "01 KC CONSTANT FROM XV.", "KA 5 KB 10 KC 1" },
    };

    [Theory]   // §2023:7.3.11.4 GR1/GR2/GR3/GR6, §2023:7.3.20.4 GR1
    [MemberData(nameof(PositionalCases))]
    public void AnImportedSkeleton_ReadsEachVariableWhereItsEntryStands(string head, string inside, string kb, string kc, string expected)
    {
        string dir = ScratchDirectory.Create("expansion-variables-positional");
        try
        {
            var lib = Compile(dir, "LIBX", Box + Positional(head, inside, kb, kc));
            Assert.True(lib.Success, string.Join("\n", lib.Diagnostics.Errors()));
            var r = Compile(dir, "CLIENT", Client("CLIENT", ""));
            Assert.True(r.Success, string.Join("\n", r.Diagnostics));
            Assert.Equal(expected, Run(dir, "CLIENT"));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]   // the same text expanded in the group that writes it, its expansion compiled in an assembly of its own or the group's
    [MemberData(nameof(PositionalCases))]
    public void AWrittenSkeleton_ReadsEachVariableWhereItsEntryStands(string head, string inside, string kb, string kc, string expected)
    {
        string dir = ScratchDirectory.Create("expansion-variables-written");
        try
        {
            var r = Compile(dir, "INGROUP", Box + Positional(head, inside, kb, kc) + "\n" + Client("INGROUP", ""));
            Assert.True(r.Success, string.Join("\n", r.Diagnostics));
            Assert.Equal(expected, Run(dir, "INGROUP"));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Run(string dir, string name)
    {
        var run = ProcessObserver.ObserveOrThrow(new ProcessStartInfo("dotnet", $"\"{Path.Combine(dir, name + ".dll")}\"") { WorkingDirectory = dir },
            null, runDirectory: dir);
        Assert.True(run.ExitCode == 0, run.Stderr);
        return run.Stdout.ReplaceLineEndings("\n").TrimEnd('\n');
    }
}
