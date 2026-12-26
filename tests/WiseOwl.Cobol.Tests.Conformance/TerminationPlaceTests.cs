// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The report of an abnormal run-unit termination names the statement at fault: its source file, line and column, the source element that holds
/// it, and the statements that activated that element (kb/Work PB9226). ISO §2023:14.6.12 has the operating system "indicate an abnormal
/// termination", and leaves its form to the implementor; the places are those the programs below are written at. Every program runs from each back
/// end's assembly, in code the CLR compiled for speed too.
/// </summary>
public sealed class TerminationPlaceTests
{
    private const string TieredCompilation = "DOTNET_TieredCompilation";

    private static void Compile(string dir, string name, string source, string backend, int edition = 2023)
    {
        string path = Path.Combine(dir, name + ".cob");
        File.WriteAllText(path, source.ReplaceLineEndings("\n"));
        var result = CompilerDriver.Compile(
            new CompilerDriver.Options(path, EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"), CopyPaths: [dir], SourceFormat: TestSourceFormat.Inline),
            Backends.Create(Backend(backend)));
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
    }

    private static BackendId Backend(string name) => Enum.GetValues<BackendId>().Single(b => BackendNames.Of(b) == name);

    private static (int Exit, string[] Report) Run(string dir, string name, bool optimized = false)
    {
        var (exit, _, stderr) = CutRunner.RunExit(Path.Combine(dir, name + ".dll"), dir,
            env: new Dictionary<string, string?> { [TieredCompilation] = optimized ? "0" : "1" });
        return (exit, stderr.ReplaceLineEndings("\n").TrimEnd('\n').Split('\n'));
    }

    /// <summary>Compile <paramref name="source"/> as MAIN with each back end and check the report's lines under its first.</summary>
    private static void Reports(string source, string firstLine, params string[] places)
    {
        foreach (string backend in (string[])["csharp", "cecil", "srm"])
        {
            string dir = ScratchDirectory.Create("place");
            try
            {
                Compile(dir, "main", source, backend);
                var (exit, report) = Run(dir, "main");
                Assert.Equal(1, exit);
                Assert.StartsWith("abnormal run-unit termination: " + firstLine, report[0], StringComparison.Ordinal);
                Assert.Equal(places, report[1..]);
            }
            finally { ScratchDirectory.Remove(dir); }
        }
    }

    [Fact]
    public void StatementInAPerformedParagraph_OfANestedProgram() => Reports("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OUTER.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 99 VALUE 11.
        PROCEDURE DIVISION.
        MAIN.
            PERFORM P1
            STOP RUN.
        P1.
            DISPLAY "p1"
            CALL "INNER" USING N.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INNER.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TBL.
           05 ITEM PIC 9 OCCURS 3 TIMES VALUE 7.
        LINKAGE SECTION.
        01 N PIC 99.
        PROCEDURE DIVISION USING N.
        >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
        Q1.
            PERFORM Q2
            GOBACK.
        Q2.
            IF N > 1
               DISPLAY
                 ITEM(N)
            END-IF.
        END PROGRAM INNER.
        END PROGRAM OUTER.
        """, "EC-BOUND-SUBSCRIPT (fatal): subscript 11 is outside 1..3",
        "   at main.cob(28,8) in program INNER",
        "   called from main.cob(12,5) in program OUTER");

    [Fact]
    public void FunctionActivatedByAFactoryMethod() => Reports("""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. PICKIT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TBL.
           05 ITEM PIC 9 OCCURS 3 TIMES VALUE 7.
        LINKAGE SECTION.
        01 N PIC 99.
        01 R PIC 9.
        PROCEDURE DIVISION USING N RETURNING R.
        >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
            MOVE ITEM(N) TO R
            GOBACK.
        END FUNCTION PICKIT.
        IDENTIFICATION DIVISION.
        CLASS-ID. TOOL AS "Tool-One".
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION PICKIT.
        IDENTIFICATION DIVISION.
        FACTORY.
        PROCEDURE DIVISION.
        IDENTIFICATION DIVISION.
        METHOD-ID. RUN-IT.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 N PIC 99 VALUE 9.
        PROCEDURE DIVISION.
        A1.
            PERFORM A2
            GOBACK.
        A2.
            DISPLAY PICKIT(N).
        END METHOD RUN-IT.
        END FACTORY.
        END CLASS TOOL.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MY-MAIN AS "Main-One".
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS TOOL AS "Tool-One".
        PROCEDURE DIVISION.
            INVOKE TOOL "RUN-IT"
            STOP RUN.
        END PROGRAM MY-MAIN.
        """, "EC-BOUND-SUBSCRIPT (fatal): subscript 9 is outside 1..3",
        "   at main.cob(12,5) in function PICKIT",
        "   called from main.cob(34,5) in method RUN-IT of class TOOL",
        "   called from main.cob(45,5) in program MY-MAIN");

    [Fact]
    public void PropertyMethodOfAnObject() => Reports("""
        IDENTIFICATION DIVISION.
        CLASS-ID. ACCT INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TBL.
           05 ITEM PIC 9 OCCURS 3 TIMES VALUE 7.
        PROCEDURE DIVISION.
        >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
        IDENTIFICATION DIVISION.
        METHOD-ID. GET PROPERTY AMOUNT.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 I PIC 99 VALUE 9.
        LINKAGE SECTION.
        01 R PIC 9.
        PROCEDURE DIVISION RETURNING R.
            MOVE ITEM(I) TO R
            GOBACK.
        END METHOD.
        END OBJECT.
        END CLASS ACCT.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PROPM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS ACCT
            PROPERTY AMOUNT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A OBJECT REFERENCE ACCT.
        01 X PIC 9.
        PROCEDURE DIVISION.
            INVOKE ACCT "NEW" RETURNING A
            MOVE AMOUNT OF A TO X
            STOP RUN.
        END PROGRAM PROPM.
        """, "EC-BOUND-SUBSCRIPT (fatal): subscript 9 is outside 1..3",
        "   at main.cob(23,5) in the GET method of property AMOUNT of class ACCT",
        "   called from main.cob(41,5) in program PROPM");

    /// <summary>The condition of an iterated PERFORM is the PERFORM's, though the body's statements ran before it; a declarative that ran and did not resume does
    /// not move the place; the statement of a SORT's output procedure is the one at work, not the SORT; and a program that is not found is the CALL's.</summary>
    [Fact]
    public void TheStatementAtWork_IsTheOneNamed()
    {
        Reports("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. DECLP.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 TBL.
               05 ITEM PIC 9 OCCURS 3 TIMES VALUE 7.
            01 I PIC 99 VALUE 1.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D1 SECTION.
                USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
            D1P.
                DISPLAY "declarative".
            END DECLARATIVES.
            M SECTION.
            >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
            MAIN.
                PERFORM
                    UNTIL ITEM(I) = 0
                  DISPLAY "body"
                  ADD 1 TO I
                END-PERFORM
                STOP RUN.
            """, "EC-BOUND-SUBSCRIPT (fatal): subscript 4 is outside 1..3", "   at main.cob(18,5) in program DECLP");
        Reports("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. FSORT.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT SW ASSIGN TO "sw.tmp".
            DATA DIVISION.
            FILE SECTION.
            SD SW.
            01 SR PIC 9.
            WORKING-STORAGE SECTION.
            01 Z PIC 9 VALUE 0.
            PROCEDURE DIVISION.
            >>TURN EC-SIZE CHECKING ON
            MAIN.
                SORT SW ON ASCENDING KEY SR
                  INPUT PROCEDURE INP
                  OUTPUT PROCEDURE OUTP
                STOP RUN.
            INP.
                MOVE 1 TO SR
                RELEASE SR.
            OUTP.
                DIVIDE 5 BY Z GIVING Z.
            """, "EC-SIZE-ZERO-DIVIDE (fatal)", "   at main.cob(24,5) in program FSORT");
        Reports("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. CALLNO.
            PROCEDURE DIVISION.
                DISPLAY "before"
                CALL "NOSUCH"
                DISPLAY "after"
                STOP RUN.
            """, "CALL 'NOSUCH': program not found", "   at main.cob(5,5) in program CALLNO");
    }

    /// <summary>The statement of a copybook is in the copybook, whose name is written from the directory of the program's source; the CALL
    /// of a separately compiled program is in that program's own source. A module whose PDB is not deployed names its program alone, and with no
    /// PDB at all, or one that cannot be read, the report is the condition's one line and the exit status is the same.</summary>
    [Theory]
    [InlineData("csharp")]
    [InlineData("cecil")]
    [InlineData("srm")]
    public void SeparateModuleAndCopybook_WithAndWithoutTheirPdbs(string backend)
    {
        string dir = ScratchDirectory.Create("placex");
        try
        {
            Directory.CreateDirectory(Path.Combine(dir, "books"));
            File.WriteAllText(Path.Combine(dir, "books", "div.cpy"), "DISPLAY \"copied\"\nDIVIDE 5 BY Z GIVING R.\n");
            Compile(dir, "SUBMOD", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. SUBMOD.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 Z PIC 9 VALUE 0.
                01 R PIC 9.
                PROCEDURE DIVISION.
                >>TURN EC-SIZE CHECKING ON
                    COPY "books/div.cpy".
                    GOBACK.
                """, backend);
            Compile(dir, "MAINMOD", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. MAINMOD.
                PROCEDURE DIVISION.
                    CALL "SUBMOD"
                    STOP RUN.
                """, backend);
            foreach (bool optimized in (bool[])[false, true])
            {
                var (exit, report) = Run(dir, "MAINMOD", optimized);
                Assert.Equal(1, exit);
                Assert.StartsWith("abnormal run-unit termination: EC-SIZE-ZERO-DIVIDE (fatal)", report[0], StringComparison.Ordinal);
                Assert.Equal(["   at books/div.cpy(2,1) in program SUBMOD", "   called from MAINMOD.cob(4,5) in program MAINMOD"], report[1..]);
            }

            File.Delete(Path.Combine(dir, "SUBMOD.pdb"));
            var (withoutExit, without) = Run(dir, "MAINMOD");
            Assert.Equal(1, withoutExit);
            Assert.Equal(["   in program SUBMOD", "   called from MAINMOD.cob(4,5) in program MAINMOD"], without[1..]);

            File.WriteAllText(Path.Combine(dir, "MAINMOD.pdb"), "not a PDB");
            var (damagedExit, damaged) = Run(dir, "MAINMOD");
            Assert.Equal(1, damagedExit);
            Assert.Single(damaged);

            File.Delete(Path.Combine(dir, "MAINMOD.pdb"));
            var (noneExit, none) = Run(dir, "MAINMOD");
            Assert.Equal(1, noneExit);
            Assert.Single(none);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>In code the CLR compiled for speed, the place of an instruction may be unrecorded. The report then says what is known, the element and
    /// the statement that executes the procedure, and never another statement's place.</summary>
    [Theory]
    [InlineData("csharp")]
    [InlineData("cecil")]
    [InlineData("srm")]
    public void OptimizedCode_NamesTheStatement_OrSaysNoMoreThanIsKnown(string backend)
    {
        string dir = ScratchDirectory.Create("placeo");
        try
        {
            Compile(dir, "OPT", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. OPT.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 TBL.
                   05 ITEM PIC 9 OCCURS 3 TIMES VALUE 7.
                01 N PIC 99 VALUE 11.
                PROCEDURE DIVISION.
                >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
                Q1.
                    PERFORM Q2
                    STOP RUN.
                Q2.
                    DISPLAY "in"
                    DISPLAY ITEM(N).
                """, backend);
            var (exit, report) = Run(dir, "OPT", optimized: true);
            Assert.Equal(1, exit);
            Assert.Contains(Assert.Single(report[1..]), (string[])
                ["   at OPT.cob(15,5) in program OPT", "   in program OPT, in a procedure executed by OPT.cob(11,5)"]);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The exception a .NET host receives carries the same report, and a STOP RUN's names no place.</summary>
    [Fact]
    public void Host_ReceivesThePlaceInTheException()
    {
        string dir = ScratchDirectory.Create("placeh");
        try
        {
            NonCobolElement.CompileCobol(dir, "HFATAL", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. HFATAL.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 BP PIC X(4) BASED.
                PROCEDURE DIVISION.
                    DISPLAY "in"
                    DISPLAY BP
                    GOBACK.
                END PROGRAM HFATAL.
                """, 2023);
            NonCobolElement.CompileCobol(dir, "HSTOP", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. HSTOP.
                PROCEDURE DIVISION.
                    STOP RUN.
                END PROGRAM HSTOP.
                """, 2023);
            NonCobolElement.CompileCSharp(dir, "HHOST", """
                using System;
                using WiseOwl.Cobol.Runtime;
                public static class P
                {
                    static void Do(Action call)
                    {
                        try { call(); }
                        catch (RunUnitEndedException e) { Console.WriteLine(e.ExitStatus + " " + string.Join("|", e.Message.ReplaceLineEndings("\n").Split('\n')[1..])); }
                    }
                    public static int Main() { Do(Cobol.HFATAL.HFATAL.Call); Do(Cobol.HSTOP.HSTOP.Call); return 0; }
                }
                """, "HFATAL", "HFATAL", "HSTOP");
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "HHOST.dll"), dir);
            Assert.Equal((0, "in\n1    at HFATAL.cob(8,5) in program HFATAL\n0", ""), (exit, stdout.ReplaceLineEndings("\n").TrimEnd(), stderr));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A recursion that used the whole stack lists a bounded number of its activations, and a normal end reports nothing.</summary>
    [Fact]
    public void Recursion_ListsABoundedNumberOfActivations()
    {
        string dir = ScratchDirectory.Create("placer");
        try
        {
            Compile(dir, "RECUR", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. RECUR RECURSIVE.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 DEPTH PIC 9(4) VALUE 0.
                01 Z PIC 9 VALUE 0.
                PROCEDURE DIVISION.
                >>TURN EC-SIZE CHECKING ON
                    ADD 1 TO DEPTH
                    IF DEPTH = 100
                        DIVIDE 1 BY Z GIVING Z
                    END-IF
                    CALL "RECUR"
                    GOBACK.
                """, "csharp");
            var (exit, report) = Run(dir, "RECUR");
            Assert.Equal(1, exit);
            Assert.Equal("   at RECUR.cob(11,9) in program RECUR", report[1]);
            Assert.Equal(20, report.Count(l => l == "   called from RECUR.cob(13,5) in program RECUR"));
            Assert.Equal("   and others", report[^1]);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
