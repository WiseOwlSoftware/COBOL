// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// Rules of a COBOL-2002 or COBOL-2014 compilation that a conformance-suite case cannot show. A case states its reference format, so it never meets the default
/// one, and it shows a warning only by its presence, not by its absence.
/// </summary>
public sealed class CompilationDefaultsTests
{
    /// <summary>§2002:6: "The default reference format of a compilation group is fixed-form." The options name no format and the text holds no
    /// SOURCE FORMAT directive. The lines read differently in the other format: columns 1-6 hold a sequence number, an asterisk in column 7
    /// makes a comment of a DISPLAY, and columns 73-80 hold text that is no part of the program. COBOL-2014: §2014:6.1, "The default
    /// reference format of a compilation group is fixed-form", and §2014:7.3.19.2 GR2 of the SOURCE FORMAT directive.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void AGroupWithNoFormatStated_IsReadInFixedForm(int edition)
    {
        const string source =
            "000100 IDENTIFICATION DIVISION.\n" +
            "000200 PROGRAM-ID. DEFFMT.\n" +
            "000300 PROCEDURE DIVISION.\n" +
            "000400 P.\n" +
            "000500*    DISPLAY \"FREE\".\n" +
            "SEQ001     DISPLAY \"FIXED\".                                             TRAILING\n" +
            "000700     STOP RUN.\n";
        string dir = ScratchDirectory.Create("deffmt");
        try
        {
            string dll = Path.Combine(dir, "DEFFMT.dll");
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(
                CompiledProgramCache.StageSource(Path.Combine(dir, "DEFFMT.cob"), source), EditionInfo.Of(edition), dll));
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            var (exit, stdout, stderr) = CutRunner.RunExit(dll, dir);
            Assert.Equal("FIXED", stdout);
            Assert.Equal(0, exit);
            Assert.Equal("", stderr);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>§2014:7.3.19.2 GR4: "A SOURCE FORMAT directive that is the first line of a compilation group or library text may be in
    /// either fixed form or free form." Here it opens the group and sets the format of the lines that follow. The options name no format,
    /// and the lines after the directive are free form: they start in column 1 to column 5, which fixed form would read as a sequence
    /// number area.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void AFirstLineDirectiveOfAGroup_IsReadInFreeForm(int edition)
    {
        const string source =
            ">>SOURCE FORMAT FREE\nIDENTIFICATION DIVISION.\nPROGRAM-ID. SF4A.\nPROCEDURE DIVISION.\n    DISPLAY \"DONE\".\n    STOP RUN.\n";
        string dir = ScratchDirectory.Create("srcfirst");
        try
        {
            string dll = Path.Combine(dir, "SF4A.dll");
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(
                CompiledProgramCache.StageSource(Path.Combine(dir, "SF4A.cob"), source), EditionInfo.Of(edition), dll));
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            var (exit, stdout, stderr) = CutRunner.RunExit(dll, dir);
            Assert.Equal("DONE", stdout);
            Assert.Equal(0, exit);
            Assert.Equal("", stderr);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>§2002:7: FLAG-85 acts in the compilation stage, on "the structured compilation group" that the text manipulation stage leaves after the
    /// "conditional compilation directives" have acted. So the directive in the path an IF directive omits flags nothing, and the same directive in
    /// the path it includes flags the NUMVAL reference (§2002:7.2.11.3 GR1, GR4) with COBOL7390. §2014:7.1 Table 1 gives FLAG-85
    /// the compilation stage in COBOL-2014 too.</summary>
    [Theory]
    [InlineData(2002, "1 = 0", false)]
    [InlineData(2002, "1 = 1", true)]
    [InlineData(2014, "1 = 0", false)]
    [InlineData(2014, "1 = 1", true)]
    public void Flag85_ActsOnlyInTheStructuredCompilationGroup(int edition, string condition, bool flagged)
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
        string dir = ScratchDirectory.Create("f85stage");
        try
        {
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(
                CompiledProgramCache.StageSource(Path.Combine(dir, "F85STAGE.cob"), source), EditionInfo.Of(edition),
                Path.Combine(dir, "F85STAGE.dll"), SourceFormat: InitialReferenceFormat.Fixed));
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            Assert.Equal(flagged, r.Diagnostics.Warnings().Any(w => w.Code == "COBOL7390"));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>§2014:10.6.1: the general format of a compilation group encloses its source units in brackets, so a group may have
    /// none. A text with only comments translates and defines no program (§2002:10.5.1).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AGroupOfNoSourceUnits_Translates(int edition)
    {
        const string source = "      * a compilation group with no source unit\n\n      *> and its last comment\n";
        string dir = ScratchDirectory.Create("nounits");
        try
        {
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(
                CompiledProgramCache.StageSource(Path.Combine(dir, "NOUNITS.cob"), source), EditionInfo.Of(edition), Path.Combine(dir, "NOUNITS.dll")));
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            Assert.Empty(r.Diagnostics.Warnings());
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
