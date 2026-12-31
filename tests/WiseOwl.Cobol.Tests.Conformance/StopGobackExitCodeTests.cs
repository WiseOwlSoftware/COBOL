// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The STOP RUN / GOBACK termination-STATUS phrase → process exit-code wiring (ISO §2023:14.9.42 STOP statement /
/// §2023:14.9.18 GOBACK statement). §2023:14.9.42.4 GR5 and §2023:14.9.18.4 GR10 pass the status VALUE to the operating system;
/// GR2/GR3 (STOP) and GR7/GR8 (main-program GOBACK) select an error-vs-normal termination indication. On .NET the
/// single observable is the process exit code (<see cref="Runtime.Control.RunUnit.ExitStatus"/> → <c>Environment.ExitCode</c>),
/// so this compiler's documented implementor mapping (Annex A required-behavior items 192/193; docs/CONFORMANCE.md
/// §2023:4.2.16) collapses both into ONE integer: the STATUS value when present, else ERROR ⇒ 1 / NORMAL ⇒ 0.
/// These facts assert the NUMERIC exit code (the manifest golden harness only checks <c>ExitCode == 0</c> as a bool,
/// so the value is unobservable there). The below-edition rejection of the phrase is covered by the version matrix
/// (stop-run-status-2002 / goback-status-2023 → COBOL0900).
/// </summary>
public sealed class StopGobackExitCodeTests
{
    private static string Prog(string pid, string proc) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {pid}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 WS-CODE PIC 9(3) VALUE 13.
        PROCEDURE DIVISION.
        MAIN.
            DISPLAY "ran".
            {proc}
        """;

    /// <summary>
    /// ⛔ A STATUS VALUE PAST THE HOST'S 32-BIT EXIT CODE IS CLAMPED, NEVER WRAPPED. The value
    /// must not reach <c>Environment.ExitCode</c> through a bare <c>(int)</c> of a <c>long</c> (itself a bare
    /// <c>(long)</c> of the integer landing), so <c>STOP RUN WITH ERROR STATUS 4294967296</c> (2^32) would exit 0 — the
    /// operating system would report a NORMAL termination for an ERROR phrase (§2023:14.9.42.4 GR2) because the value wrapped.
    /// docs/CONFORMANCE.md item 192 documents the range: the value saturates to [-2^31, 2^31 - 1], and a POSIX host
    /// then reports its low 8 bits (so 2^31 - 1 exits 255 there). The 9(20) arm is 2^64 + 3, which a 64-bit wrap
    /// would make 3.
    /// </summary>
    [Theory]
    [InlineData("STOP RUN WITH ERROR STATUS 4294967296.", int.MaxValue)]
    [InlineData("STOP RUN WITH ERROR STATUS WS-WIDE.", int.MaxValue)]
    [InlineData("STOP RUN WITH ERROR STATUS -4294967297.", int.MinValue)]
    [InlineData("GOBACK WITH ERROR STATUS 4294967296.", int.MaxValue)]
    public void StatusBeyondTheHostExitCode_IsClampedNeverWrapped(string proc, int clamped)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SGCLAMP.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-WIDE PIC 9(20) VALUE 18446744073709551619.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "ran".
                {proc}
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(source);
        Assert.True(stdout == "ran", detail);
        Assert.Equal(OperatingSystem.IsWindows() ? clamped : clamped & 0xFF, exit);
    }

    [Theory]
    // STOP RUN — §2023:14.9.42.4 GR5 (value passed) wins over the ERROR/NORMAL indication (GR2/GR3).
    [InlineData("STOP RUN WITH ERROR STATUS 42.", 42)]     // GR5: the value is passed
    [InlineData("STOP RUN WITH ERROR.", 1)]                // GR2: no value → the error indication
    [InlineData("STOP RUN WITH NORMAL STATUS 7.", 7)]      // GR5: the value wins over NORMAL
    [InlineData("STOP RUN WITH ERROR STATUS 0.", 0)]       // GR5: the value wins over ERROR too (DOC-A.1-192)
    [InlineData("STOP RUN WITH NORMAL.", 0)]               // GR3: normal indication, no value
    [InlineData("STOP RUN WITH ERROR STATUS WS-CODE.", 13)]// GR5: a data-item status value
    [InlineData("STOP RUN WITH NORMAL STATUS FUNCTION INTEGER(3.5).", 3)]   // GR5: identifier-1 is a function-identifier of an integer (§2023:15.2 GR5)
    [InlineData("STOP RUN.", 0)]                           // no status phrase — the default (regression lock)
    // main-program GOBACK — §2023:14.9.18.4 GR3 ("operates as if executing a STOP statement") / GR10 (value passed).
    [InlineData("GOBACK WITH ERROR STATUS 5.", 5)]
    [InlineData("GOBACK WITH NORMAL STATUS 0.", 0)]
    [InlineData("GOBACK WITH ERROR.", 1)]
    [InlineData("GOBACK WITH NORMAL STATUS FUNCTION INTEGER(4.5).", 4)]
    [InlineData("GOBACK.", 0)]                             // no status phrase — the default
    public void TerminationStatus_SetsProcessExitCode(string proc, int expectedExit)
    {
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(Prog("SGEXIT", proc));
        Assert.Equal("ran", stdout);
        Assert.Equal(expectedExit, exit);
    }

    /// <summary>The STOP statement's status rules as COBOL-2002 states them (§2002:14.8.38.3): GR2, ERROR indicates "an error termination of
    /// the run unit"; GR3, NORMAL "a normal termination"; GR4, neither phrase "a normal termination"; GR5, literal-1 or the contents of identifier-1
    /// "are passed to the operating system". The host's indication is the process exit code, and the mapping is the implementor's
    /// (docs/CONFORMANCE.md 2002-DOC-B.1-156, 2002-DOC-B.1-157): the value passed when there is one, else 1 for ERROR and 0 for a normal termination. COBOL-2014 states the same four rules at §2014:14.9.38.3 GR2 to GR5
    /// (docs/CONFORMANCE.md 2014-DOC-A.1-173).</summary>
    [Theory]
    [InlineData(2002, "STOP RUN WITH ERROR.", 1)]                             // GR2
    [InlineData(2002, "STOP RUN WITH NORMAL.", 0)]                            // GR3
    [InlineData(2002, "STOP RUN.", 0)]                                        // GR4
    [InlineData(2002, "STOP RUN WITH ERROR STATUS 42.", 42)]                  // GR5: literal-1
    [InlineData(2002, "STOP RUN WITH NORMAL STATUS 7.", 7)]
    [InlineData(2002, "STOP RUN WITH ERROR STATUS WS-CODE.", 13)]             // GR5: the contents of identifier-1
    [InlineData(2002, "STOP RUN WITH NORMAL STATUS FUNCTION INTEGER(3.5).", 3)]   // GR5: identifier-1 is an integer function (§2002:15.1 GR5)
    [InlineData(2014, "STOP RUN WITH ERROR.", 1)]                             // GR2
    [InlineData(2014, "STOP RUN WITH NORMAL.", 0)]                            // GR3
    [InlineData(2014, "STOP RUN.", 0)]                                        // GR4
    [InlineData(2014, "STOP RUN WITH ERROR STATUS 42.", 42)]                  // GR5: literal-1
    [InlineData(2014, "STOP RUN WITH NORMAL STATUS 7.", 7)]
    [InlineData(2014, "STOP RUN WITH ERROR STATUS WS-CODE.", 13)]             // GR5: the contents of identifier-1
    [InlineData(2014, "STOP RUN WITH NORMAL STATUS FUNCTION INTEGER(3.5).", 3)]   // GR5: identifier-1 is an integer function (§2014:15.2 GR5)
    public void TheStopStatement_IndicatesTheTerminationToTheOperatingSystem(int edition, string proc, int expectedExit)
    {
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(Prog("SGSTOP", proc));
        Assert.True(stdout == "ran", detail);
        Assert.Equal(expectedExit, exit);
    }

    /// <summary>§2002:14.8.38.3 GR4 leaves room for an error termination "indicated by an implementor-defined mechanism". The one provided is records lost at the end of
    /// the run unit (docs/CONFORMANCE.md 2002-DOC-B.1-157, DOC-A.1-193; <see cref="SequentialWriteBoundaryTests"/>): after a size error a STOP RUN with neither phrase is still a normal termination. A value the program
    /// left in the extension's RETURN-CODE register is the status of a normal termination, not an indication of error (DOC-A.1-193). §2014:14.9.38.3 GR4 has the same words (docs/CONFORMANCE.md 2014-DOC-A.1-174).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void NoMechanism_IndicatesErrorTermination_ForAStopWithNeitherPhrase(int edition)
    {
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(
            Prog("SGNOMECH", "ADD 990 TO WS-CODE ON SIZE ERROR DISPLAY \"SIZE ERROR\" END-ADD. STOP RUN."));
        Assert.True(stdout == "ran\nSIZE ERROR", detail + stdout);
        Assert.Equal(0, exit);

        (exit, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(Prog("SGREGISTER", "MOVE 5 TO RETURN-CODE. STOP RUN."));
        Assert.True(stdout == "ran", detail);
        Assert.Equal(5, exit);
    }

    /// <summary>The operands §2002:14.8.38.2 SR2 and SR3 admit beside an integer ("a data item with usage display or usage national"; a literal that is not
    /// numeric), and a value past the host's range, by the mapping 2002-DOC-B.1-156 shares with DOC-A.1-192: the digit characters are the value, a
    /// position that is no digit adds none, and the value is clamped. COBOL-2014 admits the same operands (§2014:14.9.38.2 SR2, SR3)
    /// and leaves the same constraints to the implementor (§2014:14.9.38.3 GR5).</summary>
    [Theory]
    [InlineData(2002, "STATUS \"007\"", 7, 7)]
    [InlineData(2002, "STATUS \"ABEND\"", 0, 0)]
    [InlineData(2002, "STATUS WS-DISPLAY", 7, 7)]
    [InlineData(2002, "STATUS WS-NAT", 12, 12)]
    [InlineData(2002, "STATUS 4294967296", int.MaxValue, 255)]
    [InlineData(2014, "STATUS \"007\"", 7, 7)]
    [InlineData(2014, "STATUS \"ABEND\"", 0, 0)]
    [InlineData(2014, "STATUS WS-DISPLAY", 7, 7)]
    [InlineData(2014, "STATUS WS-NAT", 12, 12)]
    [InlineData(2014, "STATUS 4294967296", int.MaxValue, 255)]
    public void TheStatusOperand_IsMappedToTheExitCode(int edition, string status, int windowsExit, int posixExit)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SGOPER.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-DISPLAY PIC X(3) VALUE "007".
            01 WS-NAT PIC N(3) VALUE N"012".
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "ran".
                STOP RUN WITH ERROR {status}.
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source);
        Assert.True(stdout == "ran", detail);
        Assert.Equal(OperatingSystem.IsWindows() ? windowsExit : posixExit, exit);
    }

    /// <summary>The status operand is an identifier (§2023:14.9.42.3 SR2, §2023:14.9.18.3 SR6, §2002:14.8.38.2 SR2, §2014:14.9.38.2 SR2), and a
    /// function-identifier and an inline method invocation are identifiers (§2023:8.4.3.1.2 Formats 1 and 4), written with the word FUNCTION or, where
    /// the REPOSITORY paragraph names the function, without it: the value of the temporary data item is what GR5 passes.</summary>
    [Theory]
    [InlineData(2002, "STOP RUN WITH ERROR STATUS FUNCTION SGFX.", 7)]
    [InlineData(2002, "STOP RUN WITH ERROR STATUS SGFX.", 7)]
    [InlineData(2002, "STOP RUN WITH ERROR STATUS FUNCTION INTEGER(9.5).", 9)]
    [InlineData(2002, "STOP RUN WITH ERROR STATUS SGCC :: \"STCODE\".", 11)]
    [InlineData(2014, "STOP RUN WITH NORMAL STATUS FUNCTION SGFX.", 7)]
    [InlineData(2014, "STOP RUN WITH ERROR STATUS SGCC :: \"STCODE\".", 11)]
    [InlineData(2023, "STOP RUN WITH ERROR STATUS FUNCTION SGFX.", 7)]
    [InlineData(2023, "STOP RUN WITH ERROR STATUS FUNCTION UPPER-CASE(\"08\").", 8)]
    [InlineData(2023, "GOBACK WITH ERROR STATUS FUNCTION SGFX.", 7)]
    [InlineData(2023, "GOBACK WITH ERROR STATUS FUNCTION INTEGER(9.5).", 9)]
    [InlineData(2023, "GOBACK WITH ERROR STATUS SGCC :: \"STCODE\".", 11)]
    public void AStatusOperandThatIsAFunctionOrAMethodInvocation_PassesItsValue(int edition, string statement, int expectedExit)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            FUNCTION-ID. SGFX.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R PIC X(2).
            PROCEDURE DIVISION RETURNING R.
            MAIN-F.
                MOVE "07" TO R
                GOBACK.
            END FUNCTION SGFX.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SGFN.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SGCC
                FUNCTION SGFX.
            PROCEDURE DIVISION.
            MAIN-P.
                DISPLAY "ran".
                {statement}
            END PROGRAM SGFN.
            IDENTIFICATION DIVISION.
            CLASS-ID. SGCC INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            IDENTIFICATION DIVISION.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. STCODE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R PIC 9(2).
            PROCEDURE DIVISION RETURNING R.
            MAIN-M.
                MOVE 11 TO R.
            END METHOD STCODE.
            END FACTORY.
            END CLASS SGCC.
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source);
        Assert.True(stdout == "ran", detail);
        Assert.Equal(expectedExit, exit);
    }

    /// <summary>⛔ EVERY CATEGORY OF DATA ITEM §2023:14.9.42.3 SR2 ADMITS IS A STATUS, a boolean item among them: "an integer
    /// data item or a data item with usage display or usage national" (§2002:14.8.38.2 SR2, §2014:14.9.38.2 SR2 and, for GOBACK,
    /// §2023:14.9.18.3 SR6 say the same) names no category but the first. The contents are passed to the operating system
    /// (§2002:14.8.38.3 GR5, §2014:14.9.38.3 GR5, §2023:14.9.42.4 GR5, §2023:14.9.18.4 GR10), and by docs/CONFORMANCE.md DOC-A.1-192 (2) a non-numeric
    /// item is the unsigned integer its digit characters spell: the boolean characters 0111 exit 111, 0000 exits 0. The exit code is
    /// the assertion: a program that dies after its DISPLAY prints the same line.</summary>
    [Theory]
    [MemberData(nameof(CategoryStatusRows))]
    public void AStatusItemOfAnyCategory_IsMappedToTheExitCode(int edition, string statement, int expectedExit)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SGCAT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 B-DISP PIC 1(4) VALUE B"0111".
            01 B-ZERO PIC 1(4) VALUE B"0000".
            01 B-NAT PIC 1(4) USAGE NATIONAL VALUE B"0011".
            01 B-BASE PIC X(3) VALUE "101".
            01 B-VIEW REDEFINES B-BASE PIC 1(3).
            01 G-BOOL.
               05 G-B PIC 1(2) VALUE B"10".
            01 T-BOOL.
               05 T-B PIC 1(3) OCCURS 2 TIMES.
            01 A-ALPHA PIC A(3) VALUE "ABC".
            01 A-EDIT PIC X/X.
            01 I PIC 9 VALUE 2.
            PROCEDURE DIVISION.
            MAIN.
                MOVE B"001" TO T-B (1).
                MOVE B"011" TO T-B (2).
                MOVE "42" TO A-EDIT.
                DISPLAY "ran".
                {statement}
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source);
        Assert.True(stdout == "ran", detail);
        Assert.Equal(expectedExit, exit);
    }

    public static IEnumerable<object[]> CategoryStatusRows()
    {
        (string Item, int Exit)[] items =
        [
            ("B-DISP", 111), ("B-ZERO", 0), ("B-NAT", 11), ("B-VIEW", 101), ("B-DISP (2:2)", 11), ("G-BOOL", 10), ("T-B (I)", 11),
            ("A-ALPHA", 0), ("A-EDIT", 42),
        ];
        foreach (int edition in new[] { 2002, 2014, 2023 })
            foreach (var (item, exit) in items)
                yield return [edition, $"STOP RUN WITH NORMAL STATUS {item}.", exit];
        foreach (var (item, exit) in items) yield return [2023, $"GOBACK WITH ERROR STATUS {item}.", exit];
    }

    /// <summary>
    /// ⛔ <c>GOBACK RETURNING x</c> WITH NO HEADER RETURNING ITEM IS THE MAIN PROGRAM'S EXIT STATUS, AND A STATUS PHRASE
    /// IS NEVER DROPPED.
    /// <para>The accepted extension (<c>goback-returning</c>, GnuCOBOL / Micro Focus) moves the operand to the header's
    /// RETURNING item (§2023:14.9.18.4 GR2 — "If a RETURNING phrase is specified in the procedure division header …");
    /// with none, the old emit compiled clean and died at run time with NotImplementedCobolFeatureException. The
    /// vendor meaning in a main program (GR3: it "operates as if executing a STOP statement, with a status phrase, if
    /// any") is the exit status, the same value GR10 passes for identifier-2 — so the operand exits through the
    /// status path, DOC-A.1-192's mapping. A written status phrase is the standard's own and wins over the
    /// extension's operand.</para>
    /// <para>The RAISING arms are the sibling: <c>GOBACK RAISING … WITH ERROR STATUS 3</c> builds its bound node
    /// WITH the phrase (§2023:14.9.18.2's choice indicators allow both), so it does not exit 0; GR3 ignores
    /// RAISING in a main program but GR10 still hands the status over.</para></summary>
    [Theory]
    [InlineData("GOBACK RETURNING WS-CODE.", 13)]                                  // the extension: operand ⇒ exit status
    [InlineData("GOBACK RETURNING WS-CODE WITH NORMAL STATUS 2.", 2)]              // the written phrase wins
    [InlineData("GOBACK RETURNING WS-CODE RAISING EXCEPTION EC-STORAGE-NOT-AVAIL.", 13)]   // GR3: RAISING ignored, operand kept
    [InlineData("GOBACK RAISING EXCEPTION EC-STORAGE-NOT-AVAIL WITH ERROR STATUS 3.", 3)]  // GR3 + GR10: the status survives RAISING
    [InlineData("GOBACK RAISING EXCEPTION EC-STORAGE-NOT-AVAIL WITH ERROR.", 1)]           // GR7: no value ⇒ the error indication
    public void GobackReturningWithoutAHeaderItem_AndStatusBesideRaising_SetProcessExitCode(string proc, int expectedExit)
    {
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(Prog("PB4335EXIT", proc));
        Assert.True(stdout == "ran", detail);
        Assert.Equal(expectedExit, exit);
    }

    /// <summary>⛔ THE RETURNING OPERAND IS A MOVE SENDER, NOT A STATUS-PHRASE OPERAND. The operand of
    /// the extension is screened as the sender of the move that §2023:14.9.18.4 GR2 would make into a header RETURNING
    /// item (§2023:14.9.25.3 SR1 admits every class but index, message-tag, object and pointer), so a scaled COMP-3 and a
    /// COMP-2 item are accepted — they were refused under §2023:14.9.18.3 SR6, a phrase the program did not write — and
    /// GR5's truncation toward zero (docs/CONFORMANCE.md item 192) gives the exit status: 7.5 exits 7.</summary>
    [Theory]
    [InlineData("01 SCALED PIC S9(3)V99 COMP-3 VALUE 7.5.")]
    [InlineData("01 SCALED COMP-2 VALUE 7.5.")]
    public void GobackReturningAScaledOperandWithoutAHeaderItem_ExitsWithItsTruncatedValue(string item)
    {
        string src = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4361EXIT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            {item}
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "ran".
                GOBACK RETURNING SCALED.
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(src);
        Assert.True(stdout == "ran", detail);
        Assert.Equal(7, exit);
    }

    /// <summary>A CALLED PROGRAM'S <c>GOBACK RETURNING x</c> WITH NO HEADER ITEM IS THE CALLER'S RETURN-CODE. §2023:14.9.18.4 GR2's activation
    /// result exists only for a header RETURNING phrase; without one the extension's value is the special register's (docs/conformance/3.2,
    /// goback-returning and return-code), which the activator reads after the CALL and which its own STOP RUN, naming no status, returns.</summary>
    [Fact]
    public void CalledGobackReturningWithoutAHeaderItem_IsTheActivatorsReturnCode()
    {
        const string src = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4335CALLER.
            PROCEDURE DIVISION.
            MAIN.
                CALL "PB4335CALLEE".
                DISPLAY "back".
                STOP RUN.
            END PROGRAM PB4335CALLER.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4335CALLEE.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 CODE-X PIC 9 VALUE 4.
            PROCEDURE DIVISION.
            P.
                GOBACK RETURNING CODE-X.
            END PROGRAM PB4335CALLEE.
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(src);
        Assert.True(stdout == "back", detail);
        Assert.Equal(4, exit);
    }

    /// <summary><c>EXIT PROGRAM RETURNING x</c> returns where GOBACK's phrase does (docs/conformance/3.2, exit-program-returning): the header's RETURNING item has the value, which the
    /// caller's RETURNING item receives, and RETURN-CODE is then no part of it, so the run unit exits 0; without that item it is the caller's RETURN-CODE and exit code.</summary>
    [Theory]
    [InlineData(" RETURNING R", " RETURNING W", "7", 0)]
    [InlineData("", "", "0", 7)]
    public void CalledExitProgramReturning_ReturnsWhereGobackReturningDoes(string header, string call, string shown, int expectedExit)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. EPRCALLER.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 W PIC 9 VALUE 0.
            PROCEDURE DIVISION.
            MAIN.
                CALL "EPRCALLEE"{call}.
                DISPLAY W.
                STOP RUN.
            END PROGRAM EPRCALLER.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. EPRCALLEE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R PIC 9.
            PROCEDURE DIVISION{header}.
            P.
                EXIT PROGRAM RETURNING 7.
            END PROGRAM EPRCALLEE.
            """;
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            var (exit, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source);
            Assert.True(stdout == shown, detail);
            Assert.Equal(expectedExit, exit);
        }
    }

    /// <summary>THE EXIT CODE OF THE VENDOR FORMS (docs/conformance/3.2, return-code and stop-run-value), one mapping with the STATUS phrase's (DOC-A.1-192): RETURN-CODE is what a STOP RUN
    /// with no value of its own returns, a STATUS, ERROR or NORMAL phrase and a STOP RUN with a value win over it, and a value is truncated toward zero.</summary>
    [Theory]
    [MemberData(nameof(VendorExitForms))]
    public void AVendorExitForm_SetsTheProcessExitCode(int edition, string proc, int expectedExit)
    {
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(Prog("VENDOREXIT", proc));
        Assert.True(stdout == "ran", detail);
        Assert.Equal(expectedExit, exit);
    }

    /// <summary>The forms every edition accepts at each, and those with a status phrase or a GOBACK from the edition that has the phrase or the statement.</summary>
    public static IEnumerable<object[]> VendorExitForms()
    {
        foreach (int edition in new[] { 85, 2002, 2014, 2023 })
            foreach (var (proc, exit) in new (string, int)[]
            {
                ("STOP RUN 4.", 4), ("STOP RUN WS-CODE.", 13), ("STOP RUN RETURNING 5.", 5), ("STOP RUN GIVING WS-CODE.", 13), ("STOP RUN 7.9.", 7),
                ("EXIT PROGRAM RETURNING WS-CODE. STOP RUN.", 13), ("EXIT PROGRAM GIVING 7.9.", 7),
                ("MOVE 8 TO RETURN-CODE. STOP RUN.", 8), ("MOVE 8 TO RETURN-CODE.", 8), ("MOVE 8 TO RETURN-CODE. STOP RUN 0.", 0),
                ("MOVE 8 TO RETURN-CODE. MOVE 0 TO RETURN-CODE. STOP RUN.", 0), ("STOP RUN RETURNING RETURN-CODE.", 0),
                ("MOVE WS-CODE TO RETURN-CODE. ADD 2 TO RETURN-CODE. STOP RUN.", 15),
            })
                yield return [edition, proc, exit];
        foreach (int edition in new[] { 2002, 2014, 2023 })
            foreach (var (proc, exit) in new (string, int)[]
            {
                ("MOVE 8 TO RETURN-CODE. GOBACK.", 8), ("GOBACK RETURNING 6.", 6), ("GOBACK GIVING WS-CODE.", 13), ("GOBACK RETURNING RETURN-CODE.", 0),
                ("MOVE 8 TO RETURN-CODE. STOP RUN WITH ERROR STATUS 3.", 3), ("MOVE 8 TO RETURN-CODE. STOP RUN WITH NORMAL.", 0),
                ("MOVE 8 TO RETURN-CODE. STOP RUN WITH ERROR.", 1),
            })
                yield return [edition, proc, exit];
    }

    /// <summary>A CALL WITH RETURNING HAS ITS RESULT IN THAT ITEM and leaves the activator's RETURN-CODE as it was, and so does a function's reference: neither of
    /// them is what the register reports (docs/conformance/3.2, return-code).</summary>
    [Fact]
    public void AnActivationWithAResultOfItsOwn_LeavesTheActivatorsReturnCode()
    {
        const string src = """
            IDENTIFICATION DIVISION.
            FUNCTION-ID. RCKEEPF.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R PIC 9.
            PROCEDURE DIVISION RETURNING R.
                MOVE 5 TO RETURN-CODE.
                MOVE 2 TO R.
                GOBACK.
            END FUNCTION RCKEEPF.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RCKEEPA.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                FUNCTION RCKEEPF.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 X PIC 9.
            PROCEDURE DIVISION.
                MOVE 9 TO RETURN-CODE.
                CALL "RCKEEPB" RETURNING X.
                COMPUTE X = X + FUNCTION RCKEEPF.
                DISPLAY X.
                STOP RUN.
            END PROGRAM RCKEEPA.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RCKEEPB.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R PIC 9.
            PROCEDURE DIVISION RETURNING R.
                MOVE 4 TO RETURN-CODE.
                MOVE 3 TO R.
                GOBACK.
            END PROGRAM RCKEEPB.
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(src);
        Assert.True(stdout == "5", detail + stdout);
        Assert.Equal(9, exit);
    }

    /// <summary>
    /// ⛔ THE NON-NUMERIC STATUS OPERAND — LEGAL COBOL THIS COMPILER ACCEPTS.
    /// <para>§2023:14.9.42.2 writes the operand <c>{identifier-1 | literal-1}</c>, not
    /// <c>arithmetic-expression-1</c>, so §2023:8.8.1.1 never governs the position — binding both arms
    /// through <c>ArithmeticExpressionBinder.BindExpr</c> would reject <c>STATUS "ABEND"</c> AND
    /// <c>STATUS WS-DISPLAY</c> (PIC X(3)) with COBOL0844 citing §2023:8.8.1.1, while §2023:14.9.42.3 SR2
    /// explicitly admits "a data item with usage display or usage national" and SR3's conditional ("If literal-1
    /// IS numeric …") presupposes the non-numeric literal. The rejection would quote a rule the programmer had not
    /// broken — the COBOL1628 shape.</para>
    /// <para>The VALUES are docs/CONFORMANCE.md item 192's published GR5 determination, implemented rather than
    /// invented: "the integer value of literal-1 / identifier-1 (truncated toward zero) becomes the exit code; a
    /// non-integer display/national operand is interpreted numerically" — i.e. <c>NumericText.FromAlphanumeric</c>,
    /// where a non-digit position contributes no digit. ⚠ "ABEND" therefore maps to 0, which is
    /// INDISTINGUISHABLE from NORMAL termination; that is the published mapping, and whether to refine it (an
    /// ERROR status with a non-numeric literal yielding 1) is an owner question, not a
    /// silent choice made here.</para>
    /// </summary>
    [Theory]
    [InlineData("STOP RUN WITH ERROR STATUS \"007\".", 7)]        // SR3's conditional: a non-numeric literal-1
    [InlineData("STOP RUN WITH ERROR STATUS \"ABEND\".", 0)]      // GR5 + item 192: no digit position → 0
    [InlineData("STOP RUN WITH ERROR STATUS WS-DISPLAY.", 7)]     // SR2: "usage display"
    [InlineData("STOP RUN WITH NORMAL STATUS WS-NAT.", 12)]       // SR2: "usage national"
    [InlineData("STOP RUN WITH ERROR STATUS WS-PACKED.", 9)]      // SR2's first alternative: an INTEGER data item, any usage
    [InlineData("GOBACK WITH ERROR STATUS \"007\".", 7)]          // §2023:14.9.18.3 SR6/SR7 — the shared phrase, the other verb
    [InlineData("GOBACK WITH ERROR STATUS WS-DISPLAY.", 7)]
    public void NonNumericStatusOperand_IsLegalAndInterpretedNumerically(string proc, int expectedExit)
    {
        const string src = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB169EXIT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-DISPLAY PIC X(3) VALUE "007".
            01 WS-NAT     PIC N(3) VALUE N"012".
            01 WS-PACKED  PIC 9(3) COMP-3 VALUE 9.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "ran".
                @PROC@
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(src.Replace("@PROC@", proc));
        Assert.Equal("ran", stdout);
        Assert.Equal(expectedExit, exit);
    }

    /// <summary>The manual's exit-status examples (<c>tests/doc-facts/manual-exit-examples.json</c>): the program tail, the
    /// span the run-units page prints, and the exit the program must have.</summary>
    public static IEnumerable<object[]> ManualExitExamples() =>
        DocFacts.Load("manual-exit-examples.json").GetProperty("examples").EnumerateArray()
            .Select(e => new object[] { e.GetProperty("proc").GetString()!, e.GetProperty("pageSpan").GetString()!, e.GetProperty("exit").GetInt32() });

    /// <summary>Each exit status the run-units page of the user manual states for a statement is the one the program ends with. The page's
    /// side, that it prints the statement with that number, is <c>scripts/docchecks/manual.py</c> (<c>exit_example_findings</c>).</summary>
    [Theory]
    [MemberData(nameof(ManualExitExamples))]
    public void TheManualsExitStatusExamples_AreWhatTheProgramExitsWith(string proc, string pageSpan, int expectedExit)
    {
        // The program of TerminationStatus_SetsProcessExitCode, so a statement both name is compiled once.
        var (exit, stdout, _) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(Prog("SGEXIT", proc));
        Assert.Equal("ran", stdout);
        Assert.True(expectedExit == exit, $"{pageSpan}: the program ends with {exit}");
    }

    /// <summary>
    /// ⛔ EVERY <c>literal-1</c> FORM THE GENERAL FORMAT ADMITS, RENDERED — NOT REJECTED.
    /// <para>The STATUS literal goes through the ONE §2023:8.3.3 literal→operand mapping, and every one of the six shapes
    /// that mapping produces is rendered; screening only two would let the rest reach the emitter as a
    /// <c>NotImplemented.Value&lt;long&gt;</c>, so <c>STATUS SPACE</c>, <c>STATUS ALL "5"</c>,
    /// <c>STATUS B"01"</c> and <c>STATUS B"1" &amp; B"0"</c> would each compile CLEAN and die at RUN TIME.</para>
    /// <para><b>They are conforming source, so the remedy is a rendering.</b> §2023:8.3.3.6.3 SR1 admits a figurative
    /// constant "whenever 'literal' appears in a format", narrowed only (a) where "the literal is restricted to a
    /// numeric literal" — and §2023:14.9.42.3 SR3's conditional "If literal-1 IS numeric" is the proof that it is not —
    /// and (b) where a syntax rule prohibits it, which none of SR2/SR3/SR4 does. §2023:8.3.3.6.4 GR3 NOTE 2 names the
    /// STOP statement BY NAME and gives the figurative a length of ONE character there (GR3 b); GR3 c gives
    /// <c>ALL literal-1</c> the length of literal-1. Those characters then take docs/CONFORMANCE.md item 192's
    /// published GR5 mapping — <c>NumericText.FromAlphanumeric</c>, a non-digit position contributing no digit — the
    /// SAME decode <c>STATUS "ABEND"</c> already used. Adding a sixth COBOL1704 arm instead would reject
    /// legal source, one literal form later.</para>
    /// <para>Every expected value below is DERIVED from that published determination before the run: a bare
    /// figurative is one character and none of SPACE / HIGH-VALUE / LOW-VALUE / QUOTE is a digit, so all four
    /// exit 0; <c>ALL "07"</c> is the two characters "07" ⇒ 7; <c>B"01"</c> is the two boolean characters '0','1'
    /// ⇒ 1; the concatenation <c>B"1" &amp; B"0"</c> folds to "10" ⇒ 10 (§2023:8.8.3.3 GR3); <c>X"3037"</c> is the
    /// alphanumeric literal "07" ⇒ 7 (§2023:8.3.3.2 Format 2).</para>
    /// </summary>
    [Theory]
    [InlineData("STOP RUN WITH ERROR STATUS SPACE.", 0)]            // GR3 b: one character, not a digit
    [InlineData("STOP RUN WITH ERROR STATUS HIGH-VALUE.", 0)]
    [InlineData("STOP RUN WITH ERROR STATUS LOW-VALUE.", 0)]
    [InlineData("STOP RUN WITH ERROR STATUS QUOTE.", 0)]
    [InlineData("STOP RUN WITH ERROR STATUS ZERO.", 0)]             // GR4: the character '0'
    [InlineData("STOP RUN WITH ERROR STATUS ALL ZEROS.", 0)]        // the grammar's own ALL ZERO alternative
    [InlineData("STOP RUN WITH ERROR STATUS ALL \"5\".", 5)]        // GR3 c: the length of literal-1
    [InlineData("STOP RUN WITH ERROR STATUS ALL \"07\".", 7)]
    [InlineData("STOP RUN WITH ERROR STATUS B\"01\".", 1)]          // §2023:8.3.3.4 — a boolean literal's characters
    [InlineData("STOP RUN WITH ERROR STATUS B\"1\" & B\"0\".", 10)] // §2023:8.8.3.3 GR3 — the folded equivalent literal
    [InlineData("STOP RUN WITH ERROR STATUS X\"3037\".", 7)]        // §2023:8.3.3.2 Format 2 — an alphanumeric literal
    [InlineData("GOBACK WITH ERROR STATUS ALL \"5\".", 5)]          // the shared phrase, the other verb
    [InlineData("GOBACK WITH ERROR STATUS SPACE.", 0)]
    public void FigurativeAllAndBooleanStatusLiterals_RenderUnderTheGR5Mapping(string proc, int expectedExit)
    {
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(Prog("PB216LIT", proc));
        Assert.Equal("ran", stdout);
        Assert.Equal(expectedExit, exit);
    }

    /// <summary>
    /// ⛔ THE SR2 IDENTIFIER ALTERNATIVE, THROUGH THE ONE OPERAND-CATEGORY READER. The screen
    /// opened <c>if (p is RefModPlace || p.Item.IsGroup) return false;</c> — <c>Pic</c> guarded by
    /// <c>IsGroup</c>, the exact spelling <c>DataItem.OperandPic</c>'s own doc comment forbids by name — and so
    /// rejected two shapes SR2 admits, with a diagnostic quoting the rule the operand SATISFIES.
    /// <list type="bullet">
    ///   <item>A REFERENCE-MODIFIED display/national operand: §2023:8.4.3.3.3 SR5 permits reference modification
    ///   wherever such an identifier is permitted, and §2023:8.4.3.3.4 GR6 gives the unique data item "the same class,
    ///   category, and usage as that defined for identifier-1" — the three lettered exceptions rewrite class and
    ///   category only, never USAGE. So SR2's second alternative admits the slice.</item>
    ///   <item>A GROUP-USAGE NATIONAL group: §2023:13.18.29.3 SR3 implies USAGE NATIONAL for the subject and
    ///   §2023:13.18.29.4 GR2 b makes it "treated as though it were an elementary data item of usage national … with
    ///   PICTURE N(m)".</item>
    ///   <item>An ALPHANUMERIC group, and a slice of one: §2023:8.5.2.1 — "An alphanumeric group item
    ///   is treated as though it had a usage of display" — so it IS a data item with usage display and SR2's
    ///   second alternative names it. The screen does not ask <c>DataItem.OperandPic</c>, which is null for such a
    ///   group (reading that null as "no usage at all" would reject it), so no row of the NEGATIVE theory below may
    ///   assert that rejection (<c>feedback_green_test_can_hold_a_gap_open</c>). The usage answer comes
    ///   from <c>ItemCategory.UsageOf</c>, the ONE §2023:8.5.2.1 reader.</item>
    /// </list>
    /// Measured on this tree before each fix: every row drew COBOL1704. The reader settles all group kinds
    /// with no hand-list — the BIT group stays rejected, and so do the two group kinds §2023:3.11 excludes from
    /// "alphanumeric group item", which is what the negative half below asserts.</summary>
    [Theory]
    [InlineData("STOP RUN WITH ERROR STATUS WS-DISPLAY(2:2).", 7)]   // "007"(2:2) = "07"
    [InlineData("STOP RUN WITH ERROR STATUS WS-DISPLAY(1:3).", 7)]
    // GR2 redefines a usage-DISPLAY numeric subject as alphanumeric OF THE SAME SIZE for the purposes of the
    // slice, so PIC 9(4) VALUE 1234 has the four character positions '1','2','3','4' and (2:2) is "23" — GR6 c
    // then makes the result category alphanumeric, which SR2's *usage* alternative admits (usage display is
    // preserved by GR6). ⚠ This row was first written as 34, i.e. the slice (3:2); the ordinal is one-based from
    // the LEFTMOST position, and the test caught the arithmetic before the expectation was believed.
    [InlineData("STOP RUN WITH ERROR STATUS WS-NUM9(2:2).", 23)]
    [InlineData("STOP RUN WITH ERROR STATUS WS-NATGRP.", 12)]        // §2023:13.18.29.4 GR2 b
    [InlineData("GOBACK WITH ERROR STATUS WS-DISPLAY(2:2).", 7)]
    // §2023:8.5.2.1's group arm — the whole group images "41", and BOTH verbs take it: §2023:14.9.42.3 SR2
    // and §2023:14.9.18.3 SR6 are the same rule word for word, and they shared the one screen that rejected it.
    [InlineData("STOP RUN WITH ERROR STATUS WS-ANGRP.", 41)]
    [InlineData("GOBACK WITH ERROR STATUS WS-ANGRP.", 41)]
    // A SLICE of an alphanumeric group: §2023:8.4.3.3.3 SR5 permits reference modification of a class-alphanumeric
    // identifier and §2023:8.4.3.3.4 GR6 keeps identifier-1's usage, which §2023:8.5.2.1 has just settled as display.
    [InlineData("STOP RUN WITH ERROR STATUS WS-ANGRP(1:1).", 4)]
    public void RefModAndGroupStatusOperands_AreAdmittedBySR2(string proc, int expectedExit)
    {
        const string src = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB217EXIT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-DISPLAY PIC X(3) VALUE "007".
            01 WS-NUM9    PIC 9(4) VALUE 1234.
            01 WS-NATGRP GROUP-USAGE IS NATIONAL.
               05 WS-NG-A PIC N(3) VALUE N"012".
            01 WS-ANGRP.
               05 WS-AG-A PIC X VALUE "4".
               05 WS-AG-B PIC X VALUE "1".
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "ran".
                @PROC@
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(src.Replace("@PROC@", proc));
        Assert.Equal("ran", stdout);
        Assert.Equal(expectedExit, exit);
    }

    /// <summary>The position's OWN syntax rules, which nothing enforced while §2023:8.8.1.1 was standing in for them:
    /// SR4/SR8 (no zero-length literal), SR3/SR7 (a numeric literal-1 shall be an integer), SR2/SR6 (identifier-1
    /// shall be an integer item or a display/national item — which a BIT group is not, and which §2023:8.5.2.1 gives
    /// an ALPHANUMERIC group, so that shape moved to the positive theory above), and §2023:13.18.38.3 SR7
    /// (the STATUS phrase is not one of the five contexts admitting an index-name). Each compiled CLEAN on
    /// b13602d6 — the screen that WAS there rejected the legal shapes and admitted the illegal ones, in both
    /// directions at once. (The corpus fixtures pin the same rules at every edition; these assert the MESSAGE
    /// names the rule broken, which a reject-only fixture cannot.)</summary>
    [Theory]
    [InlineData("STOP RUN WITH ERROR STATUS \"\".", "COBOL1704", "§2023:14.9.42.3 SR4")]
    [InlineData("STOP RUN WITH ERROR STATUS 1.5.", "COBOL1704", "§2023:14.9.42.3 SR3")]
    [InlineData("STOP RUN WITH ERROR STATUS WS-IX.", "COBOL1637", "§2023:13.18.38.3 r7")]
    [InlineData("GOBACK WITH ERROR STATUS \"\".", "COBOL1704", "§2023:14.9.18.3 SR8")]
    // ⛔ THE SCREEN IS KEYED ON THE BOUND SHAPE, NOT ON THE PARSE ARM. §2023:13.10.4 GR1 makes a
    // constant-name's effect "as if literal-1 … were written where constant-name-1 is written", so SR3 governs a
    // constant-name status operand — which arrives on the dataReference arm and, while SR3 lived inside the
    // literal arm, skipped the rule entirely: measured, `STATUS WS-K` with `01 WS-K CONSTANT AS 1.5` compiled
    // clean and exited 1.
    [InlineData("STOP RUN WITH ERROR STATUS WS-K.", "COBOL1704", "§2023:14.9.42.3 SR3 via §2023:13.10.4 GR1")]
    // NULL is not literal-1 (§2023:8.3.3.6.2 lists no NULL figurative format); it is an IDENTIFIER (§2023:8.4.3.1.2 Format 8),
    // so it fills the identifier-1 slot, and the rule it breaks FIRST is the one deciding whether it may be written
    // there at all: §2023:8.4.3.10.3 SR1 confines it to INITIALIZE/SET, a prototype argument or a pointer-or-object-
    // reference relation condition. §2023:14.9.42.3 SR2's category test cannot even be asked — NULL references a
    // data-pointer item only through an associated data item (§2023:8.4.3.10.4 GR1), and a STATUS phrase associates
    // none. So it draws the ONE §2023:8.4.3.10.3 SR1 code, not the position's own 1704.
    [InlineData("STOP RUN WITH ERROR STATUS NULL.", "COBOL2576", "§2023:8.4.3.10.3 SR1")]
    // A BIT group is neither an integer data item nor a display/national one — the arm the ONE §2023:8.5.2.1 usage
    // reader keeps rejecting (usage bit) while it admits the NATIONAL and the ALPHANUMERIC group.
    [InlineData("STOP RUN WITH ERROR STATUS WS-BITGRP.", "COBOL1704", "§2023:14.9.42.3 SR2")]
    // ⛔ THE TWO GROUP KINDS §2023:3.11 EXCLUDES BY NAME from "alphanumeric group item" — "group item except for a
    // bit group item, a national group item, a strongly-typed group item, or a variable-length group item" — so
    // §2023:8.5.2.1's "treated as though it had a usage of display" does NOT reach them and neither alternative of
    // SR2/SR6 admits them. Without these rows the §2023:8.5.2.1 fix would read as "any group is display", which is
    // the over-correction the rule's own definition forbids (the shape ItemCategory.UsageOf
    // answers null for).
    [InlineData("STOP RUN WITH ERROR STATUS WS-STRONG.", "COBOL1704", "§2023:14.9.42.3 SR2 + §2023:3.11")]
    [InlineData("STOP RUN WITH ERROR STATUS WS-VARLEN.", "COBOL1704", "§2023:14.9.42.3 SR2 + §2023:3.11")]
    [InlineData("GOBACK WITH ERROR STATUS WS-STRONG.", "COBOL1704", "§2023:14.9.18.3 SR6 + §2023:3.11")]
    public void TheStatusPositionsOwnRules_AreEnforcedAndCited(string proc, string code, string clause)
    {
        const string src = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB169NEG.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-K CONSTANT AS 1.5.
            01 WS-TD IS TYPEDEF STRONG.
               05 WS-TD-A PIC X(2).
            01 WS-STRONG TYPE WS-TD.
            01 WS-VARLEN.
               05 WS-VL-A PIC X DYNAMIC LENGTH LIMIT IS 4.
            01 WS-BITGRP GROUP-USAGE IS BIT.
               05 WS-B PIC 1(8) USAGE BIT VALUE B"00000111".
            01 WS-T.
               05 WS-E PIC X OCCURS 3 TIMES INDEXED BY WS-IX.
            PROCEDURE DIVISION.
            MAIN.
                SET WS-IX TO 2.
                @PROC@
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(src.Replace("@PROC@", proc), 2023);
        Assert.False(ok, $"'{proc}' must be rejected — {clause}");
        EditionHarness.AssertHasDiagnostic(errors, code);
        // ⛔ AND IT MUST NAME THE RULE THE PROGRAMMER BROKE. Citing §2023:8.8.1.1 here is the defect, not a detail:
        // a diagnostic quoting a rule that does not govern the position sends the reader to the wrong clause.
        Assert.DoesNotContain(errors, e => e.Message.Contains("§2023:8.8.1.1", StringComparison.Ordinal));
    }

    /// <summary>The refusal cites the rule of the edition in force: the STOP statement's in each edition that has the STATUS phrase, and the GOBACK statement's where that
    /// statement has the phrase, COBOL 2023 alone (§2014:14.9.17.2 has SR1 to SR5 and §2002:14.8.17.2 SR1 only). COBOL 2002 has no zero-length-literal rule in its STOP
    /// statement; there the literal itself is what the text does not admit (§2002:8.3.1.2.1.2 SR1).</summary>
    [Theory]
    [InlineData(2023, "1.5", "(§2023:14.9.42.3 SR3 for STOP RUN; §2023:14.9.18.3 SR7 for GOBACK)")]
    [InlineData(2014, "1.5", "(§2014:14.9.38.2 SR3)")]
    [InlineData(2002, "1.5", "(§2002:14.8.38.2 SR3)")]
    [InlineData(2023, "\"\"", "(§2023:14.9.42.3 SR4 for STOP RUN; §2023:14.9.18.3 SR8 for GOBACK)")]
    [InlineData(2014, "\"\"", "(§2014:14.9.38.2 SR4)")]
    [InlineData(2002, "\"\"", "(§2002:8.3.1.2.1.2 SR1)")]
    public void TheStatusRefusal_CitesTheRuleOfItsEdition(int edition, string literal, string citation)
    {
        var (ok, errors, _) = EditionHarness.CompileFull($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB8014ST.
            PROCEDURE DIVISION.
            MAIN.
                STOP RUN WITH ERROR STATUS {literal}.
            """, edition);
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL1704" && e.ToString().Replace("ISO ", "", StringComparison.Ordinal).Contains(citation, StringComparison.Ordinal));
    }

    /// <summary>A GOBACK status phrase in a CALLED subprogram is INERT (ISO §2023:14.9.18.4 GR2 returns to the
    /// activator; the STATUS/ERROR indication of GR3/GR7–GR10 applies "in a main program" only). The sub's
    /// <c>GOBACK WITH ERROR STATUS 9</c> must NOT set the exit code — the main resumes after the CALL and its
    /// plain STOP RUN leaves the exit code 0 (the <c>!__asCalled</c> emit guard).</summary>
    [Fact]
    public void CalledSubprogramGobackStatus_IsInert()
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SGMAIN.
            PROCEDURE DIVISION.
            MAIN.
                CALL "SGSUB".
                DISPLAY "resumed".
                STOP RUN.
            END PROGRAM SGMAIN.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SGSUB.
            PROCEDURE DIVISION.
            SUBMAIN.
                GOBACK WITH ERROR STATUS 9.
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(source);
        Assert.Equal("resumed", stdout);
        Assert.Equal(0, exit);
    }

    /// <summary>The in-group companion to the cross-assembly case below: a status-free MAIN CALLs a sub whose
    /// <c>STOP RUN … WITH STATUS</c> ends the whole run unit (ISO §2023:14.9.42.4 GR6). STOP RUN passes its status
    /// regardless of whether it runs in the main or a called program (unlike GOBACK, GR2/GR3 — see
    /// <see cref="CalledSubprogramGobackStatus_IsInert"/>). Locks that the runtime-side delivery (the
    /// run unit's <see cref="Runtime.Control.RunUnit.ExitStatus"/>, written to the exit code by <c>ProgramTable.RunModule</c> when
    /// the run unit ends) — not a compile-time parse-tree scan — carries the status to the exit code (§2023:14.9.42.4 GR5).</summary>
    [Fact]
    public void CalledSubprogram_StopRunWithStatus_SetsExitCode()
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SGSMAIN.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "ran".
                CALL "SGSSUB".
                STOP RUN.
            END PROGRAM SGSMAIN.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SGSSUB.
            PROCEDURE DIVISION.
            SUBP.
                STOP RUN WITH ERROR STATUS 24.
            """;
        var (exit, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(source);
        Assert.Equal("ran", stdout);   // the sub's STOP RUN ends the run unit before the main's own STOP RUN
        Assert.Equal(24, exit);
    }

    // ── V47 (§24 review ledger): STOP RUN … WITH STATUS in a SEPARATELY-COMPILED module crosses the boundary ──

    private static void CompileTo(string source, string dir, string name)
    {
        string src = Path.Combine(dir, name + ".cob");
        src = CompiledProgramCache.StageSource(src, source);
        var r = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(2023), Path.Combine(dir, name + ".dll"), SourceFormat: TestSourceFormat.Inline));
        Assert.True(r.Success, $"compile {name}: {string.Join("; ", r.Diagnostics.Errors())}");
    }

    /// <summary>V47 (§24 review ledger — CONFIRMED): STOP RUN terminates the WHOLE run unit from anywhere (ISO
    /// §2023:14.9.42.4 GR6) and its STATUS is "passed to the operating system" (GR5). When the <c>STOP RUN … WITH
    /// STATUS</c> executes in a SEPARATELY-COMPILED CALLed module, the status is the RUN UNIT's, not the main
    /// program's — it must reach the process exit code even though the main program's own compilation group carries
    /// no status phrase (so a compile-time parse-tree scan of the main group can never see it). The exit-code delivery
    /// is runtime-side (<c>ProgramTable.RunModule</c> reads <see cref="Runtime.Control.RunUnit.ExitStatus"/> of the shared ambient
    /// run unit when it ends), so the sub's status crosses the assembly boundary. Regression lock for the pre-fix silent discard-to-0.</summary>
    [Fact]
    public void SeparatelyCompiledModule_StopRunWithStatus_CrossesAssemblyBoundary()
    {
        const string main = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. V47MAIN.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "before".
                CALL "V47SUB".
                DISPLAY "unreached".
                STOP RUN.
            """;
        const string sub = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. V47SUB.
            PROCEDURE DIVISION.
            SUBP.
                STOP RUN WITH ERROR STATUS 16.
            """;
        string dir = ScratchDirectory.Create("v47xasm");
        try
        {
            CompileTo(main, dir, "V47MAIN");
            CompileTo(sub, dir, "V47SUB");
            var (exit, stdout, detail) = CutRunner.RunExit(Path.Combine(dir, "V47MAIN.dll"), dir);
            Assert.Equal("before", stdout);   // the sub's STOP RUN ends the run unit — "unreached" never prints
            Assert.Equal(16, exit);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
