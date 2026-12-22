// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// Two rules of a COBOL-2002 compilation that a conformance-suite case cannot show. A case states its reference format, so it never meets the default
/// one, and it shows a warning only by its presence, not by its absence.
/// </summary>
public sealed class CompilationDefaults2002Tests
{
    /// <summary>§2002:6: "The default reference format of a compilation group is fixed-form." The options name no format and the text holds no
    /// SOURCE FORMAT directive. The lines read differently in the other format: columns 1-6 hold a sequence number, an asterisk in column 7
    /// makes a comment of a DISPLAY, and columns 73-80 hold text that is no part of the program.</summary>
    [Fact]
    public void AGroupWithNoFormatStated_IsReadInFixedForm()
    {
        const string source =
            "000100 IDENTIFICATION DIVISION.\n" +
            "000200 PROGRAM-ID. DEFFMT.\n" +
            "000300 PROCEDURE DIVISION.\n" +
            "000400 P.\n" +
            "000500*    DISPLAY \"FREE\".\n" +
            "SEQ001     DISPLAY \"FIXED\".                                             TRAILING\n" +
            "000700     STOP RUN.\n";
        string dir = ScratchDirectory.Create("deffmt2002");
        try
        {
            string dll = Path.Combine(dir, "DEFFMT.dll");
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(
                CompiledProgramCache.StageSource(Path.Combine(dir, "DEFFMT.cob"), source), EditionInfo.Of(2002), dll));
            Assert.True(r.Success, string.Join("\n", r.Errors));
            var (exit, stdout, stderr) = CutRunner.RunExit(dll, dir);
            Assert.Equal("FIXED", stdout);
            Assert.Equal(0, exit);
            Assert.Equal("", stderr);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>§2002:7: FLAG-85 acts in the compilation stage, on "the structured compilation group" that the text manipulation stage leaves after the
    /// "conditional compilation directives" have acted. So the directive in the path an IF directive omits flags nothing, and the same directive in
    /// the path it includes flags the NUMVAL reference (§2002:7.2.11.3 GR1, GR4) with COBOL7390.</summary>
    [Theory]
    [InlineData("1 = 0", false)]
    [InlineData("1 = 1", true)]
    public void Flag85_ActsOnlyInTheStructuredCompilationGroup(string condition, bool flagged)
    {
        string source = string.Join('\n',
            $"       >>IF {condition}",
            "       >>FLAG-85 ALL ON",
            "       >>END-IF",
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. F85STAGE.",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       01 Y PIC X(10) VALUE \"123\".",
            "       01 X PIC 9(5).",
            "       PROCEDURE DIVISION.",
            "       P.",
            "           COMPUTE X = FUNCTION NUMVAL(Y).",
            "           STOP RUN.",
            "");
        string dir = ScratchDirectory.Create("f85stage2002");
        try
        {
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(
                CompiledProgramCache.StageSource(Path.Combine(dir, "F85STAGE.cob"), source), EditionInfo.Of(2002),
                Path.Combine(dir, "F85STAGE.dll"), SourceFormat: InitialReferenceFormat.Fixed));
            Assert.True(r.Success, string.Join("\n", r.Errors));
            Assert.Equal(flagged, r.Warnings.Any(w => w.Contains("COBOL7390", StringComparison.Ordinal)));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
