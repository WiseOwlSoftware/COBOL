// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE VALUE-CLAUSE SYNTAX RULES THAT WERE SKIPPED PER FORMAT — one
/// family, four rules, each asked by the ONE screen its question belongs to, over every format the rule names:
/// <list type="bullet">
///   <item>§2023:13.16.3 SR10 — "The VALUE clause shall not be specified for data items of class index, message-tag,
///     object, or pointer." USAGE INDEX was the class the set missed, written or inherited (COBOL2168).</item>
///   <item>§2023:13.18.63.3 SR12 (format 1) and SR16 (format 2) — no VALUE in an entry that contains a REDEFINES
///     clause or is subordinate to one. The value was silently DISCARDED (COBOL2406).</item>
///   <item>§2023:13.18.63.3 SR25 — no format 3 VALUE subordinate to a CONSTANT RECORD entry (COBOL2406).</item>
///   <item>§2023:13.18.63.3 SR2/SR3 — ALL FORMATS: the range and sign of a numeric literal, which never reached a
///     level-88 (format 3) literal nor a report-section (format 4) one (COBOL1625).</item>
/// </list>
/// Every rejection has its OVER-REJECTION control beside it: each of these rules has a legal neighbour a careless
/// screen refuses (a level-88 under a REDEFINES entry, the redefined anchor's own VALUE, a CONSTANT RECORD's
/// format-1 content, the boundary literals of a range).
/// </summary>
public sealed class ValueClauseScreenTests
{
    private static string Prog(string id, string data, string body = "DISPLAY \"OK\"") => $$"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {{id}}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        {{data}}
        PROCEDURE DIVISION.
        MAIN.
            {{body}}
            STOP RUN.
        """;

    private static readonly int[] Post85 = [2002, 2014, 2023];

    /// <summary>The editions that have the CONSTANT RECORD clause, a COBOL-2014 introduction (VCR row 7.48): at 2002 it is COBOL0900, so a rule about its content does not apply there.</summary>
    private static readonly int[] WithConstantRecord = [2014, 2023];

    /// <summary>The sign rule, asked at every edition: until COBOL-2014 "the subject of the entry shall be a signed numeric data item"
    /// (§2002:13.16.61.2 SR3, §2014:13.18.63.2 SR3; at COBOL-85 §1985:VI.5.15.3 SR2), and COBOL-2023 adds "a numeric-edited data item with a
    /// representation of a sign" (§2023:13.18.63.3 SR3).</summary>
    private static void RejectsTheSign(string source)
    {
        Rejects(source, "requires a signed numeric subject", 85, 2002, 2014);
        Rejects(source, "requires a signed numeric or sign-bearing numeric-edited subject", 2023);
    }

    private static void Rejects(string source, string code, params int[] editions)
    {
        foreach (int ed in editions.Length == 0 ? EditionHarness.Editions : editions)
        {
            var (ok, errors, _) = EditionHarness.CompileFull(source, ed);
            Assert.False(ok, $"must be REJECTED at --std {ed}");
            EditionHarness.AssertHasDiagnostic(errors, code);
        }
    }

    private static void Accepts(string source, params int[] editions)
    {
        foreach (int ed in editions.Length == 0 ? EditionHarness.Editions : editions)
        {
            var (ok, errors, _) = EditionHarness.CompileFull(source, ed);
            Assert.True(ok, $"must COMPILE at --std {ed}; got:\n{string.Join("\n", errors)}");
        }
    }

    // ── §2023:13.16.3 SR10 — class index ─────────────────────────────────────────────────────────────────

    [Fact]
    public void IndexItem_WithValue_IsRejected_WrittenAndInherited()
    {
        Rejects(Prog("VCS515A", "77 I USAGE INDEX VALUE 7."), "COBOL2168");
        Rejects(Prog("VCS515B", "01 G.\n   05 I USAGE INDEX VALUE 1."), "COBOL2168");
        // §2023:13.18.60.4 GR1: the group's USAGE clause IS the elementary item's — the same class, the same rule.
        Rejects(Prog("VCS515C", "01 G USAGE INDEX.\n   05 A VALUE 1.\n   05 B."), "COBOL2168");
    }

    [Fact]
    public void IndexItem_WithoutValue_Compiles() =>
        Accepts(Prog("VCS515D", "01 G USAGE INDEX.\n   05 A.\n   05 B.\n77 I USAGE INDEX."));

    // ── §2023:13.18.63.3 SR12 / SR16 — REDEFINES ─────────────────────────────────────────────────────────

    [Fact]
    public void Value_InOrUnderARedefiningEntry_IsRejected_AtEveryEdition()
    {
        Rejects(Prog("VCS550A", "01 R.\n   05 A PIC X(4) VALUE \"AAAA\".\n   05 B REDEFINES A PIC X(4) VALUE \"ZZZZ\"."),
            "COBOL2406");
        Rejects(Prog("VCS550B", "01 A PIC X(4) VALUE \"AAAA\".\n01 B REDEFINES A PIC X(4) VALUE \"ZZZZ\"."),
            "COBOL2406");
        Rejects(Prog("VCS550C", "01 R.\n   05 A PIC X(4).\n   05 B REDEFINES A.\n      10 C.\n         15 E PIC X(2) VALUE \"ZZ\".\n      10 D PIC X(2)."),
            "COBOL2406");
        // A GROUP-level VALUE on the redefining entry is the same clause in the same entry.
        Rejects(Prog("VCS550D", "01 R.\n   05 A PIC X(4).\n   05 B REDEFINES A VALUE \"ZZZZ\".\n      10 C PIC X(2).\n      10 D PIC X(2)."),
            "COBOL2406");
    }

    [Fact]
    public void Format2Value_UnderARedefiningEntry_IsRejected_BySr16()
    {
        // Each edition's own rule: 2023 applies SR12 to format 2 by SR16; 2002 and 2014 state it once for formats 1 and 2
        // (§2002:13.16.61.2 SR10, §2014:13.18.63.2 SR11).
        foreach (var (edition, rule) in new[] { (2002, "§2002:13.16.61.2 SR10"), (2014, "§2014:13.18.63.2 SR11"), (2023, "§2023:13.18.63.3 SR12, applied to format 2 by SR16") })
            Rejects(Prog("VCS550E", "01 R.\n   05 A PIC X(6).\n   05 B REDEFINES A PIC X(2) OCCURS 3 VALUE \"ZZ\" FROM (1) TO (3)."),
                rule, edition);
        Rejects(Prog("VCS550F", "01 R.\n   05 A PIC X(6).\n   05 B REDEFINES A.\n      10 T PIC X(2) OCCURS 3 VALUE \"ZZ\" FROM (1) TO (3)."),
            "COBOL2406", Post85);
    }

    /// <summary>SR12 bars the redefinING entry and its subordinates — never the redefined anchor, never a level-88
    /// (SR24 imports SRs 10 and 17 into format 3, not SR12), never a REDEFINES entry with no VALUE, and never a
    /// later sibling that is not subordinate to the REDEFINES entry.</summary>
    [Fact]
    public void Sr12_Controls_Compile() =>
        Accepts(Prog("VCS550G",
            "01 R.\n   05 A PIC X(4) VALUE \"AAAA\".\n   05 B REDEFINES A PIC X(4).\n      88 BZ VALUE \"ZZZZ\".\n   05 C PIC X VALUE \"C\"."));

    // ── §2023:13.18.63.3 SR25 — CONSTANT RECORD ──────────────────────────────────────────────────────────

    [Fact]
    public void ConditionName_UnderAConstantRecord_IsRejected()
    {
        Rejects(Prog("VCS551A", "01 CR CONSTANT RECORD.\n   05 X PIC 9 VALUE 1.\n   88 F VALUE 1."), "COBOL2406", WithConstantRecord);
        Rejects(Prog("VCS551B", "01 CR CONSTANT RECORD.\n   05 H.\n      10 X PIC 9 VALUE 1.\n         88 F VALUE 1."),
            "COBOL2406", WithConstantRecord);
    }

    /// <summary>SR25 names formats 3, 4 and 5 only: the format-1 VALUEs that give a CONSTANT RECORD its content are
    /// what §2023:13.18.15 is for.</summary>
    [Fact]
    public void ConstantRecord_Format1Content_Compiles() =>
        Accepts(Prog("VCS551C", "01 CR CONSTANT RECORD.\n   05 X PIC 9 VALUE 7.\n   05 Y PIC X(2) VALUE \"AB\"."), WithConstantRecord);

    // ── §2023:13.18.63.3 SR2 / SR3 — ALL FORMATS: format 3 ───────────────────────────────────────────────

    [Fact]
    public void Level88Literal_OutsideTheConditionalVariablesRange_IsRejected()
    {
        Rejects(Prog("VCS586A", "01 W PIC 9(2).\n   88 C-BIG VALUE 12345."), "COBOL1625");
        Rejects(Prog("VCS586B", "01 W PIC 9(2).\n   88 C-R VALUE 1 THRU 12345."), "COBOL1625");
        RejectsTheSign(Prog("VCS586C", "01 W PIC 9(2).\n   88 C-N VALUE -1."));
        Rejects(Prog("VCS586D", "01 W PIC 9(2)V9.\n   88 C-F VALUE 1.25."), "COBOL1625");
        Rejects(Prog("VCS586E", "01 W PIC 9(2).\n   88 C-T VALUE 1 WHEN SET TO FALSE 500."), "COBOL1625", Post85);
    }

    [Fact]
    public void Level88Literal_AtTheRangeBoundaries_Compiles() =>
        Accepts(Prog("VCS586F", "01 W PIC S9(2)V9.\n   88 C-ALL VALUE -99.9 THRU 99.9.\n   88 C-Z VALUE 0.\n01 U PIC 9(2).\n   88 U-TOP VALUE 99."));

    /// <summary>A national or boolean literal for a subject of another class: the message cites the rule of the SUBJECT in the edition in
    /// force, SR2 of a numeric one and SR4 of an alphanumeric one. A numeric-edited subject has its own rules in COBOL-2023 (SR6, SR7);
    /// before it, its class is the one its usage gives it (SR4, or SR5 with usage national).</summary>
    [Theory]
    [InlineData("PIC 9(2)", "N\"12\"", "§2002:13.16.61.2 SR2", "§2014:13.18.63.2 SR2", "§2023:13.18.63.3 SR2")]
    [InlineData("PIC 9(2)", "B\"10\"", "§2002:13.16.61.2 SR2", "§2014:13.18.63.2 SR2", "§2023:13.18.63.3 SR2")]
    [InlineData("PIC X(2)", "N\"AB\"", "§2002:13.16.61.2 SR4", "§2014:13.18.63.2 SR4", "§2023:13.18.63.3 SR4")]
    [InlineData("PIC X(2)", "B\"10\"", "§2002:13.16.61.2 SR4", "§2014:13.18.63.2 SR4", "§2023:13.18.63.3 SR4")]
    [InlineData("PIC A(2)", "N\"AB\"", "§2002:13.16.61.2 SR4", "§2014:13.18.63.2 SR4", "§2023:13.18.63.3 SR4")]
    [InlineData("PIC XBX", "B\"101\"", "§2002:13.16.61.2 SR4", "§2014:13.18.63.2 SR4", "§2023:13.18.63.3 SR4")]
    [InlineData("PIC Z9", "B\"10\"", "§2002:13.16.61.2 SR4", "§2014:13.18.63.2 SR4", "§2023:13.18.63.3 SR6; §2023:13.18.63.3 SR7")]
    [InlineData("PIC Z9 USAGE NATIONAL", "B\"10\"", "§2002:13.16.61.2 SR5", "§2014:13.18.63.2 SR5", "§2023:13.18.63.3 SR6; §2023:13.18.63.3 SR7")]
    public void NationalOrBooleanLiteral_OfAnotherClass_CitesTheRuleOfTheSubject(string description, string literal, string y2002, string y2014, string y2023)
    {
        string source = Prog("VCS7893", $"01 W {description} VALUE {literal}.");
        Rejects(source, $"own category (ISO {y2002})", 2002);
        Rejects(source, $"own category (ISO {y2014})", 2014);
        Rejects(source, $"own category (ISO {y2023})", 2023);
    }

    // ── §2023:13.18.63.3 SR2 / SR3 / SR4 — ALL FORMATS: format 4, the report section ────────────

    private static string Report(string id, string entries) => $$"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {{id}}.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT PRT ASSIGN TO "vcsrpt.txt".
        DATA DIVISION.
        FILE SECTION.
        FD  PRT REPORT IS RP.
        REPORT SECTION.
        RD  RP PAGE LIMIT IS 10 LINES.
        01  DET TYPE DE.
            02  LINE PLUS 1.
        {{entries}}
        PROCEDURE DIVISION.
        MAIN.
            OPEN OUTPUT PRT.
            INITIATE RP.
            GENERATE DET.
            TERMINATE RP.
            CLOSE PRT.
            STOP RUN.
        """;

    [Fact]
    public void ReportLiteral_OutsideThePrintableItemsRange_IsRejected()
    {
        Rejects(Report("VCSR1", "        03  COLUMN 1 PIC 9(2) VALUE 12345."), "COBOL1625");
        RejectsTheSign(Report("VCSR2", "        03  COLUMN 1 PIC 9(2) VALUE -3."));
        // SR2's class half: before the funnel this leaked Roslyn CS0103 against the generated C#.
        Rejects(Report("VCSR3", "        03  COLUMN 1 PIC 9(2) VALUE \"AB\"."), "COBOL1657");
    }

    /// <summary>§2023:13.18.63.3 SR7 over a report item (format 4): the class of a character literal is the class the usage of the
    /// numeric-edited item gives it, whether the entry or its group writes the usage (§2002:13.16.61.2 SR4 and SR5, §2014:13.18.63.2 SR4 and
    /// SR5 state it by class), and SR5 sizes a national one. A literal of a repeating entry is asked like the first.</summary>
    [Theory]
    [InlineData("        03  COLUMN 1 PIC ZZ9 VALUE N\" 10\".", "COBOL5984")]
    [InlineData("        03  COLUMN 1 PIC ZZ9 VALUE ALL N\"1\".", "COBOL5984")]
    [InlineData("        03  COLUMN 1 PIC ZZ9 USAGE NATIONAL VALUE \" 10\".", "COBOL5984")]
    [InlineData("        03  USAGE NATIONAL.\n            04  COLUMN 1 PIC ZZ9 VALUE \" 10\".", "COBOL5984")]
    [InlineData("        03  COLUMNS 1 5 PIC ZZ9 VALUES \" 10\" N\" 20\".", "COBOL5984")]
    [InlineData("        03  COLUMN 1 PIC ZZ9 USAGE NATIONAL VALUE N\" 100\".", "COBOL0898")]
    public void ReportLiteral_OfTheOtherClass_OrTooLong_IsRejected(string entry, string code) =>
        Rejects(Report("VCSR5", entry), code, Post85);

    [Fact]
    public void ReportLiteral_OfTheClassOfTheEditedItem_Compiles() =>
        Accepts(Report("VCSR6",
            "        03  COLUMN 1 PIC ZZ9 VALUE \" 10\".\n        03  COLUMN 5 PIC ZZ9 USAGE NATIONAL VALUE N\" 10\".\n"
            + "        03  USAGE NATIONAL.\n            04  COLUMN 9 PIC ZZ9 VALUE ALL N\"1\"."), Post85);

    /// <summary>§2023:13.18.63.3 SR4, SR5 and SR7 speak of the "literals in the VALUE clause", so literal-4 of the FALSE phrase is held to the
    /// class of the conditional variable as literal-2 is: a numeric-edited item's by its usage, and an alphanumeric group's. The
    /// diagnostic names the level-88 entry.</summary>
    [Theory]
    [InlineData("01 X PIC ZZ9.\n   88 C VALUE \" 10\" WHEN SET TO FALSE N\" 20\".", "COBOL5984")]
    [InlineData("01 X PIC ZZ9 USAGE NATIONAL.\n   88 C VALUE N\" 10\" WHEN SET TO FALSE \" 20\".", "COBOL5984")]
    [InlineData("01 T TYPEDEF PIC ZZ9.\n   88 C VALUE \" 10\" WHEN SET TO FALSE N\" 20\".", "COBOL5984")]
    [InlineData("01 G.\n   88 C VALUE \"10\" WHEN SET TO FALSE 20.\n   05 X PIC X(2).", "COBOL1657")]
    [InlineData("01 G.\n   88 C VALUE \"10\" WHEN SET TO FALSE N\"20\".\n   05 X PIC X(2).", "COBOL0898")]
    public void FalseValue_OfTheOtherClass_IsRejected_AtItsEntry(string data, string code)
    {
        foreach (int ed in Post85)
        {
            var (ok, errors, _) = EditionHarness.CompileFull(Prog("VCSF1", data), ed);
            Assert.False(ok, $"must be REJECTED at --std {ed}");
            Assert.Contains("(6,4)", Assert.Single(errors, e => e.Code == code).ToString());
        }
    }

    [Fact]
    public void FalseValue_OfTheClassOfTheVariable_Compiles() =>
        Accepts(Prog("VCSF2", "01 X PIC ZZ9.\n   88 C VALUE \" 10\" WHEN SET TO FALSE \" 20\".\n01 Y PIC ZZ9 USAGE NATIONAL.\n"
            + "   88 D VALUE N\" 10\" WHEN SET TO FALSE N\" 20\".\n01 G.\n   88 E VALUE \"10\" WHEN SET TO FALSE \"20\".\n   05 Z PIC X(2)."), Post85);

    [Fact]
    public void ReportLiteral_InRange_Compiles() =>
        Accepts(Report("VCSR4",
            "        03  COLUMN 1 PIC 9(2) VALUE 99.\n        03  COLUMN 5 PIC S9(2) SIGN LEADING SEPARATE VALUE -3.\n        03  COLUMN 9 PIC X(3) VALUE \"XYZ\"."));
}
