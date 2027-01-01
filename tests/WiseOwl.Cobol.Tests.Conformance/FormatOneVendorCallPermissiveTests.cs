// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The vendor spellings of the USING phrase of a CALL that names no program prototype: <c>--strict</c> refuses each, and without it the relaxed rules
/// accept all but an expression, with a warning, <c>--permissive</c> or not (docs/CONFORMANCE.md D-CALLV, section 3.14). Its format prints <c>[ BY REFERENCE ] { identifier-2 } …</c> and <c>BY CONTENT { identifier-2 } …</c> and
/// nothing else (§2023:14.9.4.2 Format 1; Formats 1 and 2 of §2014:14.9.4.1 and §2002:14.8.4.1; §1985:X.5.2.2). BY VALUE, OMITTED, and a
/// literal or expression argument belong to the program-prototype CALL (COBOL9500 from 2002 on; at 85, which has no such CALL, COBOL0900).
/// A function-identifier is identifier-2 and references no data item of a section (COBOL1677). The controls are the same spellings in a
/// program-prototype CALL, under <c>--permissive</c>.
/// </summary>
public sealed class FormatOneVendorCallPermissiveTests
{
    // One CALL per spelling, so no argument inherits another's BY phrase (§2023:14.9.4.4 GR5) but the last, whose OMITTED follows BY
    // CONTENT. The caller alone is compiled, in COBOL-85 syntax throughout.
    private const string Spellings = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4503V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       01 N PIC 9(4) VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB4503S" USING W OMITTED
           CALL "PB4503S" USING W BY REFERENCE OMITTED
           CALL "PB4503S" USING BY VALUE N
           CALL "PB4503S" USING BY VALUE 5
           CALL "PB4503S" USING W BY CONTENT "WXYZ"
           CALL "PB4503S" USING W "QRST"
           CALL "PB4503S" USING W BY CONTENT N + 1
           CALL "PB4503S" USING N + 1
           CALL "PB4503S" USING BY CONTENT W OMITTED
           STOP RUN.
       """;

    private const int SpellingCount = 9;

    /// <summary>The two spellings that are expressions, which no option accepts.</summary>
    private const int ExpressionCount = 2;

    /// <summary>From 2002 on each spelling is COBOL9500, which cites the program-prototype format of the edition and names the way to
    /// select it: an error under <c>--strict</c>, and otherwise a warning but for an expression. <c>--permissive</c> changes neither the errors nor the warnings.</summary>
    [Theory]
    [InlineData(2002, "§2002:14.8.4.1 Format 3")]
    [InlineData(2014, "§2014:14.9.4.1 Format 3")]
    [InlineData(2023, "§2023:14.9.4.2 Format 2")]
    public void VendorSpellings_AreRefusedUnderStrict_AndOnlyAnExpressionWithoutIt(int edition, string prototypeFormat)
    {
        bool Names(Diagnostic d) => d.Code == "COBOL9500" && d.ToString().Contains(prototypeFormat)
            && d.Message.Contains("a CALL selects by writing NESTED or a program-prototype-name");
        var (strictOk, strictErrors, _) = EditionHarness.CompileFull(Spellings, EditionHarness.Strict(edition));
        Assert.False(strictOk, "the format of a CALL that names no prototype admits identifier-2 only");
        Assert.Equal(SpellingCount, strictErrors.Count(Names));
        Assert.Equal(SpellingCount, strictErrors.Count);

        var (ok, errors, warnings) = EditionHarness.CompileFull(Spellings, edition);
        Assert.False(ok, "an expression is no argument of a CALL that names no prototype");
        Assert.Equal(ExpressionCount, errors.Count(Names));
        Assert.Equal(ExpressionCount, errors.Count);
        Assert.Equal(SpellingCount - ExpressionCount, warnings.Count(Names));
        AssertPermissiveAnswersAlike(Spellings, edition, errors, warnings);
    }

    /// <summary>At 85 each spelling is reported once, as the 2002 introduction it is (COBOL0900) beside the 1985 format it is not in,
    /// and never with the advice to name a program prototype, which COBOL-85 does not have.</summary>
    [Fact]
    public void VendorSpellings_At85_AreRefusedInBothModes()
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(Spellings, 85);
        Assert.False(ok, "COBOL-85's CALL has none of the spellings");
        Assert.Equal(SpellingCount, errors.Count(e => e.Code == "COBOL0900" && e.Message.Contains("COBOL-2002") && e.Message.Contains("§1985:X.5.2.2")));
        Assert.Equal(SpellingCount, errors.Count);
        Assert.DoesNotContain(errors, e => e.Message.Contains("prototype") || e.Message.Contains("NESTED"));
        AssertPermissiveAnswersAlike(Spellings, 85, errors, warnings);
    }

    private static void AssertPermissiveAnswersAlike(string source, int edition, IEnumerable<Diagnostic> defaultErrors, IEnumerable<Diagnostic> defaultWarnings)
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, permissive: true);
        Assert.False(ok);
        Assert.Equal(defaultErrors.Select(WithoutDirectory), errors.Select(WithoutDirectory));
        Assert.Equal(defaultWarnings.Select(WithoutDirectory), warnings.Select(WithoutDirectory));
    }

    /// <summary>The diagnostic from its source file's name on: two compiles stage the source in two directories.</summary>
    private static string WithoutDirectory(Diagnostic diagnostic)
    {
        string line = diagnostic.ToString();
        int name = line.IndexOf("prog.cob", StringComparison.Ordinal);
        Assert.True(name >= 0, line);
        return line[name..];
    }

    /// <summary>At 85 every argument is judged before anything resolves, so a CALL whose bind fails
    /// on an undefined name (an earlier operand, or the target) and a CALL with several such spellings report each of them.</summary>
    [Fact]
    public void VendorSpellings_At85_AreReportedWhateverElseTheCallGetsWrong()
    {
        const string source = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4503U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 2.
       01 T PIC X(8) VALUE "SUB2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUB2" USING NOSUCH BY VALUE N
           CALL "SUB2" USING NOSUCH OMITTED
           CALL NOSUCHT USING BY VALUE N
           CALL "SUB2" USING BY VALUE N OMITTED "LIT"
           STOP RUN.
       """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 85);
        Assert.False(ok);
        // one per spelling: BY VALUE, OMITTED, BY VALUE, then BY VALUE, OMITTED and "LIT"
        Assert.Equal(6, errors.Count(e => e.Code == "COBOL0900" && e.Message.Contains("COBOL-2002")));
        Assert.True(errors.Count(e => e.Message.Contains("NOSUCH")) >= 3, string.Join("\n", errors));
    }

    // The control. Expected values, derived: §2023:14.9.4.4 GR11 makes an omitted argument's formal OMITTED, so the callee's §2023:8.8.4.8
    // condition B IS OMITTED is true; a literal or an expression has no storage of the caller's to alias, so the callee's store into V
    // or B never reaches N or X; V is the value passed (a COMP-5 item shows its 4-byte container's ten digits, signed).
    private const string PrototypeProgram = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       01 N PIC S9(9) COMP-5 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB8227Q" AS NESTED USING X OMITTED
           CALL "PB8227Q" AS NESTED USING X BY REFERENCE OMITTED
           CALL "PB8227Q" AS NESTED USING X BY CONTENT "WXYZ"
           CALL "PB8227Q" AS NESTED USING X "QRST"
           CALL "PB8227R" AS NESTED USING BY VALUE N
           CALL "PB8227R" AS NESTED USING BY VALUE 5
           CALL "PB8227R" AS NESTED USING N + 1
           DISPLAY "N=" N " X=" X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A OPTIONAL B.
       MAIN-PARA.
           IF B IS OMITTED
               DISPLAY "A=" A " B OMITTED"
           ELSE
               DISPLAY "A=" A " B=" B
               MOVE "ZZZZ" TO B
           END-IF
           GOBACK.
       END PROGRAM PB8227Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC S9(9) COMP-5.
       PROCEDURE DIVISION USING BY VALUE V.
       MAIN-PARA.
           DISPLAY "V=" V
           ADD 1 TO V
           GOBACK.
       END PROGRAM PB8227R.
       END PROGRAM PB8227P.
       """;

    /// <summary>The program-prototype CALL prints each spelling, so <c>--permissive</c> passes it with no diagnostic.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TheSameSpellings_InAPrototypeCall_ArePassedUnderPermissive(int edition)
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(PrototypeProgram, edition, permissive: true);
        Assert.True(ok, string.Join("\n", errors));
        Assert.DoesNotContain(warnings, w => w.Message.Contains("CALL"));
        var (ranOk, stdout, detail) = EditionHarness.CompileAndRun(PrototypeProgram, edition, permissive: true);
        Assert.True(ranOk, detail);
        Assert.Equal(
            new[]
            {
                "A=abcd B OMITTED", "A=abcd B OMITTED", "A=abcd B=WXYZ", "A=abcd B=QRST",
                "V=+0000000002", "V=+0000000005", "V=+0000000003", "N=+0000000002 X=abcd",
            },
            stdout.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'));
    }

    // A function-identifier BY CONTENT is identifier-2 (§2023:14.9.4.4 GR8) and no vendor spelling: a relaxed rule accepts it, and --strict
    // refuses it (docs/CONFORMANCE.md D-CALLV). One CALL per spelling: the phrase written, the phrase prevailing from the operand before
    // (GR5), the word FUNCTION omitted (§2023:8.4.3.2.3 SR2) after each, a reference-modified function, and one with no arguments.
    private const string FunctionProgram = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227V.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION REVERSE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
           CALL "PB8227S" USING BY CONTENT FUNCTION UPPER-CASE (X)
           CALL "PB8227S" USING BY CONTENT X FUNCTION REVERSE (X)
           CALL "PB8227S" USING BY CONTENT REVERSE (X)
           CALL "PB8227S" USING BY CONTENT X REVERSE (X)
           CALL "PB8227S" USING BY CONTENT FUNCTION REVERSE (X) (1:2)
           CALL "PB8227S" USING BY CONTENT FUNCTION PI
           STOP RUN.
       """;

    /// <summary>"Identifier-2 shall reference an address-identifier or a data item defined in the file, working-storage, local-storage,
    /// or linkage section" (§2023:14.9.4.3 SR3; §2014:14.9.4.2 SR3; §2002:14.8.4.2 SR3 with the communication section), and a
    /// function-identifier references a temporary one: under <c>--strict</c> an error for each spelling, and otherwise a warning that cites the same rule.</summary>
    [Theory]
    [InlineData(2002, "§2002:14.8.4.2 SR3")]
    [InlineData(2014, "§2014:14.9.4.2 SR3")]
    [InlineData(2023, "§2023:14.9.4.3 SR3")]
    public void FunctionIdentifierByContent_IsRefusedUnderStrict_AndAcceptedWithAWarningWithoutIt(int edition, string rule)
    {
        bool Names(Diagnostic d) => d.Code == "COBOL1677" && d.Message.Contains("the function's value") && d.ToString().Contains(rule);
        var (strictOk, strictErrors, _) = EditionHarness.CompileFull(FunctionProgram, EditionHarness.Strict(edition));
        Assert.False(strictOk, "a function-identifier references no data item of a section");
        Assert.Equal(6, strictErrors.Count(Names));
        Assert.Equal(6, strictErrors.Count);
        foreach (bool permissive in (bool[])[false, true])
        {
            var (ok, errors, warnings) = EditionHarness.CompileFull(FunctionProgram, edition, permissive);
            Assert.True(ok, string.Join("\n", errors));
            Assert.Equal(6, warnings.Count(Names));
        }
    }

    /// <summary>§1985:X.5.2.3 SR4, "Identifier-2 must not be a function-identifier": COBOL-85 refuses it in both modes too.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void FunctionIdentifierByContent_At85_IsRefusedInBothModes(bool permissive)
    {
        const string source = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB8227S" USING BY CONTENT FUNCTION REVERSE (X)
           CALL "PB8227S" USING BY CONTENT X FUNCTION REVERSE (X)
           STOP RUN.
       """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 85, permissive);
        Assert.False(ok);
        Assert.Equal(2, errors.Count(e => e.Code == "COBOL0900" && e.Message.Contains("X.5.2.3 SR4")));
        Assert.Equal(2, errors.Count);
    }

    /// <summary>The control: the program-prototype CALL's operand is identifier-4, which SR3 does not name, so a function-identifier is
    /// passed by it under <c>--permissive</c> with no diagnostic. UPPER-CASE of abcd is ABCD and REVERSE of it dcba; the second
    /// argument has no phrase and takes BY CONTENT (§2023:14.9.4.4 GR9 a)2).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void FunctionIdentifierByContent_OfAPrototypeCall_IsPassedUnderPermissive(int edition)
    {
        const string source = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
           CALL "PB8227N" AS NESTED USING
               BY CONTENT FUNCTION UPPER-CASE (X) FUNCTION REVERSE (X)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A B.
           DISPLAY "A=" A " B=" B
           GOBACK.
       END PROGRAM PB8227N.
       END PROGRAM PB8227C.
       """;
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, permissive: true);
        Assert.True(ok, string.Join("\n", errors));
        Assert.DoesNotContain(warnings, w => w.Message.Contains("CALL"));
        var (ranOk, stdout, detail) = EditionHarness.CompileAndRun(source, edition, permissive: true);
        Assert.True(ranOk, detail);
        Assert.Equal("A=ABCD B=dcba", stdout.Trim());
    }

    // §2023:8.9 reserves NULL from COBOL-2002 only (reserved-words.json r85 false), so at 85 an undeclared NULL in a
    // CALL argument is a user word, identifier-2 (a Format 1 spelling) that names nothing: the §2023:8.4.2.1 undefined reference
    // (COBOL1639) and nothing else. The up-front judgement does not read it as a literal-2 COBOL-85 lacks and draw a
    // second, COBOL0900, refusal for the bare and BY CONTENT spellings.
    private const string UndeclaredNull85 = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4508N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB4508S" USING NULL
           CALL "PB4508S" USING W NULL
           CALL "PB4508S" USING BY REFERENCE NULL
           CALL "PB4508S" USING BY CONTENT NULL
           STOP RUN.
       """;

    /// <summary>Each CALL draws the one undefined-name diagnostic of its NULL, in strict and under <c>--permissive</c>.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void UndeclaredNull_At85_DrawsTheUndefinedNameAlone(bool permissive)
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(UndeclaredNull85, 85, permissive);
        Assert.False(ok);
        Assert.Equal(4, errors.Count(e => e.Code == "COBOL1639" && e.Message.Contains("'NULL' is not defined")));
        Assert.Equal(4, errors.Count);
        Assert.DoesNotContain(warnings, w => w.Code == "COBOL9500");
    }

    /// <summary>A BY VALUE phrase is the 2002 introduction whatever its operand is, so it keeps its own refusal beside the
    /// undefined NULL: two true statements, not one misleading one.</summary>
    [Fact]
    public void UndeclaredNull_ByValue_At85_KeepsThePhraseRefusalBesideTheUndefinedName()
    {
        const string source = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4508V.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB4508S" USING BY VALUE NULL
           STOP RUN.
       """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 85);
        Assert.False(ok);
        Assert.Single(errors, e => e.Code == "COBOL0900" && e.Message.Contains("BY VALUE"));
        Assert.Single(errors, e => e.Code == "COBOL1639" && e.Message.Contains("'NULL' is not defined"));
        Assert.Equal(2, errors.Count);
    }
}
