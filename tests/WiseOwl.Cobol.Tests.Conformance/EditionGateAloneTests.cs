// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ <b>THE EDITION GATE FIRST AND ALONE</b> (kb/Work PB7384, PB7430). A data construct the targeted edition lacks is not
/// that edition's language: COBOL-85's PICTURE symbols (§1985:VI.5.9.3 SR2) have no N, 1 or E, its USAGE clause
/// (§1985:VI.5.14.2) is <c>BINARY | COMPUTATIONAL | COMP | DISPLAY | INDEX | PACKED-DECIMAL</c> and nothing else, and its
/// data description entry has no ANY LENGTH, SAME AS, TYPE, ALIGNED, PROPERTY or constant entry. So the one fault of each
/// entry below is its construct's introduction gate (COBOL0900), and no rule of the edition that introduced the construct
/// (§2023:13.16.3 SR8/SR10/SR12/SR14, §2023:13.18.60.3, §2023:13.18.63.3, the clause's own syntax rules) is asked beside it,
/// nor any rule that would read the category or size such a description gives its item at a later edition.
/// <para>Each row is written so that at the construct's own edition it breaks a rule of that edition: the absence of every
/// other diagnostic below the edition is what is measured, and <see cref="TheSameEntry_BreaksItsOwnEditionsRule_AtThatEdition"/>
/// shows the rule is still asked where the construct exists.</para>
/// </summary>
public sealed class EditionGateAloneTests
{
    private static string Program(string entries, string statements = "") => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7430G.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
        {Indent(entries)}
               PROCEDURE DIVISION.
               MAIN.
        {Indent(statements)}
                   STOP RUN.
        """;

    private static string Indent(string lines) =>
        string.Join("\n", lines.Split('|', StringSplitOptions.RemoveEmptyEntries).Select(l => "       " + l));

    [Theory]
    // the floating-point numeric-edited PICTURE (pic-external-float-2002): its shape rules, its usage rule, its VALUE rule
    [InlineData(85, "01 W PIC +9.99E99.")]
    [InlineData(85, "01 W PIC +9X9E+99.")]
    [InlineData(85, "01 W PIC +9.99E+99 USAGE COMP.")]
    [InlineData(85, "01 W PIC +9.99E+99 VALUE 1.5.")]
    // national and boolean data: the VALUE, BLANK WHEN ZERO, SIGN and level-88 rules written against their categories,
    // and the uses of such an item
    [InlineData(85, "01 W PIC N(4) VALUE \"AB\".")]
    [InlineData(85, "01 W PIC N(4) BLANK WHEN ZERO.")]
    [InlineData(85, "01 W PIC 9(4) USAGE NATIONAL VALUE \"A\".")]
    [InlineData(85, "01 W PIC NNBNN VALUE 5.")]
    [InlineData(85, "01 W PIC 1(4) VALUE 5.")]
    [InlineData(85, "01 W PIC 1(4) SIGN LEADING SEPARATE.")]
    [InlineData(85, "01 W PIC 1(4).|   88 W-ON VALUE \"Y\".")]
    [InlineData(85, "01 W PIC 1(4).|01 N PIC 9(4).", "    MOVE N TO W.|    MOVE W TO N.|    ADD W TO N.")]
    // the picture-less 2002 usages: §2023:13.16.3 SR8 (written and inherited), SR10, the clause-subject and VALUE rules
    [InlineData(85, "01 W PIC 9(4) USAGE BINARY-LONG.")]
    [InlineData(85, "01 W PIC 9(4) USAGE FLOAT-LONG.")]
    [InlineData(85, "01 W PIC 9(4) USAGE POINTER.")]
    [InlineData(85, "01 W PIC 9(4) USAGE PROGRAM-POINTER.")]
    [InlineData(85, "01 W PIC 9(4) USAGE OBJECT REFERENCE.")]
    [InlineData(85, "01 W USAGE POINTER VALUE 5.")]
    [InlineData(85, "01 W USAGE FLOAT-LONG VALUE \"A\".")]
    [InlineData(85, "01 W USAGE BINARY-CHAR JUSTIFIED.")]
    [InlineData(85, "01 W USAGE BINARY-LONG SIGN LEADING.")]
    [InlineData(85, "01 W USAGE BINARY-CHAR UNSIGNED VALUE -1.")]
    [InlineData(85, "01 G USAGE BINARY-SHORT.|   05 W PIC 9(4).")]
    [InlineData(85, "01 G USAGE POINTER.|   05 W PIC 9(4).")]
    [InlineData(85, "01 W USAGE POINTER.|01 N PIC 9(4).", "    MOVE N TO W.|    ADD 1 TO W.")]
    // the 2002 data-description clauses: each clause's own rules
    [InlineData(85, "01 A PIC X(4).|01 B SAME AS A PIC X(4).")]
    [InlineData(85, "01 T TYPEDEF PIC 9(3).|01 W TYPE T PIC 9(3).")]
    [InlineData(85, "01 T TYPEDEF PIC 9(3).|01 W TYPE T VALUE \"A\".")]
    [InlineData(85, "01 W PIC X(4) ALIGNED.")]
    [InlineData(85, "01 W PIC X(4) PROPERTY.")]
    [InlineData(85, "01 W PIC 9 DYNAMIC LENGTH.")]
    // a 2014 usage and a 2014 clause at COBOL-2002, and a 2023 VALUE form at COBOL-2002
    [InlineData(2002, "01 W PIC 9(4) USAGE FLOAT-BINARY-32.")]
    [InlineData(2002, "01 W PIC 9(4) USAGE FUNCTION-POINTER.")]
    [InlineData(2002, "01 W PIC 9 DYNAMIC LENGTH.")]
    [InlineData(2002, "01 W PIC +9.99E+99 VALUE 1.5.")]
    public void ADataConstructTheEditionLacks_DrawsItsGateAlone(int edition, string entries, string statements = "")
    {
        var diags = EditionHarness.GetDiagnostics(Program(entries, statements), edition);
        Assert.NotEmpty(diags);
        Assert.All(diags, d => Assert.Equal("COBOL0900", d.Code));
    }

    private const string NestedTableSort = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB8410G.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 T.
                  05 A OCCURS 2.
                     10 B OCCURS 3 PIC 9.
               PROCEDURE DIVISION.
               MAIN.
                   SORT B (1) ASCENDING.
                   STOP RUN.
        """;

    private const string StandardFloatLimit = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB8411G.
               OPTIONS.
                   ARITHMETIC IS STANDARD.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 F USAGE FLOAT-BINARY-32.
               PROCEDURE DIVISION.
               MAIN.
                   IF FUNCTION HIGHEST-ALGEBRAIC (F) NOT = 0
                       DISPLAY "A" END-IF
                   STOP RUN.
        """;

    private const string FloatingOnFixedDebuggingLine = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB8412G.
               PROCEDURE DIVISION.
               MAIN.
                   DISPLAY "A".
              D    >>D DISPLAY "B".
                   STOP RUN.
        """;

    /// <summary>A rule one edition alone has is asked at that edition alone: where another edition's gate refuses the construct the rule speaks of, the gate
    /// is the one report. The rightmost ALL of a nested table's SORT subject is §2002:14.8.36.2 SR13's
    /// (kb/Work PB8410); the usages barred from HIGHEST-ALGEBRAIC under standard arithmetic are §2014:15.39.2 AR2's (kb/Work PB8411);
    /// a floating debugging indicator beside a fixed one is §2002:6.1.2.1 SR8's (kb/Work PB8412).</summary>
    [Theory]
    [InlineData(85, "COBOL0900", NestedTableSort)]
    [InlineData(2002, "COBOL0900", StandardFloatLimit)]
    [InlineData(2014, "COBOL0902", FloatingOnFixedDebuggingLine)]
    [InlineData(2023, "COBOL0902", FloatingOnFixedDebuggingLine)]
    public void ARuleOfOneEdition_IsNotAskedWhereAnotherEditionsGateSpeaks(int edition, string gate, string source)
    {
        var diags = EditionHarness.Compile(source, edition, format: InitialReferenceFormat.Fixed).Diagnostics;
        Assert.NotEmpty(diags);
        Assert.All(diags, d => Assert.Contains(gate, d.ToString()));
    }

    /// <summary>A constant entry at COBOL-85 is its gate's alone; the 25-digit literal it names is a second construct the
    /// edition lacks, refused by its own capacity rule (COBOL0802), and the constant entry's operand rule (§2023:13.10.3,
    /// COBOL1547) does not report the same literal again.</summary>
    [Fact]
    public void AConstantEntryAt85_IsItsGate_AndItsLiteralsCapacityRule()
    {
        var diags = EditionHarness.GetDiagnostics(Program("01 K CONSTANT AS|    1234567890123456789012345."), 85);
        Assert.Equal(2, diags.Count);
        Assert.Single(diags, d => d.Code == "COBOL0900");
        Assert.Single(diags, d => d.Code == "COBOL0802");
    }

    /// <summary>The same entries, at an edition that has the construct, break that edition's rule — the stand-down is the
    /// gate's, never the rule's.</summary>
    [Theory]
    [InlineData(2002, "01 W PIC 9(4) USAGE BINARY-LONG.", "COBOL0870")]
    [InlineData(2002, "01 W PIC 9(4) USAGE FLOAT-LONG.", "COBOL1521")]
    [InlineData(2002, "01 W PIC 9(4) USAGE POINTER.", "COBOL0881")]
    [InlineData(2002, "01 W USAGE POINTER VALUE 5.", "COBOL2168")]
    [InlineData(2002, "01 W PIC N(4) VALUE \"AB\".", "COBOL0898")]
    [InlineData(2002, "01 W PIC +9.99E99.", "COBOL1658")]
    [InlineData(2002, "01 W USAGE BINARY-CHAR JUSTIFIED.", "COBOL2405")]
    [InlineData(2002, "01 A PIC X(4).|01 B SAME AS A PIC X(4).", "COBOL1555")]
    [InlineData(2002, "01 W PIC X(4) ALIGNED.", "COBOL1942")]
    [InlineData(2014, "01 W PIC 9 DYNAMIC LENGTH.", "COBOL1561")]
    [InlineData(2023, "01 W PIC +9.99E+99 VALUE 1.5.", "COBOL1659")]
    public void TheSameEntry_BreaksItsOwnEditionsRule_AtThatEdition(int edition, string entries, string code) =>
        Assert.Equal(code, Assert.Single(EditionHarness.GetDiagnostics(Program(entries), edition)).Code);

    private static string WithSpecialNames(string clause) => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7431S.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   {clause}.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 P PIC $$9.
               PROCEDURE DIVISION.
               MAIN.
                   STOP RUN.
        """;

    private const string LiteralWs = "01 X PIC X(4).|01 N PIC 9(4).|01 T.|   05 E PIC X OCCURS 4 INDEXED BY I.";

    /// <summary>⛔ A LITERAL ITS EDITION LACKS IS ITS GATE'S ALONE (kb/Work PB7431). A COBOL-85 literal is nonnumeric or numeric
    /// (§1985:IV.4.2.2.2): <c>N"…"</c> and <c>B"…"</c> are no literals of the edition, so the literal's format gate (COBOL0900)
    /// is the statement's one report, and no rule that judges the literal's class or category — a MOVE's Table 16, a
    /// relation's class rules, an arithmetic operand, a STRING / UNSTRING / INSPECT operand, a VALUE, a program-name, a
    /// SPECIAL-NAMES operand — is asked of it. Each row breaks such a rule at COBOL-2002, where the literal exists
    /// (<see cref="TheSameLiteral_BreaksItsOwnEditionsRule_At2002"/>).</summary>
    [Theory]
    [InlineData("MOVE N\"A\" TO X.")]
    [InlineData("MOVE B\"1\" TO N.")]
    [InlineData("MOVE ALL B\"1\" TO N.")]
    [InlineData("MOVE BX\"F\" TO N.")]
    [InlineData("IF X = B\"1\" DISPLAY \"Y\" END-IF.")]
    [InlineData("IF B\"1\" < N DISPLAY \"Y\" END-IF.")]
    [InlineData("IF X = ALL B\"1\" DISPLAY \"Y\" END-IF.")]
    [InlineData("EVALUATE N WHEN B\"1\" DISPLAY \"Y\" END-EVALUATE.")]
    [InlineData("EVALUATE N WHEN N\"1\" THRU 5 CONTINUE END-EVALUATE.")]
    [InlineData("PERFORM UNTIL X = B\"1\" CONTINUE END-PERFORM.")]
    [InlineData("SET I TO 1.|SEARCH E WHEN E(I) = B\"1\" CONTINUE END-SEARCH.")]
    [InlineData("ADD B\"1\" TO N.")]
    [InlineData("COMPUTE N = N\"1\".")]
    [InlineData("STRING N\"A\" DELIMITED SIZE INTO X.")]
    [InlineData("UNSTRING X DELIMITED BY N\"A\" INTO X.")]
    [InlineData("UNSTRING X DELIMITED BY ALL B\"1\" INTO X.")]
    [InlineData("INSPECT X TALLYING N FOR ALL N\"A\".")]
    [InlineData("INSPECT X REPLACING CHARACTERS BY B\"1\".")]
    [InlineData("INITIALIZE X REPLACING ALPHANUMERIC BY N\"A\".")]
    [InlineData("INITIALIZE N REPLACING NUMERIC BY B\"1\".")]
    [InlineData("CALL B\"1\".")]
    [InlineData("CANCEL B\"1\".")]
    public void ALiteralTheEditionLacks_DrawsItsGateAlone_InAStatement(string statements)
    {
        var diags = EditionHarness.GetDiagnostics(Program(LiteralWs, statements), 85);
        Assert.NotEmpty(diags);
        Assert.All(diags, d => Assert.Equal("COBOL0900", d.Code));
    }

    /// <summary>The same rule over the VALUE clause and the SPECIAL-NAMES literal operands.</summary>
    [Theory]
    [InlineData("01 W PIC X(4) VALUE N\"A\".", null)]
    [InlineData("01 W PIC 9(4) VALUE B\"1\".", null)]
    [InlineData("01 W PIC 9(4).|   88 W-ON VALUE N\"1\".", null)]
    [InlineData("01 W PIC ZZ9 VALUE N\"1\".", null)]
    [InlineData(null, "CLASS C IS N\"A\"")]
    [InlineData(null, "ALPHABET A IS B\"1\"")]
    [InlineData(null, "CURRENCY SIGN IS B\"1\"")]
    public void ALiteralTheEditionLacks_DrawsItsGateAlone_InADeclaration(string? entries, string? specialNames)
    {
        var diags = EditionHarness.GetDiagnostics(entries is not null ? Program(entries) : WithSpecialNames(specialNames!), 85);
        Assert.NotEmpty(diags);
        Assert.All(diags, d => Assert.Equal("COBOL0900", d.Code));
    }

    /// <summary>At COBOL-2002 the literal exists, and each rule the rows above stand down from is asked of it.</summary>
    [Theory]
    [InlineData("MOVE N\"A\" TO X.", null, null, "COBOL0819")]
    [InlineData("MOVE ALL B\"1\" TO N.", null, null, "COBOL0819")]
    [InlineData("IF X = B\"1\" DISPLAY \"Y\" END-IF.", null, null, "COBOL5995")]
    [InlineData("EVALUATE N WHEN N\"1\" THRU 5 CONTINUE END-EVALUATE.", null, null, "COBOL2107")]
    [InlineData("ADD B\"1\" TO N.", null, null, "COBOL0844")]
    [InlineData("STRING N\"A\" DELIMITED SIZE INTO X.", null, null, "COBOL2306")]
    [InlineData("UNSTRING X DELIMITED BY ALL B\"1\" INTO X.", null, null, "COBOL1651")]
    [InlineData("INITIALIZE X REPLACING ALPHANUMERIC BY N\"A\".", null, null, "COBOL2031")]
    [InlineData("CALL B\"1\".", null, null, "COBOL7736")]
    [InlineData(null, "01 W PIC 9(4) VALUE B\"1\".", null, "COBOL5982")]
    [InlineData(null, "01 W PIC ZZ9 VALUE N\"1\".", null, "COBOL5984")]
    [InlineData(null, null, "CLASS C IS N\"A\"", "COBOL1671")]
    [InlineData(null, null, "ALPHABET A IS B\"1\"", "COBOL1906")]
    [InlineData(null, null, "CURRENCY SIGN IS B\"1\"", "COBOL0892")]
    public void TheSameLiteral_BreaksItsOwnEditionsRule_At2002(string? statements, string? entries, string? specialNames, string code)
    {
        string source = statements is not null ? Program(LiteralWs, statements)
            : entries is not null ? Program(entries) : WithSpecialNames(specialNames!);
        Assert.Equal(code, Assert.Single(EditionHarness.GetDiagnostics(source, 2002)).Code);
    }
}
