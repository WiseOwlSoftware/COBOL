// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// A size error raised OUTSIDE an arithmetic statement's own catch is the fatal exception condition
/// ISO §2023:14.7.5's no-phrase rules name ("EC-SIZE-OVERFLOW … is set to exist, and processing proceeds as specified in
/// 14.6.13.1.3"), never a raw CLR crash. The golden <c>pb75_sdidi_overflow_outside_arithmetic</c> pins #4/#5 (USE /
/// PERFORM WHEN dispatch with RESUME); this class pins the two TERMINATING dispositions: #7 (checking enabled, no
/// handler resumes) and #8 (checking NOT enabled — the implementor's choice, documented as loud termination). Before
/// this landing every one of these was an unhandled <c>CobolSizeError</c> stack trace, exit 127.
/// </summary>
public sealed class SizeErrorDispositionTests
{
    private static string Prog(string turn, string body) => $$"""
        {{turn}}
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB75DISP.
               OPTIONS.
                   ARITHMETIC IS STANDARD-DECIMAL.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 WS-X PIC 9(5).
               PROCEDURE DIVISION.
               MAIN-P.
                   DISPLAY "BEFORE".
                   {{body}}
                   DISPLAY "AFTER".
                   STOP RUN.
        """;

    private static (int Exit, string Stdout, string Stderr) Run(string source) => Run(source, dialectLevel: 2023);

    private static (int Exit, string Stdout, string Stderr) Run(string source, int dialectLevel)
    {
        string dir = ScratchDirectory.Create("pb75");
        try
        {
            string src = Path.Combine(dir, "prog.cob"), dll = Path.Combine(dir, "prog.dll");
            src = CompiledProgramCache.StageSource(src, source);
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(dialectLevel), dll, SourceFormat: TestSourceFormat.Inline));
            Assert.True(r.Success, "[compile] " + string.Join("\n", r.Diagnostics.Errors()));
            return CutRunner.RunExit(dll, dir);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The NATIVE-arithmetic twin: the size error is on the RESULT's transfer into the
    /// receiver (§2023:14.7.5 case 3), not on an intermediate, so the receiver is a fixed-point picture the aligned
    /// value cannot hold rather than a decimal128 escape.</summary>
    private static string ProgNative(string turn, string body) => $$"""
        {{turn}}
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB639DISP.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 WC PIC S9(9)V9(9) VALUE 7.
               PROCEDURE DIVISION.
               MAIN-P.
                   DISPLAY "BEFORE".
                   {{body}}
                   DISPLAY "AFTER".
                   STOP RUN.
        """;

    /// <summary>§2023:14.7.5 NO-PHRASE RULE 4 over the RESULT: "if the result of the arithmetic
    /// statement is a value further from zero than permitted for the associated resultant data item, the
    /// EC-SIZE-TRUNCATION exception condition is set to exist", disposed by §2023:14.6.13.1.3 #7 (checking enabled,
    /// nothing resumes) — the run unit terminates abnormally NAMING that condition, never EC-SIZE-OVERFLOW (which
    /// is the INTERMEDIATE's condition, no-phrase rule 3) and never silence.
    /// <para>⛔ The second row is the discriminator. 340282366920938463463374607432 is a legal 30-digit literal
    /// (§2023:8.3.3.3.2) equal to ceil(2^128 / 10^9), so aligning it at the receiver's scale 9 WRAPS to 231788544 —
    /// well inside <c>PIC S9(9)V9(9)</c>. The store's capacity check looked at that wrap, found it fitting, and
    /// the program ran to "AFTER" with no exception at all: an exception condition the source asked to be told
    /// about, silently absent. Both rows are checked so a fix that only handles the obvious magnitude is
    /// visible.</para></summary>
    [Theory]
    [InlineData("COMPUTE WC = 1000000000000000000000000000000.")]
    [InlineData("COMPUTE WC = 340282366920938463463374607432.")]
    [InlineData("MULTIPLY 1000000000000000000000 BY 1000000000 GIVING WC.")]
    public void NoPhraseResultOverflow_UnderChecking_TerminatesNamingEcSizeTruncation(string body)
    {
        var (exit, stdout, stderr) = Run(ProgNative(">>TURN EC-SIZE CHECKING ON", body));
        Assert.Equal(1, exit);
        Assert.Contains("BEFORE", stdout);
        Assert.DoesNotContain("AFTER", stdout);
        Assert.Contains("EC-SIZE-TRUNCATION", stderr);
        Assert.DoesNotContain("Unhandled exception", stderr);
        Assert.DoesNotContain("   at Cobol.", stderr);   // no CLR stack trace, whose frames name generated types
    }

    /// <summary>The same two results with checking NOT enabled: §2023:14.6.13.1.3 #8 hands the disposition to the
    /// implementor and CONFORMANCE.md DOC-A.1-70 documents it as "execution continues and the resultant
    /// identifier receives the LOW-ORDER digits of the result aligned at its scale" — so the program MUST reach
    /// "AFTER" and exit 0. This is the other half of the same rule: rule 4 sets the condition in both cases; only
    /// the disposition differs. (The stored digits themselves are pinned by the golden
    /// <c>pb639_store_landing_low_order_digits</c>.)</summary>
    [Theory]
    [InlineData("COMPUTE WC = 1000000000000000000000000000000.")]
    [InlineData("COMPUTE WC = 340282366920938463463374607432.")]
    public void NoPhraseResultOverflow_CheckingOff_ContinuesPerTheDocumentedDetermination(string body)
    {
        var (exit, stdout, stderr) = Run(ProgNative("", body));
        Assert.Equal(0, exit);
        Assert.Contains("AFTER", stdout);
        Assert.DoesNotContain("EC-SIZE", stderr);
    }

    /// <summary>§2023:14.6.13.1.3 #8 — checking NOT enabled: the SDIDI range overflow in a CONDITION reaches the run-unit
    /// boundary and terminates loudly (this implementation's documented choice) — the abnormal-termination surface
    /// names the condition, exit 1; never a .NET stack trace / exit 127.</summary>
    [Theory]
    [InlineData("IF 10 ** 100000 > 5 DISPLAY \"GT\" ELSE DISPLAY \"LE\" END-IF.")]
    [InlineData("DISPLAY \"V=\" FUNCTION ABS(10 ** 100000).")]
    [InlineData("MOVE FUNCTION INTEGER-PART(10 ** 100000) TO WS-X.")]
    [InlineData("COMPUTE WS-X = 10 ** 100000.")]
    public void CheckingOff_TerminatesLoudly_NeverARawCrash(string body)
    {
        var (exit, stdout, stderr) = Run(Prog("", body));
        Assert.Equal(1, exit);
        Assert.Contains("BEFORE", stdout);
        Assert.DoesNotContain("AFTER", stdout);
        Assert.Contains("abnormal run-unit termination: EC-SIZE-OVERFLOW (fatal)", stderr);
        Assert.DoesNotContain("Unhandled exception", stderr);
        Assert.DoesNotContain("   at Cobol.", stderr);   // no CLR stack trace, whose frames name generated types
    }

    /// <summary>The ZERO DIVISOR over every value lane and every divide shape. §2023:14.7.5 case 2 is the
    /// size error condition wherever a divisor is zero, and no-phrase rule 2 sets EC-SIZE-ZERO-DIVIDE; with checking
    /// not enabled §2023:14.6.13.1.3 GR8 hands the disposition to the implementor, and CONFORMANCE.md DOC-A.1-70's is
    /// that a quotient which cannot be formed has no value to store: the run unit terminates abnormally naming the
    /// condition, exit 1. <c>ARITHMETIC</c> is the lane switch — native (the scaled Int128 carrier, and binary64
    /// wherever a FLOAT-LONG operand or receiver is present) or STANDARD-DECIMAL (the SDIDI intermediate). Every lane terminates:
    /// the scaled rows do not store 000 and run on, the binary64 rows do not store +Infinity (FR), and the float-to-fixed
    /// row does not store 000.</summary>
    [Theory]
    [InlineData("NATIVE", "COMPUTE A = B / Z.")]
    [InlineData("NATIVE", "COMPUTE A = 1 + B / Z.")]                  // a nested (non-final) quotient
    [InlineData("NATIVE", "DIVIDE Z INTO A.")]
    [InlineData("NATIVE", "DIVIDE B BY Z GIVING A REMAINDER R.")]
    [InlineData("NATIVE", "IF B / Z > 1 DISPLAY \"GT\" END-IF.")]     // receiverless: a condition
    [InlineData("NATIVE", "COMPUTE FR = FL / FZ.")]
    [InlineData("NATIVE", "DIVIDE FZ INTO FR.")]
    [InlineData("NATIVE", "COMPUTE A = FL / FZ.")]
    [InlineData("NATIVE", "IF FL / FZ > 1 DISPLAY \"GT\" END-IF.")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE A = B / Z.")]
    public void ZeroDivisor_CheckingOff_TerminatesNamingEcSizeZeroDivide(string arithmetic, string body)
    {
        var (exit, stdout, stderr) = Run(ProgZeroDivisor(arithmetic, body));
        Assert.Equal(1, exit);
        Assert.Contains("BEFORE", stdout);
        Assert.DoesNotContain("AFTER", stdout);
        Assert.Contains("abnormal run-unit termination: EC-SIZE-ZERO-DIVIDE (fatal)", stderr);
        Assert.DoesNotContain("   at Cobol.", stderr);   // no CLR stack trace, whose frames name generated types
    }

    /// <summary>Checking enabled for ANOTHER EC-SIZE name is not checking for the condition that occurred
    /// (§2023:14.6.13.1.1 NOTE 3: "An exception condition is set to exist only if checking for that condition is enabled"), so
    /// the zero divisor and the exponentiation-rule violation take the SAME not-enabled disposition as with no checking at
    /// all — the run unit terminates abnormally naming the condition (DOC-A.1-70) — in an arithmetic statement and in a
    /// condition alike. The family-wide catch does not latch the condition, find its name not enabled, drop it and go on
    /// with the receiver unchanged ("AFTER" printed).</summary>
    [Theory]
    [InlineData(">>TURN EC-SIZE-OVERFLOW CHECKING ON", "NATIVE", "COMPUTE A = B / Z.", "EC-SIZE-ZERO-DIVIDE")]
    [InlineData(">>TURN EC-SIZE-TRUNCATION CHECKING ON", "NATIVE", "DIVIDE Z INTO A.", "EC-SIZE-ZERO-DIVIDE")]
    [InlineData(">>TURN EC-SIZE-UNDERFLOW CHECKING ON", "NATIVE", "COMPUTE FR = FL / FZ.", "EC-SIZE-ZERO-DIVIDE")]
    [InlineData(">>TURN EC-SIZE-TRUNCATION CHECKING ON", "NATIVE", "IF B / Z > 1 DISPLAY \"GT\" END-IF.", "EC-SIZE-ZERO-DIVIDE")]
    [InlineData(">>TURN EC-SIZE-OVERFLOW CHECKING ON", "STANDARD-DECIMAL", "COMPUTE A = B / Z.", "EC-SIZE-ZERO-DIVIDE")]
    [InlineData(">>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON", "NATIVE", "COMPUTE A = Z ** -1.", "EC-SIZE-EXPONENTIATION")]
    [InlineData(">>TURN EC-SIZE-OVERFLOW CHECKING ON", "NATIVE", "COMPUTE A = Z ** -1.", "EC-SIZE-EXPONENTIATION")]
    public void SizeCondition_OtherNameEnabled_TerminatesLikeCheckingOff(string turn, string arithmetic, string body, string condition)
    {
        var (exit, stdout, stderr) = Run(turn + "\n" + ProgZeroDivisor(arithmetic, body));
        Assert.Equal(1, exit);
        Assert.Contains("BEFORE", stdout);
        Assert.DoesNotContain("AFTER", stdout);
        Assert.Contains($"abnormal run-unit termination: {condition} (fatal)", stderr);
        Assert.DoesNotContain("   at Cobol.", stderr);   // no CLR stack trace, whose frames name generated types
    }

    /// <summary>The same zero divisors under the SIZE ERROR phrase: §2023:14.7.5 phrase rule 1 leaves every resultant
    /// unchanged and rule 3 runs the phrase, then execution continues — the unchecked kernels' raise must not
    /// change the checked path. A (VALUE 7) and FR (VALUE 9) are displayed as their initial values.</summary>
    [Theory]
    [InlineData("NATIVE", "COMPUTE A = B / Z ON SIZE ERROR DISPLAY \"SE\" END-COMPUTE.")]
    [InlineData("NATIVE", "COMPUTE FR = FL / FZ ON SIZE ERROR DISPLAY \"SE\" END-COMPUTE.")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE A = B / Z ON SIZE ERROR DISPLAY \"SE\" END-COMPUTE.")]
    public void ZeroDivisor_UnderThePhrase_LeavesTheResultantsAndContinues(string arithmetic, string body)
    {
        var (exit, stdout, _) = Run(ProgZeroDivisor(arithmetic, body +" DISPLAY \"A=\" A \" FR=\" FR."));
        Assert.Equal(0, exit);
        Assert.Contains("SE", stdout);
        Assert.Contains("A=007 FR=9", stdout);
        Assert.Contains("AFTER", stdout);
    }

    /// <summary>A statement written with ONLY a NOT ON SIZE ERROR phrase meets a zero divisor
    /// with checking off. §2023:14.7.5 sends it to the no-phrase rules ("If a NOT SIZE ERROR phrase is specified, it is
    /// ignored"), which end in §2023:14.6.13.1.3 GR8: the implementor defines whether execution continues and how the
    /// receivers are affected. CONFORMANCE.md DOC-A.1-70 follows GnuCOBOL there (CLAUDE.md rule 1): a statement carrying a
    /// SIZE ERROR or a NOT SIZE ERROR phrase leaves every resultant unchanged and continues, and the NOT imperative does
    /// not run. A (VALUE 7), R (VALUE 9) and FR (VALUE 9) are displayed as their initial values.</summary>
    [Theory]
    [InlineData("NATIVE", "DIVIDE B BY Z GIVING A NOT ON SIZE ERROR DISPLAY \"NSE\" END-DIVIDE.")]
    [InlineData("NATIVE", "COMPUTE A = B / Z NOT ON SIZE ERROR DISPLAY \"NSE\" END-COMPUTE.")]
    [InlineData("NATIVE", "DIVIDE Z INTO A NOT ON SIZE ERROR DISPLAY \"NSE\" END-DIVIDE.")]
    [InlineData("NATIVE", "DIVIDE B BY Z GIVING A REMAINDER R NOT ON SIZE ERROR DISPLAY \"NSE\" END-DIVIDE.")]
    [InlineData("NATIVE", "COMPUTE FR = FL / FZ NOT ON SIZE ERROR DISPLAY \"NSE\" END-COMPUTE.")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE A = B / Z NOT ON SIZE ERROR DISPLAY \"NSE\" END-COMPUTE.")]
    public void ZeroDivisor_NotSizeErrorAlone_LeavesTheResultantsAndContinues(string arithmetic, string body)
    {
        var (exit, stdout, _) = Run(ProgZeroDivisor(arithmetic, body + " DISPLAY \"A=\" A \" R=\" R \" FR=\" FR."));
        Assert.Equal(0, exit);
        Assert.DoesNotContain("NSE", stdout);
        Assert.Contains("A=007 R=009 FR=9", stdout);
        Assert.Contains("AFTER", stdout);
    }

    /// <summary>The same NOT-only statement over a RESULT past its receiver, checking off, on
    /// every receiver store (fixed-point, edited, float) and both value lanes. DOC-A.1-70's determination for a statement
    /// carrying a NOT SIZE ERROR phrase (§2023:14.6.13.1.3 GR8, following GnuCOBOL, whose COMP-5 / COMP-X / COMP-N exemption is its own error): the
    /// resultant keeps its value and the
    /// NOT imperative is skipped; a result that fits lands and the imperative runs (§2023:14.7.5's closing paragraph). A holds
    /// 7 and E holds 0 before each statement; the displays are the verdict.</summary>
    [Theory]
    [InlineData("NATIVE", "COMPUTE A = 1234", "A=007 E=  0 R=0 F=-")]
    [InlineData("NATIVE", "COMPUTE A = 123", "A=123 E=  0 R=0 F=N")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE A = 1234", "A=007 E=  0 R=0 F=-")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE A = 123", "A=123 E=  0 R=0 F=N")]
    [InlineData("NATIVE", "ADD 1000 TO A", "A=007 E=  0 R=0 F=-")]
    [InlineData("NATIVE", "ADD 10 TO A", "A=017 E=  0 R=0 F=N")]
    [InlineData("NATIVE", "MULTIPLY 200 BY A", "A=007 E=  0 R=0 F=-")]
    [InlineData("NATIVE", "DIVIDE 5 INTO A", "A=001 E=  0 R=0 F=N")]
    [InlineData("NATIVE", "COMPUTE A ROUNDED = 999.6", "A=007 E=  0 R=0 F=-")]
    [InlineData("NATIVE", "COMPUTE E = 12345", "A=007 E=  0 R=0 F=-")]
    [InlineData("NATIVE", "COMPUTE E = 123", "A=007 E=123 R=0 F=N")]
    [InlineData("NATIVE", "COMPUTE A = FL * 400", "A=007 E=  0 R=0 F=-")]
    [InlineData("NATIVE", "COMPUTE A = FL * 2", "A=010 E=  0 R=0 F=N")]
    [InlineData("NATIVE", "COMPUTE FR = FL * 2", "A=007 E=  0 R=0 F=N")]
    // §2023:14.9.12.4 GR6c: the remainder is a resultant too; 59 / 30 leaves 29, past PIC 9, so R keeps 0 and NOT is skipped.
    [InlineData("NATIVE", "DIVIDE 59 BY 30 GIVING A REMAINDER R", "A=001 E=  0 R=0 F=-")]
    [InlineData("NATIVE", "DIVIDE 66 BY 30 GIVING A REMAINDER R", "A=002 E=  0 R=6 F=N")]
    // §2023:14.9.12.4 GR6c after a QUOTIENT size error: 4003 / 2 = 2001 is past PIC 9(3), so A keeps 7 and,
    // the NOT-only statement keeping every receiver as the ON phrase does, no remainder is stored (R keeps 0).
    [InlineData("NATIVE", "DIVIDE 4003 BY 2 GIVING A REMAINDER R", "A=007 E=  0 R=0 F=-")]
    [InlineData("STANDARD-DECIMAL", "DIVIDE 4003 BY 2 GIVING A REMAINDER R", "A=007 E=  0 R=0 F=-")]
    public void NotSizeErrorAlone_CheckingOff_LeavesTheResultant_AndRunsOnlyWithoutASizeError(
        string arithmetic, string statement, string verdict)
    {
        var (exit, stdout, _) = Run($$"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB3869NSE.
               OPTIONS.
                   ARITHMETIC IS {{arithmetic}}.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A  PIC 9(3) VALUE 7.
               01 E  PIC ZZ9 VALUE 0.
               01 R  PIC 9 VALUE 0.
               01 F  PIC X VALUE "-".
               01 FL USAGE FLOAT-LONG VALUE 5.
               01 FR USAGE FLOAT-LONG VALUE 9.
               PROCEDURE DIVISION.
               MAIN-P.
                   {{statement}} NOT ON SIZE ERROR MOVE "N" TO F END-{{statement[..statement.IndexOf(' ')]}}.
                   DISPLAY "A=" A " E=" E " R=" R " F=" F.
                   STOP RUN.
            """);
        Assert.Equal(0, exit);
        Assert.Equal(verdict, stdout.Trim());
    }

    /// <summary>The same statement with a receiver whose capacity is its binary container's, in both value lanes: it keeps its value like
    /// any other (docs/CONFORMANCE.md DOC-A.1-70). X holds 99; 99 + 200 and 99 * 50 are past two digits and past one byte, 99 - 90 fits.</summary>
    [Theory]
    [InlineData("NATIVE", "PIC 99 COMP-5", "ADD 200 TO X", "99-")]
    [InlineData("NATIVE", "PIC 99 COMP-5", "MULTIPLY 50 BY X", "99-")]
    [InlineData("NATIVE", "PIC 99 COMP-5", "SUBTRACT 90 FROM X", " 9N")]
    [InlineData("STANDARD-DECIMAL", "PIC 99 COMP-5", "ADD 200 TO X", "99-")]
    [InlineData("STANDARD-DECIMAL", "PIC 99 COMP-5", "COMPUTE X = X * 50", "99-")]
    [InlineData("STANDARD-DECIMAL", "PIC 99 COMP-5", "SUBTRACT 90 FROM X", " 9N")]
    [InlineData("NATIVE", "USAGE BINARY-CHAR UNSIGNED", "ADD 200 TO X", "99-")]
    [InlineData("STANDARD-DECIMAL", "USAGE BINARY-CHAR UNSIGNED", "ADD 200 TO X", "99-")]
    public void NotSizeErrorAlone_CheckingOff_LeavesABinaryReceiver(string arithmetic, string description, string statement, string verdict)
    {
        var (exit, stdout, _) = Run($$"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NSEBIN.
               OPTIONS.
                   ARITHMETIC IS {{arithmetic}}.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 X  {{description}} VALUE 99.
               01 F  PIC X VALUE "-".
               01 V  PIC Z9.
               PROCEDURE DIVISION.
               MAIN-P.
                   {{statement}} NOT ON SIZE ERROR MOVE "N" TO F END-{{statement[..statement.IndexOf(' ')]}}.
                   MOVE X TO V.
                   DISPLAY V F.
                   STOP RUN.
            """);
        Assert.Equal(0, exit);
        Assert.Equal(verdict, stdout.TrimEnd());
    }

    /// <summary>ROUNDED MODE IS PROHIBITED in a statement with NO SIZE ERROR phrase and checking off.
    /// §2023:14.7.4.3 GR7: "If the PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly
    /// in the resultant identifier, the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition
    /// exists, and the content of the resultant identifier is unchanged" — and with checking off execution continues
    /// (§2023:14.6.13.1.3 GR8, DOC-A.1-70; GnuCOBOL 3.2 prints the same, but for the 150, of which it stores 50). Every receiver usage and category, every final
    /// transfer (a lone value, an outermost quotient and product, an in-place sum, a float sender), both value lanes:
    /// the receiver holds 7 before the statement, keeps it on a value it cannot represent (an inexact one, or an exact one past
    /// its digits, kb/Work PB8252), and lands the others; the run continues to the DISPLAY. Expected values are
    /// computed from the rule: 1.5, 10/3, 1.5 × 1.5 = 2.25, 7 + 1.5 = 8.5, 150.5 and 1.25 (into Z9.9) are inexact; 2.0
    /// and 1.5 × 2 = 3 are exact; 150 is past PIC 99.</summary>
    [Theory]
    [InlineData("NATIVE", "COMPUTE D ROUNDED MODE IS PROHIBITED = V", "D=07")]
    [InlineData("NATIVE", "COMPUTE B ROUNDED MODE IS PROHIBITED = V", "B=07")]
    [InlineData("NATIVE", "COMPUTE C ROUNDED MODE IS PROHIBITED = V", "C=007")]
    [InlineData("NATIVE", "COMPUTE P ROUNDED MODE IS PROHIBITED = V", "P=07")]
    [InlineData("NATIVE", "COMPUTE E ROUNDED MODE IS PROHIBITED = V", "E= 7")]
    [InlineData("NATIVE", "COMPUTE ED ROUNDED MODE IS PROHIBITED = V2", "ED= 7.0")]
    [InlineData("NATIVE", "COMPUTE D ROUNDED MODE IS PROHIBITED = F2", "D=07")]
    [InlineData("NATIVE", "DIVIDE 3 INTO 10 GIVING D ROUNDED MODE IS PROHIBITED", "D=07")]
    [InlineData("NATIVE", "COMPUTE D ROUNDED MODE IS PROHIBITED = 10 / 3", "D=07")]
    [InlineData("NATIVE", "MULTIPLY V BY V GIVING D ROUNDED MODE IS PROHIBITED", "D=07")]
    [InlineData("NATIVE", "MULTIPLY V BY 2 GIVING D ROUNDED MODE IS PROHIBITED", "D=03")]
    [InlineData("NATIVE", "ADD 1.5 TO D ROUNDED MODE IS PROHIBITED", "D=07")]
    [InlineData("NATIVE", "COMPUTE D ROUNDED MODE IS PROHIBITED = 2.0", "D=02")]
    [InlineData("NATIVE", "COMPUTE D ROUNDED MODE IS PROHIBITED = 150", "D=07")]
    [InlineData("NATIVE", "COMPUTE D ROUNDED MODE IS PROHIBITED = 150.5", "D=07")]
    [InlineData("NATIVE", "COMPUTE FS ROUNDED MODE IS PROHIBITED = 0.1", "FS=7")]
    [InlineData("NATIVE", "COMPUTE FE ROUNDED MODE IS PROHIBITED = 1.25", "FE=+7.0E+00")]
    [InlineData("NATIVE", "COMPUTE D T ROUNDED MODE IS PROHIBITED = V", "D=01 T=07")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE D ROUNDED MODE IS PROHIBITED = V", "D=07")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE C ROUNDED MODE IS PROHIBITED = V", "C=007")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE D ROUNDED MODE IS PROHIBITED = 10 / 3", "D=07")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE D ROUNDED MODE IS PROHIBITED = F2", "D=07")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE FS ROUNDED MODE IS PROHIBITED = 0.1", "FS=7")]
    [InlineData("STANDARD-DECIMAL", "COMPUTE D ROUNDED MODE IS PROHIBITED = 2.0", "D=02")]
    public void Prohibited_CheckingOff_NoPhrase_KeepsTheResultantOnAnInexactValue(string arithmetic, string statement, string verdict)
    {
        // The DISPLAY names the item(s) the statement stores, read off the verdict ("D=", "D=01 T=").
        string shown = string.Join(" \" \" ", verdict.Split(' ', StringSplitOptions.RemoveEmptyEntries)
            .Where(p => p.Contains('=')).Select(p => p[..p.IndexOf('=')]).Select(n => $"\"{n}=\" {n}"));
        var (exit, stdout, _) = Run($$"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB3990R7.
               OPTIONS.
                   ARITHMETIC IS {{arithmetic}}.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 D  PIC 99 VALUE 7.
               01 T  PIC 99 VALUE 7.
               01 B  PIC 99 COMP VALUE 7.
               01 C  PIC 99 COMP-5 VALUE 7.
               01 P  PIC 99 COMP-3 VALUE 7.
               01 E  PIC Z9 VALUE 7.
               01 ED PIC Z9.9 VALUE 7.
               01 FS USAGE COMP-1 VALUE 7.
               01 FE PIC +9.9E+99 VALUE 7.0E0.
               01 F2 USAGE COMP-2 VALUE 1.5.
               01 V  PIC 9V9 VALUE 1.5.
               01 V2 PIC 9V99 VALUE 1.25.
               PROCEDURE DIVISION.
               MAIN-P.
                   {{statement}}.
                   DISPLAY {{shown}}.
                   STOP RUN.
            """);
        Assert.Equal(0, exit);
        Assert.Equal(verdict, stdout.Trim());
    }

    /// <summary>The NOT-only statement with EC-SIZE checking ENABLED: with no size error
    /// condition the NOT phrase runs (§2023:14.7.5's closing paragraph); with one, no SIZE ERROR phrase being written,
    /// §2023:14.6.13.1.3 #7 ends the run unit naming EC-SIZE-TRUNCATION and the NOT phrase is ignored.</summary>
    [Theory]
    [InlineData("COMPUTE WS-X = 5 NOT ON SIZE ERROR DISPLAY \"NSE\" END-COMPUTE.", 0, true)]
    [InlineData("COMPUTE WS-X = 123456 NOT ON SIZE ERROR DISPLAY \"NSE\" END-COMPUTE.", 1, false)]
    public void NotSizeErrorAlone_CheckingOn_RunsOnlyWithoutASizeError(string body, int exit, bool phraseRuns)
    {
        var (actualExit, stdout, stderr) = Run(Prog(">>TURN EC-SIZE CHECKING ON", body));
        Assert.Equal(exit, actualExit);
        Assert.Equal(phraseRuns, stdout.Contains("NSE", StringComparison.Ordinal));
        if (exit == 1) Assert.Contains("EC-SIZE-TRUNCATION", stderr);
    }

    /// <summary>COBOL-85 HAS NO FATAL SIZE ERROR. §1985:VI.6.4.2 p3: with no ON SIZE ERROR phrase "the values
    /// of the affected resultant identifiers are undefined" and "control is transferred to the end of the arithmetic statement";
    /// §1985:B.2.2 item 45: "the program will continue and the value of any affected resultant identifier is undefined". A zero
    /// divisor (GR2) and an exponentiation-rule violation (GR1) are size error conditions like any other. The value GR3 leaves
    /// undefined is WiseOwl COBOL's to choose (docs/CONFORMANCE.md DOC-A.1-70): a resultant whose value cannot be formed keeps
    /// its content, as GnuCOBOL 3.2's does (A = 007, R = 009). No row ends the run unit with EC-SIZE-… (fatal).</summary>
    [Theory]
    [InlineData("COMPUTE A = B / Z.")]
    [InlineData("COMPUTE A = 1 + B / Z.")]                  // a nested (non-final) quotient
    [InlineData("DIVIDE Z INTO A.")]
    [InlineData("DIVIDE B BY Z GIVING A REMAINDER R.")]
    [InlineData("COMPUTE A R = B / Z.")]                    // the one initial evaluation of several resultants
    [InlineData("COMPUTE A = Z ** 0.")]                     // §1985:VI.6.2.3 GR5a: a zero base and an exponent not above zero
    [InlineData("COMPUTE A = N ** 0.5.")]                   // GR5c: no real number is the result
    public void Cobol85_NoPhraseSizeError_KeepsTheResultantsAndContinues(string body)
    {
        var (exit, stdout, stderr) = Run(Prog85(body + " DISPLAY \"A=\" A \" R=\" R."), dialectLevel: 85);
        Assert.Equal(0, exit);
        Assert.Contains("A=007 R=009", stdout);
        Assert.Contains("AFTER", stdout);
        Assert.DoesNotContain("EC-SIZE", stderr);
    }

    /// <summary>The control of <see cref="Cobol85_NoPhraseSizeError_KeepsTheResultantsAndContinues"/>: the same statement with
    /// no size error stores its resultants, so the rows above see a KEPT value, not a store that never ran.</summary>
    [Fact]
    public void Cobol85_NoSizeError_StoresTheResultants()
    {
        var (exit, stdout, _) = Run(Prog85("DIVIDE B BY 2 GIVING A REMAINDER R. DISPLAY \"A=\" A \" R=\" R."), dialectLevel: 85);
        Assert.Equal(0, exit);
        Assert.Contains("A=002 R=001", stdout);
    }

    /// <summary>A COBOL-85 POWER WHOSE BASE IS NEARER TO ZERO THAN BINARY64 PERMITS IS THE POWER OF THAT BASE (docs/conformance DOC-A.1-179 (5)).
    /// <c>R ** 200</c> is 1.0E-400, its square root 1.0E-200. <c>M ** 201</c> is -1.0E-402: its fifth root, -10 ** -80.4, times 1.0E+80 is
    /// -0.3981, and it has no square root, the size error of §1985:VI.6.2.3 GR5c. Each was 0.</summary>
    [Theory]
    [InlineData("(R ** N) ** 0.5 * P ** 100", "+00001.0000")]
    [InlineData("(M ** K) ** 0.2 * P ** 40", "-00000.3981")]
    [InlineData("(M ** K) ** 0.5 * P ** 40", "SE")]
    public void Cobol85_PowerOfABaseOutsideBinary64_IsOfItsOwnValue(string expression, string expected)
    {
        var (exit, stdout, stderr) = Run($"""
            IDENTIFICATION DIVISION. PROGRAM-ID. PWR85.
            DATA DIVISION. WORKING-STORAGE SECTION.
            01 R PIC 9V99 VALUE 0.01.
            01 M PIC S9V99 VALUE -0.01.
            01 N PIC 9(3) VALUE 200.
            01 K PIC 9(3) VALUE 201.
            01 P PIC 9(3) VALUE 100.
            01 D PIC S9(5)V9(4) SIGN LEADING SEPARATE.
            PROCEDURE DIVISION.
            MAIN-1.
                COMPUTE D ROUNDED = {expression}
                    ON SIZE ERROR DISPLAY "SE"
                    NOT ON SIZE ERROR DISPLAY D.
                STOP RUN.
            """, dialectLevel: 85);
        Assert.True(exit == 0, stderr);
        Assert.Equal(expected, stdout.Trim());
    }

    /// <summary>A COBOL-85 CONDITION WHOSE ARITHMETIC EXPRESSION RAISES A SIZE ERROR CONTINUES THE PROGRAM
    /// (§1985:B.2.2 item 45: "the program will continue"), and the leaf (a relation or a sign condition, its own NOT inside) is
    /// FALSE (the determination, DOC-A.1-70); a logical NOT outside it inverts that. The expression may be an operand or sit
    /// inside a function argument at any depth. No row ends the run unit
    /// with EC-SIZE-ZERO-DIVIDE (fatal).</summary>
    [Theory]
    [InlineData("IF B / Z > 1 DISPLAY \"T\" ELSE DISPLAY \"F\".", "F")]
    [InlineData("IF B / Z NOT > 1 DISPLAY \"T\" ELSE DISPLAY \"F\".", "F")]
    [InlineData("IF 1 < B / Z DISPLAY \"T\" ELSE DISPLAY \"F\".", "F")]
    [InlineData("IF NOT B / Z > 1 DISPLAY \"T\" ELSE DISPLAY \"F\".", "T")]
    [InlineData("IF B / Z IS POSITIVE DISPLAY \"T\" ELSE DISPLAY \"F\".", "F")]
    [InlineData("IF B / Z IS NOT POSITIVE DISPLAY \"T\" ELSE DISPLAY \"F\".", "F")]
    [InlineData("IF Z ** 0 = 1 DISPLAY \"T\" ELSE DISPLAY \"F\".", "F")]       // §1985:VI.6.2.3 GR5a
    [InlineData("IF B / Z > 1 OR B = 5 DISPLAY \"T\" ELSE DISPLAY \"F\".", "T")] // a sibling leaf is untouched
    [InlineData("IF B / 1 > 1 DISPLAY \"T\" ELSE DISPLAY \"F\".", "T")]          // control: no size error, the true value
    // The arithmetic expression inside a function argument (the 1989 intrinsic function module).
    [InlineData("IF FUNCTION INTEGER (B / Z) > 1 DISPLAY \"T\" ELSE DISPLAY \"F\".", "F")]
    [InlineData("IF NOT FUNCTION INTEGER (B / Z) > 1 DISPLAY \"T\" ELSE DISPLAY \"F\".", "T")]
    [InlineData("IF FUNCTION MAX (1 FUNCTION INTEGER (B / Z)) IS POSITIVE DISPLAY \"T\" ELSE DISPLAY \"F\".", "F")]
    [InlineData("IF FUNCTION INTEGER (B / 1) > 1 DISPLAY \"T\" ELSE DISPLAY \"F\".", "T")] // control
    // EVALUATE: the subject's relation to each WHEN object is a leaf, as is a WHEN condition and each bound of
    // a THRU range; a false leaf selects WHEN OTHER, and EVALUATE FALSE selects the WHEN whose condition is false.
    [InlineData("EVALUATE B / Z WHEN 1 DISPLAY \"T\" WHEN OTHER DISPLAY \"F\" END-EVALUATE.", "F")]
    [InlineData("EVALUATE B WHEN B / Z DISPLAY \"T\" WHEN OTHER DISPLAY \"F\" END-EVALUATE.", "F")]
    [InlineData("EVALUATE B WHEN 1 THRU B / Z DISPLAY \"T\" WHEN OTHER DISPLAY \"F\" END-EVALUATE.", "F")]
    [InlineData("EVALUATE TRUE WHEN B / Z > 1 DISPLAY \"T\" WHEN OTHER DISPLAY \"F\" END-EVALUATE.", "F")]
    [InlineData("EVALUATE FALSE WHEN B / Z > 1 DISPLAY \"T\" WHEN OTHER DISPLAY \"F\" END-EVALUATE.", "T")]
    [InlineData("EVALUATE B / 1 WHEN 5 DISPLAY \"T\" WHEN OTHER DISPLAY \"F\" END-EVALUATE.", "T")]   // control
    // SEARCH and SEARCH ALL: the WHEN condition is false at every element, so the search runs AT END.
    [InlineData("SET IX TO 1 SEARCH TE AT END DISPLAY \"F\" WHEN TK (IX) = B / Z DISPLAY \"T\" END-SEARCH.", "F")]
    [InlineData("SEARCH ALL TE AT END DISPLAY \"F\" WHEN TK (IX) = B / Z DISPLAY \"T\" END-SEARCH.", "F")]
    [InlineData("SET IX TO 1 SEARCH TE AT END DISPLAY \"F\" WHEN TK (IX) = B / 1 DISPLAY \"T\" END-SEARCH.", "T")]   // control
    [InlineData("SEARCH ALL TE AT END DISPLAY \"F\" WHEN TK (IX) = B / 1 DISPLAY \"T\" END-SEARCH.", "T")]              // control
    public void Cobol85_SizeErrorInACondition_ContinuesWithTheLeafFalse(string body, string verdict)
    {
        var (exit, stdout, stderr) = Run(Prog85(body), dialectLevel: 85);
        Assert.Equal(0, exit);
        Assert.Equal($"BEFORE\n{verdict}\nAFTER", stdout.Replace("\r\n", "\n").Trim());
        Assert.DoesNotContain("EC-SIZE", stderr);
    }

    /// <summary>The same conditions from 2002 on: a fatal exception condition (§2023:14.7.5), so the run unit ends, in every
    /// statement that renders one (the IF, EVALUATE and SEARCH / SEARCH ALL rows above).</summary>
    [Theory]
    [InlineData("IF B / Z > 1 DISPLAY \"T\" ELSE DISPLAY \"F\".")]
    [InlineData("EVALUATE B / Z WHEN 1 DISPLAY \"T\" WHEN OTHER DISPLAY \"F\" END-EVALUATE.")]
    [InlineData("EVALUATE B WHEN B / Z DISPLAY \"T\" WHEN OTHER DISPLAY \"F\" END-EVALUATE.")]
    [InlineData("EVALUATE TRUE WHEN B / Z > 1 DISPLAY \"T\" WHEN OTHER DISPLAY \"F\" END-EVALUATE.")]
    [InlineData("SET IX TO 1 SEARCH TE AT END DISPLAY \"F\" WHEN TK (IX) = B / Z DISPLAY \"T\" END-SEARCH.")]
    [InlineData("SEARCH ALL TE AT END DISPLAY \"F\" WHEN TK (IX) = B / Z DISPLAY \"T\" END-SEARCH.")]
    public void Cobol2002_SizeErrorInACondition_StaysFatal(string body)
    {
        var (exit, stdout, stderr) = Run(Prog85(body), dialectLevel: 2002);
        Assert.Equal(1, exit);
        Assert.DoesNotContain("AFTER", stdout);
        Assert.Contains("EC-SIZE-ZERO-DIVIDE", stderr);
    }

    /// <summary>The determination in DOC-A.1-70: at COBOL-85 a size error in a POSITION expression (a reference modifier's
    /// leftmost-character-position or length; a 1985 subscript admits no arithmetic expression) ends the run unit naming its condition. §1985:VI.6.4.2 p3 (and item 45, which restates it)
    /// governs the resultant identifiers of an arithmetic statement, and a position has none; a position whose value could not be formed
    /// cannot satisfy §1985:IV.4.3.8.4.4 GR4a ("must result in a positive nonzero integer") by any value the run could invent.</summary>
    [Theory]
    [InlineData("IF X (B / Z : 1) = \"A\" DISPLAY \"T\" ELSE DISPLAY \"F\".")]
    [InlineData("MOVE X (1 : B / Z) TO Y.")]
    public void Cobol85_SizeErrorInAPosition_EndsTheRunUnitNamingItsCondition(string body)
    {
        var (exit, stdout, stderr) = Run($$"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB5554PS.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 B  PIC 9 VALUE 4.
               01 Z  PIC 9 VALUE 0.
               01 X  PIC X(4) VALUE "ABCD".
               01 Y  PIC X(4).
               PROCEDURE DIVISION.
               MAIN-P.
                   DISPLAY "BEFORE".
                   {{body}}
                   DISPLAY "AFTER".
                   STOP RUN.
        """, dialectLevel: 85);
        Assert.Equal(1, exit);
        Assert.Equal("BEFORE", stdout.Replace("\r\n", "\n").Trim());
        Assert.Contains("EC-SIZE-ZERO-DIVIDE", stderr);
    }

    private static string Prog85(string body) => $$"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB5484SZ.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 B  PIC 9 VALUE 5.
               01 Z  PIC 9 VALUE 0.
               01 N  PIC S9 VALUE -4.
               01 A  PIC 9(3) VALUE 7.
               01 R  PIC 9(3) VALUE 9.
               01 TB VALUE "135".
                  05 TE OCCURS 3 ASCENDING KEY TK INDEXED BY IX.
                     10 TK PIC 9.
               PROCEDURE DIVISION.
               MAIN-P.
                   DISPLAY "BEFORE".
                   {{body}}
                   DISPLAY "AFTER".
                   STOP RUN.
        """;

    private static string ProgZeroDivisor(string arithmetic, string body) => $$"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB1605ZD.
               OPTIONS.
                   ARITHMETIC IS {{arithmetic}}.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 B  PIC 9 VALUE 5.
               01 Z  PIC 9 VALUE 0.
               01 A  PIC 9(3) VALUE 7.
               01 R  PIC 9(3) VALUE 9.
               01 FL USAGE FLOAT-LONG VALUE 5.
               01 FZ USAGE FLOAT-LONG VALUE 0.
               01 FR USAGE FLOAT-LONG VALUE 9.
               PROCEDURE DIVISION.
               MAIN-P.
                   DISPLAY "BEFORE".
                   {{body}}
                   DISPLAY "AFTER".
                   STOP RUN.
        """;

    /// <summary>§2023:14.6.13.1.3 #7 — checking enabled and nothing resumes: the guarded statement sets the status,
    /// finds no USE / WHEN, and the run unit terminates abnormally naming the condition.</summary>
    [Fact]
    public void CheckingOn_NoHandler_TerminatesAbnormally()
    {
        var (exit, stdout, stderr) = Run(Prog(">>TURN EC-SIZE-OVERFLOW CHECKING ON",
            "IF 10 ** 100000 > 5 DISPLAY \"GT\" ELSE DISPLAY \"LE\" END-IF."));
        Assert.Equal(1, exit);
        Assert.Contains("BEFORE", stdout);
        Assert.DoesNotContain("AFTER", stdout);
        Assert.Contains("EC-SIZE-OVERFLOW", stderr);
        Assert.DoesNotContain("Unhandled exception", stderr);
    }

    /// <summary>ONE dispatch per raise (§2023:14.6.13.1.3 #5 → #7): a fatal condition raised by a statement INSIDE a
    /// PERFORM is processed by that statement's guard — the USE declarative runs once — and, unresumed, terminates
    /// the run unit; the enclosing PERFORM's guard lets the already-dispatched condition pass. Before this landing
    /// every enclosing statement re-dispatched it: the declarative ran once per nesting level.</summary>
    [Fact]
    public void FatalRaiseInsideAPerform_IsDispatchedOnce_ThenTerminates()
    {
        string src = """
                  >>TURN EC-BOUND-REF-MOD CHECKING ON
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB75ONCE.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 X PIC X(5) VALUE "HELLO".
                   01 Y PIC X(2).
                   PROCEDURE DIVISION.
                   DECLARATIVES.
                   H SECTION.
                       USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
                   H-P.
                       DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
                   END DECLARATIVES.
                   MAIN SECTION.
                   MAIN-P.
                       DISPLAY "R1".
                       PERFORM 2 TIMES
                           MOVE X(9:1) TO Y
                           DISPLAY "IN-LOOP"
                       END-PERFORM.
                       DISPLAY "R2".
                       STOP RUN.
            """;
        var (exit, stdout, stderr) = Run(src);
        Assert.Equal(1, exit);
        Assert.Equal(1, stdout.Split("CAUGHT=").Length - 1);   // exactly ONE dispatch
        Assert.DoesNotContain("IN-LOOP", stdout);
        Assert.Contains("abnormal run-unit termination: EC-BOUND-REF-MOD (fatal)", stderr);
    }

    /// <summary>A selecting function whose arguments have no common scale within the native carrier returns the content of the
    /// selected argument (§2023:15.59.4 r1): the largest 31-digit integer beside an item with nine decimal places is compared as it
    /// is, with no size error, because the value the condition needs is representable (kb/Work PB7930).</summary>
    [Fact]
    public void NativeSelectionWithNoCommonScale_IsCompared()
    {
        string src = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB75NAT.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 BIG PIC 9(31) VALUE 9999999999999999999999999999999.
                   01 T.
                      05 E PIC X OCCURS 3.
                   01 F PIC 9V9(9) VALUE 1.5.
                   PROCEDURE DIVISION.
                   MAIN-P.
                       DISPLAY "BEFORE".
                       IF FUNCTION MAX(BIG F) > 0 DISPLAY "POSITIVE" END-IF.
                       DISPLAY "AFTER".
                       STOP RUN.
            """;
        var (exit, stdout, stderr) = Run(src);
        Assert.Equal(0, exit);
        Assert.Equal(["BEFORE", "POSITIVE", "AFTER"], stdout.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries));
        Assert.Equal("", stderr);
    }
}
