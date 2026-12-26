// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>What a message says is so: it stands where the fault is, it cites the rule the program breaks in the edition compiled, and the way out it
/// names compiles (kb/Work PB9222, PB9223, PB9224).</summary>
public sealed class DiagnosticTruthTests
{
    private static (IReadOnlyList<string> Errors, IReadOnlyList<string> Warnings, bool Ok) Compile(string source, int edition, bool permissive = false)
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(source.ReplaceLineEndings("\n"), edition, permissive, format: InitialReferenceFormat.Free);
        return ([.. errors.Select(At)], [.. warnings.Select(At)], ok);

        static string At(Diagnostic diagnostic) =>
            Regex.Match(diagnostic.ToString(), @"\((\d+),(\d+)\): \w+ (COBOL\d+): (.*)$", RegexOptions.Singleline) is { Success: true } m
                ? $"{m.Groups[3].Value}@{m.Groups[1].Value},{m.Groups[2].Value} {m.Groups[4].Value}" : diagnostic.ToString();
    }

    /// <summary>The places of the errors, as <c>code@line,column</c>.</summary>
    private static string Places(string source, int edition, bool permissive = false) =>
        string.Join(" ", Compile(source, edition, permissive).Errors.Select(e => e.Split(' ')[0]));

    private static string Program(string statements) => "IDENTIFICATION DIVISION.\nPROGRAM-ID. T.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
        + "01 A PIC 9(4) VALUE 1.\n01 TB. 05 E PIC 9 OCCURS 5.\nPROCEDURE DIVISION.\nP1.\n" + statements;

    // ── The inline PERFORM (§2023:14.9.28.2 prints END-PERFORM outside brackets; the other scope terminators of these statements stand in brackets) ──

    /// <summary>The PERFORM that is not closed is named, never the period, the END-IF or the WHEN that is right.</summary>
    [Theory]
    [InlineData("IF A = 1\nPERFORM UNTIL A > 3\nADD 1 TO A\nEND-IF\nDISPLAY A.\nDISPLAY A.\nSTOP RUN.", "COBOL2996@10,1", "the 'END-IF' of the statement around it")]
    [InlineData("IF A = 1\nPERFORM 3 TIMES\nADD 1 TO A\nELSE\nDISPLAY A\nEND-IF.\nSTOP RUN.", "COBOL2996@10,1", "the 'ELSE' of the statement around it")]
    [InlineData("EVALUATE A\nWHEN 1\nPERFORM A TIMES\nADD 1 TO A\nWHEN 2\nDISPLAY A\nEND-EVALUATE.\nSTOP RUN.", "COBOL2996@11,1", "the 'WHEN' of the statement around it")]
    [InlineData("PERFORM 3 TIMES\nPERFORM 2 TIMES\nADD 1 TO A.\nSTOP RUN.", "COBOL2996@10,1", "the period that ends its sentence")]
    [InlineData("PERFORM 3 TIMES\nPERFORM 2 TIMES\nADD 1 TO A\nEND-PERFORM.\nSTOP RUN.", "COBOL2996@9,1", "the period that ends its sentence")]
    [InlineData("PERFORM 3 TIMES\nADD 1 TO A.\nDISPLAY A\nEND-PERFORM.\nSTOP RUN.", "COBOL2996@9,1", "the period that ends its sentence")]
    [InlineData("PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3\nIF A = 2 DISPLAY A ELSE DISPLAY \"B\".\nSTOP RUN.", "COBOL2996@9,1", "the period that ends its sentence")]
    [InlineData("PERFORM 3 TIMES\nADD 1 TO A\n", "COBOL2996@9,1", "the end of the source")]
    public void AnInlinePerformThatIsNotClosed_IsNamed(string statements, string expected, string before)
    {
        foreach (int edition in EditionHarness.Editions)
        {
            Assert.Equal($"{edition} {expected}", $"{edition} {Places(Program(statements), edition)}");
            Assert.Contains($"no END-PERFORM is written before {before}", Compile(Program(statements), edition).Errors[0]);
        }
    }

    /// <summary>A period ends an IF, an EVALUATE and a SEARCH that write no terminator, and an out-of-line PERFORM has none.</summary>
    [Theory]
    [InlineData("IF A = 1 DISPLAY A.\nSTOP RUN.")]
    [InlineData("EVALUATE A WHEN 1 DISPLAY A WHEN OTHER DISPLAY \"B\".\nSTOP RUN.")]
    [InlineData("PERFORM P2 3 TIMES.\nSTOP RUN.\nP2. ADD 1 TO A.")]
    [InlineData("PERFORM 3 TIMES IF A = 2 DISPLAY A ELSE DISPLAY \"B\" END-IF END-PERFORM.\nSTOP RUN.")]
    public void AStatementThatIsClosed_IsAccepted(string statements)
    {
        foreach (int edition in EditionHarness.Editions) Assert.Equal("", Places(Program(statements), edition));
    }

    // ── The parenthesis (§2023:8.3.5 SR4) ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>Each right parenthesis that closes nothing is one mistake, at its own place, and the statements after it are read.</summary>
    [Theory]
    [InlineData("COMPUTE A = A + 1) * 2.\nIF (A = 1)) DISPLAY A END-IF.\nSTOP RUN.", "COBOL2995@9,18 COBOL2995@10,11")]
    [InlineData("EVALUATE A\nWHEN (1))\nCOMPUTE A = (A + 1)))\nWHEN 2\nMOVE 2 TO A\nEND-EVALUATE.\nSTOP RUN.", "COBOL2995@10,9 COBOL2995@11,20 COBOL2995@11,21")]
    [InlineData("PERFORM P1).\nDISPLAY A).\nMOVE NOWHERE TO A.\nSTOP RUN.", "COBOL2995@9,11 COBOL2995@10,10")]
    public void ASurplusRightParenthesis_IsNamed(string statements, string expected)
    {
        foreach (int edition in EditionHarness.Editions)
            Assert.StartsWith($"{edition} {expected}", $"{edition} {Places(Program(statements), edition)}");
    }

    /// <summary>The rule is cited from the edition compiled.</summary>
    [Theory]
    [InlineData(85, "§1985:IV.4.2.1 SR4")]
    [InlineData(2002, "§2002:8.3.2 SR4")]
    [InlineData(2014, "§2014:8.3.2 SR4")]
    [InlineData(2023, "§2023:8.3.5 SR4")]
    public void ASurplusRightParenthesis_CitesTheEdition(int edition, string rule) =>
        Assert.Contains(rule, Assert.Single(Compile(Program("DISPLAY A).\nSTOP RUN."), edition).Errors));

    // ── A construct the edition lacks ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>PERFORM … UNTIL EXIT begins in COBOL-2023, whose rule excludes it beside VARYING. An edition without UNTIL EXIT has no such rule, so its
    /// gate is the one message.</summary>
    [Theory]
    [InlineData(2002, "COBOL0900@9,37")]
    [InlineData(2014, "COBOL0900@9,37")]
    [InlineData(2023, "COBOL2954@9,1")]
    public void AConstructTheEditionLacks_IsNotJudgedByTheRulesOfAnother(int edition, string expected) =>
        Assert.Equal(expected, Places(Program("PERFORM VARYING A FROM 1 BY 1 UNTIL EXIT\nEXIT PERFORM\nEND-PERFORM\nSTOP RUN."), edition));

    private const string MultipleFile = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. T.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT FS ASSIGN TO "FS1".
        I-O-CONTROL.
            MULTIPLE FILE TAPE CONTAINS NOSUCH FS.
        DATA DIVISION.
        FILE SECTION.
        FD FS.
        01 RS PIC X(10).
        PROCEDURE DIVISION.
        P1.
            STOP RUN.
        """;

    /// <summary>MULTIPLE FILE is a clause of COBOL-85 alone. Where it is removed its removal is the message; where it is accepted, at 85 or with
    /// <c>--permissive</c>, its own rule about the file-name stands.</summary>
    [Fact]
    public void ARemovedClause_IsJudgedByItsRulesOnlyWhereItIsAccepted()
    {
        Assert.StartsWith("COBOL1639@8,", Places(MultipleFile, 85));
        foreach (int edition in (int[])[2002, 2014, 2023])
        {
            Assert.Matches(@"^COBOL0902@8,\d+$", Places(MultipleFile, edition));
            Assert.Matches(@"^COBOL1639@8,\d+$", Places(MultipleFile, edition, permissive: true));
        }
    }

    /// <summary>A second mistake beside the gate's, by a rule of the edition compiled, is its own message.</summary>
    [Fact]
    public void AMistakeBesideAConstructTheEditionLacks_KeepsItsMessage() =>
        Assert.Equal("COBOL1639@9,17 COBOL0900@9,43", Places(Program("PERFORM VARYING NOWHERE FROM 1 BY 1 UNTIL EXIT\nEXIT PERFORM\nEND-PERFORM\nSTOP RUN."), 2014));

    /// <summary>FIND-STRING begins in COBOL-2023, and so do the rules about its arguments (§2023:15.37.3 AR1). The refusal stands at the function-identifier.</summary>
    [Fact]
    public void AFunctionTheEditionLacks_HasNoArgumentRules()
    {
        string source = Program("MOVE FUNCTION FIND-STRING(\"AB\" \"B\" \"X\") TO A.\nSTOP RUN.");
        foreach (int edition in (int[])[2002, 2014]) Assert.Equal($"{edition} COBOL1502@9,6", $"{edition} {Places(source, edition)}");
        Assert.StartsWith("COBOL1627@9,", Places(source, 2023));
    }

    // ── What --permissive accepts ───────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The message says that <c>--permissive</c> accepts the argument exactly when the program then compiles.</summary>
    [Theory]
    [InlineData("01 X PIC X(4) VALUE \"12\".\n01 N PIC S9(4).", "MOVE FUNCTION ABS(X) TO N.", true)]
    [InlineData("01 BT PIC 1(4) USAGE BIT.\n01 N PIC X(9).", "MOVE FUNCTION CONCAT((BT) \"A\") TO N.", false)]
    [InlineData("01 N PIC X(40).", "MOVE FUNCTION FORMATTED-CURRENT-DATE(20) TO N.", false)]
    [InlineData("01 P USAGE POINTER.\n01 N PIC S9(4).", "MOVE FUNCTION ABS(P) TO N.", false)]
    public void TheAdviceToUsePermissive_IsGivenWhereItCompiles(string data, string statement, bool accepted)
    {
        string source = $"IDENTIFICATION DIVISION.\nPROGRAM-ID. T.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n{data}\nPROCEDURE DIVISION.\nP1.\n{statement}\nSTOP RUN.";
        string error = Assert.Single(Compile(source, 2023).Errors);
        Assert.StartsWith("COBOL1627@", error);
        Assert.Equal(accepted, error.Contains("--permissive accepts", StringComparison.Ordinal));
        Assert.Equal(accepted, Compile(source, 2023, permissive: true).Ok);
    }

    // ── The rule a message names ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>"The TYPEDEF clause may be specified only in a data description entry whose level-number is 1 and for which the data-name format of the
    /// entry-name clause is specified."</summary>
    [Theory]
    [InlineData(2002, "§2002:13.14.2 SR14")]
    [InlineData(2014, "§2014:13.16.2 SR15")]
    [InlineData(2023, "§2023:13.16.3 SR15")]
    public void ATypedefWithoutAName_CitesTheRuleThatAsksForOne(int edition, string rule) =>
        Assert.Contains(rule, Assert.Single(Compile(
            "IDENTIFICATION DIVISION.\nPROGRAM-ID. T.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 FILLER TYPEDEF PIC X.\nPROCEDURE DIVISION.\nP1.\nSTOP RUN.",
            edition).Errors, e => e.StartsWith("COBOL1529@5,", StringComparison.Ordinal)));

    /// <summary>The archaic and obsolete lists of 2002 and 2014 name the move of these constants to NUMERIC items (§2002:G.1 item 2; §2014:F.1 item 2 and
    /// F.2 item 3); the prohibition of 2023 names numeric-edited items as well (§2023:14.9.25.3 SR5).</summary>
    [Theory]
    [InlineData("QUOTE")]
    [InlineData("HIGH-VALUE")]
    [InlineData("LOW-VALUE")]
    [InlineData("ALL \"X\"")]
    public void AFigurativeConstantMovedToANumericEditedItem_IsArchaicInNoEdition(string figurative)
    {
        static string Move(string constant, string picture) =>
            $"IDENTIFICATION DIVISION.\nPROGRAM-ID. T.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 R PIC {picture}.\nPROCEDURE DIVISION.\nP1.\nMOVE {constant} TO R.\nSTOP RUN.";
        foreach (int edition in (int[])[2002, 2014])
        {
            Assert.Contains(Compile(Move(figurative, "999"), edition).Warnings, w => w.StartsWith("COBOL0903@8,", StringComparison.Ordinal));
            var edited = Compile(Move(figurative, "ZZ9"), edition);
            Assert.True(edited.Ok);
            Assert.DoesNotContain(edited.Warnings, w => w.StartsWith("COBOL0903@", StringComparison.Ordinal));
        }
        Assert.Matches(@"^COBOL0902@8,\d+$", Places(Move(figurative, "ZZ9"), 2023));
        Assert.Contains("to a numeric-edited item was removed in COBOL-2023", Assert.Single(Compile(Move(figurative, "ZZ9"), 2023).Errors));
    }
}
