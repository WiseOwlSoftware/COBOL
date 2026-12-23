// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The <c>--permissive</c> lane for the vendor spellings of a FORMAT-1 CALL. ISO §2023:14.9.4.2
/// Format 1 (<c>cite.py --check 14.9.4.2 "Format 1 (Program)"</c> → OK) prints <c>[BY REFERENCE] {identifier-2}</c>
/// and <c>BY CONTENT {identifier-2}</c> and nothing else: no BY VALUE, no literal, no expression. Those belong to
/// Format 2, which a CALL selects by writing NESTED or a program-prototype-name. Strict keeps the ISO-correct narrowing (COBOL9500, an error);
/// <c>--permissive</c> reports the same code as a WARNING and binds the argument with the Format-2 semantics the
/// spelling plainly intends — a literal or expression crosses as a detached BY CONTENT value, BY VALUE as the Value
/// mode. GnuCOBOL accepts all of these on a CALL naming no prototype, and IBM / Micro Focus accept BY VALUE and a
/// BY CONTENT literal (CLAUDE.md rule 1's precedence for implementor latitude). OMITTED passed BY REFERENCE is the
/// sixth vendor spelling and a function-identifier BY CONTENT the seventh (COBOL1677); docs/CONFORMANCE.md D-CALLV records the
/// survey and the owner's decision.
/// </summary>
public sealed class FormatOneVendorCallPermissiveTests
{
    // Expected values, derived: the callee's formals occupy detached copies (a literal / expression / BY VALUE
    // argument has no storage of the caller's to alias), so VSUB1's MOVE into B never reaches anything and N keeps
    // its 2. A=abcd is the BY REFERENCE identifier; B= is the literal's own characters; V= the value passed.
    private const string Program = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB162VEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       01 N PIC S9(9) COMP-5 VALUE 2.
       PROCEDURE DIVISION.
           CALL "PB162S1" USING X BY CONTENT "WXYZ"
           CALL "PB162S1" USING X "QRST"
           CALL "PB162S2" USING BY VALUE N
           CALL "PB162S2" USING BY VALUE 5
           CALL "PB162S2" USING BY VALUE N + 1
           CALL "PB162S3" USING BY CONTENT 7
           DISPLAY "N=" N
           STOP RUN.
       END PROGRAM PB162VEND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB162S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A B.
           DISPLAY "A=" A " B=" B
           MOVE "ZZZZ" TO B
           GOBACK.
       END PROGRAM PB162S1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB162S2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC S9(9) COMP-5.
       PROCEDURE DIVISION USING BY VALUE V.
           DISPLAY "V=" V
           ADD 1 TO V
           GOBACK.
       END PROGRAM PB162S2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB162S3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 D PIC X.
       PROCEDURE DIVISION USING D.
           DISPLAY "D=" D
           GOBACK.
       END PROGRAM PB162S3.
       """;

    /// <summary>Strict: each of the six vendor spellings is the standard's error — the narrowing is unchanged.</summary>
    [Fact]
    public void VendorSpellings_AreRejectedUnderStrict()
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program, 2023);
        Assert.False(ok, "ISO §2023:14.9.4.2 Format 1 admits identifier-2 only");
        Assert.Equal(6, errors.Count(e => e.Contains("COBOL9500")));
    }

    /// <summary><c>--permissive</c>: six warnings under the same code, and each argument binds as the Format-2
    /// spelling it stands for.</summary>
    [Fact]
    public void VendorSpellings_UnderPermissive_WarnAndBindWithFormatTwoSemantics()
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(Program, 2023, permissive: true);
        Assert.True(ok, $"--permissive must accept the vendor spellings: {string.Join("\n", errors)}");
        Assert.Equal(6, warnings.Count(w => w.Contains("COBOL9500") && w.Contains("--permissive")));

        var (ranOk, stdout, detail) = EditionHarness.CompileAndRun(Program, 2023, permissive: true);
        Assert.True(ranOk, detail);
        Assert.Equal(
            new[]
            {
                "A=abcd B=WXYZ",   // BY CONTENT literal — a detached BY CONTENT value
                "A=abcd B=QRST",   // bare literal — the same
                "V=+0000000002",    // BY VALUE identifier — the Value mode (a COMP-5 item shows its 4-byte container's ten digits, signed)
                "V=+0000000005",    // BY VALUE literal
                "V=+0000000003",    // BY VALUE expression N + 1
                "D=7",             // BY CONTENT numeric literal into a PIC X formal of its length
                "N=+0000000002",    // no BY VALUE store reached the caller's N
            },
            stdout.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'));
    }

    // Permissive accepts OMITTED passed BY REFERENCE is the sixth
    // vendor spelling. Expected values, derived: §2023:14.9.4.4 GR11 makes an omitted argument's formal OMITTED, so the
    // callee's §2023:8.8.4.8 omitted-argument condition `B IS OMITTED` is true for the first two calls and false for the
    // third, which passes W in both positions.
    private const string OmittedProgram = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4012VEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           CALL "PB4012S1" USING W OMITTED
           CALL "PB4012S1" USING W BY REFERENCE OMITTED
           CALL "PB4012S1" USING W W
           STOP RUN.
       END PROGRAM PB4012VEND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4012S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A OPTIONAL B.
           IF B IS OMITTED
               DISPLAY "A=" A " B OMITTED"
           ELSE
               DISPLAY "A=" A " B=" B
           END-IF
           GOBACK.
       END PROGRAM PB4012S1.
       """;

    /// <summary>Strict: both OMITTED spellings are the standard's COBOL9500.</summary>
    [Fact]
    public void OmittedByReference_IsRejectedUnderStrict()
    {
        var (ok, errors, _) = EditionHarness.CompileFull(OmittedProgram, 2023);
        Assert.False(ok, "ISO §2023:14.9.4.2 Format 1 prints OMITTED nowhere");
        Assert.Equal(2, errors.Count(e => e.Contains("COBOL9500") && e.Contains("OMITTED")));
    }

    /// <summary><c>--permissive</c>: one vendor-extension warning per OMITTED, naming it, and each binds as the
    /// §2023:14.9.4.4 GR11 omitted argument.</summary>
    [Fact]
    public void OmittedByReference_UnderPermissive_WarnsAndPassesTheOmittedArgument()
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(OmittedProgram, 2023, permissive: true);
        Assert.True(ok, $"--permissive must accept OMITTED passed BY REFERENCE: {string.Join("\n", errors)}");
        Assert.Equal(2, warnings.Count(w => w.Contains("COBOL9500") && w.Contains("OMITTED") && w.Contains("--permissive")));

        var (ranOk, stdout, detail) = EditionHarness.CompileAndRun(OmittedProgram, 2023, permissive: true);
        Assert.True(ranOk, detail);
        Assert.Equal(new[] { "A=ABCD B OMITTED", "A=ABCD B OMITTED", "A=ABCD B=ABCD" },
            stdout.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'));
    }

    /// <summary>An OMITTED that a BY CONTENT phrase carries over (§2023:14.9.4.4 GR5) has no vendor lane: GnuCOBOL refuses
    /// it too (cobc 3.2), so <c>--permissive</c> keeps the error.</summary>
    [Fact]
    public void OmittedAfterByContent_StaysRejectedUnderPermissive()
    {
        const string source = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4012BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           CALL "OTHER" USING BY CONTENT W OMITTED
           STOP RUN.
       """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023, permissive: true);
        Assert.False(ok, "an omitted argument is passed BY REFERENCE only");
        Assert.Single(errors, e => e.Contains("COBOL9500") && e.Contains("OMITTED (after BY CONTENT)"));
    }

    // A function-identifier BY CONTENT is the seventh vendor spelling (docs/CONFORMANCE.md D-CALLV). Expected values, derived:
    // UPPER-CASE of abcd is ABCD, BY CONTENT carries over the operand that follows it (§2023:14.9.4.4 GR5). A numeric function's
    // value reaches the formal as its value (D-B4): W = 1.25 and N = -1.25 into PIC S9V99, truncated as a COMPUTE does; -15 as its
    // digits, left-aligned in a group of PIC X(5), and 0.0001234567890123 as a 0 and its sixteen fraction digits in one of PIC X(20).
    private const string FunctionProgram = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       01 W PIC S9V99 VALUE 1.25.
       01 N PIC S9V99 VALUE -1.25.
       01 M PIC S99 VALUE -15.
       PROCEDURE DIVISION.
           CALL "PB7985V1" USING BY CONTENT FUNCTION UPPER-CASE (X)
               FUNCTION REVERSE (X)
           CALL "PB7985V2" USING BY CONTENT FUNCTION MAX (W 0)
           CALL "PB7985V2" USING BY CONTENT FUNCTION INTEGER (W)
           CALL "PB7985V2" USING BY CONTENT FUNCTION MIN (N 0)
           CALL "PB7985V3" USING BY CONTENT FUNCTION MIN (M 3)
           CALL "PB7985V4" USING BY CONTENT
               FUNCTION NUMVAL ("0.0001234567890123")
           STOP RUN.
       END PROGRAM PB7985V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985V1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A B.
           DISPLAY "A=" A " B=" B
           GOBACK.
       END PROGRAM PB7985V1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985V2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC S9V99.
       PROCEDURE DIVISION USING V.
           DISPLAY "V=" V
           GOBACK.
       END PROGRAM PB7985V2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985V3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 GA PIC X(5).
       PROCEDURE DIVISION USING G.
           DISPLAY "G=" GA "."
           GOBACK.
       END PROGRAM PB7985V3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985V4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 GA PIC X(20).
       PROCEDURE DIVISION USING G.
           DISPLAY "G=" GA "."
           GOBACK.
       END PROGRAM PB7985V4.
       """;

    /// <summary>Strict: §2023:14.9.4.3 SR3 asks of identifier-2 "an address-identifier or a data item defined in the file,
    /// working-storage, local-storage, or linkage section", BY CONTENT too, and a function-identifier references a temporary one.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void FunctionIdentifierByContent_IsRejectedUnderStrict(int edition)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(FunctionProgram, edition);
        Assert.False(ok, "a function-identifier references no data item of a section");
        Assert.Equal(7, errors.Count(e => e.Contains("COBOL1677") && e.Contains("FUNCTION")));
        Assert.Equal(7, errors.Count);
    }

    /// <summary><c>--permissive</c>: one warning per function-identifier, and each value reaches its formal.</summary>
    [Fact]
    public void FunctionIdentifierByContent_UnderPermissive_WarnsAndPassesTheValue()
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(FunctionProgram, 2023, permissive: true);
        Assert.True(ok, $"--permissive must accept a function-identifier BY CONTENT: {string.Join("\n", errors)}");
        Assert.Equal(7, warnings.Count(w => w.Contains("COBOL1677") && w.Contains("--permissive")));

        var (ranOk, stdout, detail) = EditionHarness.CompileAndRun(FunctionProgram, 2023, permissive: true);
        Assert.True(ranOk, detail);
        Assert.Equal(
            new[] { "A=ABCD B=dcba", "V=+1.25", "V=+1.00", "V=-1.25", "G=15   .", "G=00001234567890123   ." },
            stdout.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'));
    }

    // Permissive accepts it at 85 too. COBOL-85 has one CALL format and no
    // program-prototype CALL, and each of the six vendor spellings is a COBOL-2002 introduction: BY VALUE
    // (call-by-value-2002), OMITTED (omitted-arguments-2002) and a literal or expression argument
    // (call-literal-expression-argument-2002, ISO/IEC 1989:2002 Annex F.2 item 15). One CALL per spelling, so no
    // argument inherits another's BY phrase (§2023:14.9.4.4 GR5). The caller alone is compiled: COBOL-85 syntax throughout.
    private const string Program85 = """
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
           CALL "PB4503S" USING W BY CONTENT "WXYZ"
           CALL "PB4503S" USING W "QRST"
           CALL "PB4503S" USING W BY CONTENT N + 1
           STOP RUN.
       """;

    /// <summary>Strict at 85: each spelling is reported ONCE, as the 2002 introduction it is (COBOL0900), and never as
    /// COBOL9500's advice to write the program-prototype CALL, which COBOL-85 does not have.</summary>
    [Fact]
    public void VendorSpellings_At85_AreEachReportedOnceAsA2002Introduction()
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program85, 85);
        Assert.False(ok, "COBOL-85's CALL has none of the six spellings");
        Assert.Equal(6, errors.Count(e => e.Contains("COBOL0900") && e.Contains("COBOL-2002")));
        Assert.DoesNotContain(errors, e => e.Contains("COBOL9500"));
        Assert.Equal(6, errors.Count);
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
        // one per spelling: BY VALUE, OMITTED, BY VALUE, then BY VALUE, OMITTED (BY VALUE carried: not a vendor spelling) and "LIT"
        Assert.Equal(5, errors.Count(e => e.Contains("COBOL0900") && e.Contains("COBOL-2002")));
        Assert.Single(errors, e => e.Contains("COBOL9500") && e.Contains("OMITTED (after BY VALUE)"));
        Assert.True(errors.Count(e => e.Contains("NOSUCH")) >= 3, string.Join("\n", errors));
    }

    /// <summary><c>--permissive</c> at 85: the vendor extension, one warning per spelling naming COBOL-85, no error.</summary>
    [Fact]
    public void VendorSpellings_At85_UnderPermissive_WarnOnceAndCompile()
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(Program85, 85, permissive: true);
        Assert.True(ok, $"--permissive accepts the vendor spellings at 85: {string.Join("\n", errors)}");
        Assert.Equal(6, warnings.Count(w => w.Contains("COBOL9500") && w.Contains("COBOL-85") && w.Contains("--permissive")));
        Assert.DoesNotContain(warnings, w => w.Contains("Format 2"));
    }

    /// <summary>The binding under <c>--permissive</c> at 85 is the one 2002 gives the spelling: a literal
    /// crosses as a detached BY CONTENT value. Expected values, derived: the callee sees the literal's own characters and
    /// its MOVE into B never reaches the caller.</summary>
    [Fact]
    public void LiteralArgument_At85_UnderPermissive_BindsAsADetachedValue()
    {
        const string source = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4503R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB4503RS" USING W "QRST"
           DISPLAY "W=" W
           STOP RUN.
       END PROGRAM PB4503R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4503RS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A B.
       MAIN-PARA.
           DISPLAY "A=" A " B=" B
           MOVE "ZZZZ" TO B
           EXIT PROGRAM.
       END PROGRAM PB4503RS.
       """;
        var (ranOk, stdout, detail) = EditionHarness.CompileAndRun(source, 85, permissive: true);
        Assert.True(ranOk, detail);
        Assert.Equal(new[] { "A=ABCD B=QRST", "W=ABCD" }, stdout.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'));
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
        Assert.Equal(4, errors.Count(e => e.Contains("COBOL1639") && e.Contains("'NULL' is not defined")));
        Assert.Equal(4, errors.Count);
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL9500"));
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
        Assert.Single(errors, e => e.Contains("COBOL0900") && e.Contains("BY VALUE"));
        Assert.Single(errors, e => e.Contains("COBOL1639") && e.Contains("'NULL' is not defined"));
        Assert.Equal(2, errors.Count);
    }
}
