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
/// ⛔ A REFERENCE-MODIFIED ARGUMENT OF A PROGRAM, A FUNCTION AND A METHOD ANOTHER COMPILATION DEFINED (ISO §2023:14.8.2.3.2, §2023:8.4.3.3.4
/// GR5 and GR6; docs/conformance D-RM1; kb/Work PB9146). The definitions reach the caller's compilation through the external
/// repository (§2023:12.3.8.4 GR6), so the formal parameter's description is the one the library's compilation published. The rule is
/// the one a formal parameter of the same compilation has: a slice conforms to an elementary formal of its category, usage and length
/// and to an ANY LENGTH one of any length; the suite's cases state it for one compilation.
/// </summary>
public sealed class ReferenceModifiedArgumentAcrossAssembliesTests
{
    private const string Library = """
        IDENTIFICATION DIVISION.
        FUNCTION-ID. N9146LF.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC X ANY LENGTH.
        01 B PIC X(2).
        01 R PIC 9(4).
        PROCEDURE DIVISION USING BY REFERENCE A B RETURNING R.
            DISPLAY "F:" A "," B "|"
            MOVE FUNCTION LENGTH (A) TO R
            GOBACK.
        END FUNCTION N9146LF.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. N9146LP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC X(2).
        01 B PIC X(3).
        PROCEDURE DIVISION USING BY REFERENCE A RETURNING B.
            DISPLAY "P:" A "|"
            MOVE "PQ" TO A
            MOVE "rst" TO B
            GOBACK.
        END PROGRAM N9146LP.
        IDENTIFICATION DIVISION.
        CLASS-ID. C9146L INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. M.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC X ANY LENGTH.
        01 B PIC N(2).
        PROCEDURE DIVISION USING BY REFERENCE A B.
            DISPLAY "M:" A "," B "|".
            MOVE ALL "z" TO A.
            MOVE N"ZQ" TO B.
        END METHOD M.
        END FACTORY.
        END CLASS C9146L.
        """;

    private static string Client(string statements) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. N9146LC.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION N9146LF
            PROGRAM N9146LP
            CLASS C9146L.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9 VALUE 2.
        01 X PIC X(7) VALUE "abcdefg".
        01 Z PIC N(5) VALUE N"vwxyz".
        01 R PIC 9(4).
        PROCEDURE DIVISION.
        {statements}
            GOBACK.
        END PROGRAM N9146LC.
        """;

    private static CompilerDriver.Result Compile(string dir, string name, string source, int edition) =>
        CompiledProgramCache.Compile(new CompilerDriver.Options(CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source),
            EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"), SourceFormat: InitialReferenceFormat.Free));

    private static void WithLibrary(int edition, Action<string> body)
    {
        string dir = ScratchDirectory.Create("slice-argument");
        try
        {
            var library = Compile(dir, "N9146LIB", Library, edition);
            Assert.True(library.Success, string.Join("\n", library.Diagnostics.Errors()));
            body(dir);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>DERIVATION (X = "abcdefg", Z = N"vwxyz", N = 2): X (4:N) is "de" and X (3:2) "cd"; the program makes positions 3 and 4 "PQ"
    /// (§2023:14.2.3 GR8) and returns "rst" into positions 5 to 7; the method then receives the two positions "bP", which become "zz",
    /// and the second and third position of Z, which become "ZQ".</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ASliceConformsToAPublishedFormalParameter_AsToOneOfItsOwnCompilation(int edition) => WithLibrary(edition, dir =>
    {
        var r = Compile(dir, "N9146LC", Client("""
                MOVE FUNCTION N9146LF (X (4:N) X (3:2)) TO R
                DISPLAY R
                CALL N9146LP USING X (3:2) RETURNING X (5:3)
                DISPLAY X
                INVOKE C9146L "M" USING X (2:N) Z (2:2)
                DISPLAY X " " Z
            """), edition);
        Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
        var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "N9146LC.dll"), dir);
        Assert.True(exit == 0, stderr);
        Assert.Equal("F:de,cd|\n0002\nP:cd|\nabPQrst\nM:bP,wx|\nazzQrst vZQyz", stdout.ReplaceLineEndings("\n"));
    });

    [Theory]
    [InlineData("    MOVE FUNCTION N9146LF (X (4:N) X (3:N)) TO R", "COBOL2470", "is known only when the program runs, and the formal parameter has 2 positions")]
    [InlineData("    CALL N9146LP USING X (3:3) RETURNING X (5:3)", "COBOL1688", "the argument has 3 positions and the formal parameter has 2")]
    [InlineData("    CALL N9146LP USING X (3:2) RETURNING X (5:2)", "COBOL1736", "the receiving item has 2 positions and the returning item has 3")]
    [InlineData("    INVOKE C9146L \"M\" USING X (2:N) Z (1:3)", "COBOL0828", "the argument has 3 positions and the formal parameter has 2")]
    public void ASliceOfAnotherOrUnknownLength_IsRefusedWithItsReason(string statement, string code, string reason) => WithLibrary(2023, dir =>
    {
        var r = Compile(dir, "N9146LC", Client(statement), 2023);
        Assert.False(r.Success);
        var error = Assert.Single(r.Diagnostics.Errors());
        Assert.Equal(code, error.Code);
        Assert.Contains(reason, error.ToString());
    });
}
