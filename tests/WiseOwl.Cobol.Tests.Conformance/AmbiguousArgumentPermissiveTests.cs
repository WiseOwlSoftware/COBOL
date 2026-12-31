// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>AN AMBIGUOUS NAME WHERE ITS STORAGE IS WANTED, under <c>--permissive</c>. A reference shall be unique (§2023:8.4.2.2.1, §1985:IV.4.3.8.1; COBOL1639); the mode takes the
/// first declaration instead, and every question about the reference has that one answer: the item whose storage the program shares is the item the statement names. Two elements named N
/// are declared, so a second answer would store in the other group, or in none.</summary>
public sealed class AmbiguousArgumentPermissiveTests
{
    private const string Called = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AMBSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NTH PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       P1.
           ADD 1 TO NTH.
           MOVE NTH TO L.
       END PROGRAM AMBSUB.
""";

    /// <summary>BY REFERENCE stores in the first N, BY CONTENT stores in neither, and a contained program's reference to the GLOBAL names is the same one.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void AsACallArgument_IsTheFirstDeclaration(int edition)
    {
        string source = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AMBMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 GLOBAL.
          05 N PIC X(3) VALUE "ABC".
       01 G2 GLOBAL.
          05 N PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
       P1.
           CALL "AMBSUB" USING N.
           DISPLAY G1 G2.
           CALL "AMBSUB" USING BY CONTENT N.
           DISPLAY G1 G2.
           CALL "AMBINNER".
           DISPLAY G1 G2.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AMBINNER.
       PROCEDURE DIVISION.
       P1.
           CALL "AMBSUB" USING N.
       END PROGRAM AMBINNER.
       END PROGRAM AMBMAIN.

""" + Called;
        AssertRuns(source, edition, "1  DEF\n1  DEF\n3  DEF", ambiguities: 3);
    }

    /// <summary>A function's argument and the ADDRESS OF an item want its storage as a CALL's argument does.</summary>
    [Fact]
    public void AsAFunctionArgumentAndAnAddress_IsTheFirstDeclaration() => AssertRuns("""
       IDENTIFICATION DIVISION.
       FUNCTION-ID. AMBFUN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       01 O PIC X(3).
       PROCEDURE DIVISION USING L RETURNING O.
       P1.
           MOVE L TO O.
       END FUNCTION AMBFUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AMBADDR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION AMBFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 N PIC X(3) VALUE "ABC".
       01 G2.
          05 N PIC X(3) VALUE "DEF".
       01 P USAGE POINTER.
       01 R PIC X(3).
       01 V PIC X(3) BASED.
       PROCEDURE DIVISION.
       P1.
           MOVE AMBFUN(N) TO R.
           DISPLAY R.
           SET P TO ADDRESS OF N.
           SET ADDRESS OF V TO P.
           MOVE "XYZ" TO V.
           DISPLAY G1 G2.
           STOP RUN.
       END PROGRAM AMBADDR.
""", 2023, "ABC\nXYZDEF", ambiguities: 2);

    private static void AssertRuns(string source, int edition, string expected, int ambiguities)
    {
        Assert.Equal(ambiguities, EditionHarness.CompileFull(source, edition).Errors.Count(e => e.Code == "COBOL1639"));
        var (_, errors, warnings) = EditionHarness.CompileFull(source, edition, permissive: true);
        Assert.Empty(errors);
        Assert.Equal(ambiguities, warnings.Count(w => w.Code == "COBOL1639"));
        var (ok, stdout, detail) = EditionHarness.CompileAndRun(source, edition, permissive: true);
        Assert.True(ok, detail);
        Assert.Equal(expected, stdout.ReplaceLineEndings("\n").TrimEnd('\n'));
    }
}
