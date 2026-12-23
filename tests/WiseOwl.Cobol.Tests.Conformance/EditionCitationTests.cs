// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// kb/Work PB4950 and the notes it gathered: at <c>--std 85</c> a refusal names the rule of the 1985 text, and one fault draws one
/// verdict. Each expected citation was checked with <c>python scripts/spec/cite.py --check</c> on the words the case's comment
/// quotes; the counts are the rule's, one fault in each program.
/// </summary>
public sealed class EditionCitationTests
{
    private static string Program(string environment, string data, string procedure) => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. ECT.
               ENVIRONMENT DIVISION.
        {environment}
               DATA DIVISION.
        {data}
               PROCEDURE DIVISION.
               MAIN-P.
        {procedure}
                   STOP RUN.
        """;

    /// <summary>One construct valid in every edition, refused under each with its own edition's rule (PB4950's planted case):
    /// SEARCH ALL of a table with no KEY phrase. §1985:VI.6.22.3 SR1 "The description of identifier-1 in format 2 must also
    /// contain the KEY IS phrase in its OCCURS clause"; §2002:14.8.34.2 SR5 and §2014:14.9.34.2 SR5 "shall contain the KEY
    /// phrase"; §2023:14.9.37.3 SR7.</summary>
    [Theory]
    [InlineData(85, "§1985:VI.6.22.3 SR1", "§2023:")]
    [InlineData(2002, "ISO §2002:14.8.34.2 SR5", "§1985:")]
    [InlineData(2014, "ISO §2014:14.9.34.2 SR5", "§1985:")]
    [InlineData(2023, "ISO §2023:14.9.37.3 SR7", "§1985:")]
    public void SearchAllWithoutKey_CitesTheRuleOfTheEditionInForce(int edition, string cites, string never)
    {
        string source = Program("",
            """
                   WORKING-STORAGE SECTION.
                   01  T.
                       05 E OCCURS 5 INDEXED BY IX PIC 9.
            """,
            """
                       SEARCH ALL E AT END DISPLAY "NONE"
                           WHEN E (IX) = 1 DISPLAY "ONE".
            """);
        var (ok, errors) = EditionHarness.Compile(source, edition);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL1964", StringComparison.Ordinal));
        Assert.Contains(cites, error, StringComparison.Ordinal);
        Assert.DoesNotContain(never, error, StringComparison.Ordinal);
    }

    /// <summary>The MOVE validity a clause of the VALIDATE facility asks is refused with that clause's rule in the text in force: a numeric
    /// operand and an alphabetic item (§2023:14.9.25.3 SR10, Table 16). DEFAULT §2023:13.18.17.3 SR2 and VALIDATE-STATUS §2023:13.18.62.3 SR1
    /// "shall be valid as a sending operand for a MOVE statement"; DESTINATION §2023:13.18.18.3 SR1 "a syntactically correct MOVE statement
    /// results".</summary>
    [Theory]
    [InlineData(2002, "05 B PIC AA DEFAULT IS 12.", "ISO §2002:13.16.16.2 SR2")]
    [InlineData(2014, "05 B PIC AA DEFAULT IS 12.", "ISO §2014:13.18.17.2 SR2")]
    [InlineData(2023, "05 B PIC AA DEFAULT IS 12.", "ISO §2023:13.18.17.3 SR2")]
    [InlineData(2002, "05 B PIC 99 DESTINATION IS D.", "ISO §2002:13.16.17.2 SR1")]
    [InlineData(2014, "05 B PIC 99 DESTINATION IS D.", "ISO §2014:13.18.18.2 SR1")]
    [InlineData(2023, "05 B PIC 99 DESTINATION IS D.", "ISO §2023:13.18.18.3 SR1")]
    [InlineData(2002, "05 B PIC AA VALIDATE-STATUS IS 12 WHEN ERROR FOR A.", "ISO §2002:13.16.60.2 SR1")]
    [InlineData(2014, "05 B PIC AA VALIDATE-STATUS IS 12 WHEN ERROR FOR A.", "ISO §2014:13.18.62.2 SR1")]
    [InlineData(2023, "05 B PIC AA VALIDATE-STATUS IS 12 WHEN ERROR FOR A.", "ISO §2023:13.18.62.3 SR1")]
    public void ImplicitMoveOfAValidateClause_CitesTheRuleOfTheEditionInForce(int edition, string entry, string cites)
    {
        string source = Program("",
            $"""
                   WORKING-STORAGE SECTION.
                   01  D PIC AA.
                   01  G.
                       05 A PIC XX.
                       {entry}
            """,
            """
                       VALIDATE G.
            """);
        var (ok, errors) = EditionHarness.Compile(source, edition);
        Assert.False(ok);
        string error = Assert.Single(errors);
        Assert.Contains("COBOL0819", error, StringComparison.Ordinal);
        Assert.Contains($"({cites})", error, StringComparison.Ordinal);
    }

    /// <summary>A function-identifier in SEND WITH at 85 is one fault (COBOL-85 has no function-identifier
    /// outside an arithmetic expression, §1985:IV.4.3.8.3.3 SR4), so the operand draws the placement refusal alone and not
    /// also SR2's "one-character integer" (§1985:XIV.3.6.3 SR2).</summary>
    [Fact]
    public void SendWithFunctionIdentifier_At85_IsOneVerdict()
    {
        string source = Program("",
            """
                   WORKING-STORAGE SECTION.
                   COMMUNICATION SECTION.
                   CD CO FOR OUTPUT
                       DESTINATION COUNT IS DC
                       ERROR KEY IS EK
                       SYMBOLIC DESTINATION IS SY.
            """,
            """
                       SEND CO FROM EK WITH FUNCTION LENGTH(SY).
            """);
        var (ok, errors) = EditionHarness.Compile(source, 85);
        Assert.False(ok);
        string error = Assert.Single(errors);
        Assert.Contains("COBOL0900", error, StringComparison.Ordinal);
    }

    /// <summary>A 19-digit VALUE literal at 85 is refused as a literal (§1985:IV.4.2.2.2.2 "The implementor
    /// must allow for numeric literals of 1 through 18 digits in length", this compiler's limit there: COBOL0802), and the
    /// VALUE clause's PICTURE range is not asked of it as well.</summary>
    [Fact]
    public void OverlongValueLiteral_At85_IsOneVerdict()
    {
        string source = Program("",
            """
                   WORKING-STORAGE SECTION.
                   01  A PIC 9(5) VALUE 1234567890123456789.
            """,
            """
                       DISPLAY A.
            """);
        var (ok, errors) = EditionHarness.Compile(source, 85);
        Assert.False(ok);
        string error = Assert.Single(errors);
        Assert.Contains("COBOL0802", error, StringComparison.Ordinal);
    }

    /// <summary>A literal written as SOURCE-COMPUTER's computer-name reads as an unrecognized paragraph,
    /// which heads no area-A item, so no area-A message (COBOL3734) joins it, and it is refused as what the user wrote, a
    /// computer-name that is no system-name (COBOL7654), not as "a paragraph of the CONFIGURATION SECTION" (COBOL1971).</summary>
    [Fact]
    public void LiteralComputerName_At85_IsOneVerdict()
    {
        string source = Program(
            """
                   CONFIGURATION SECTION.
                   SOURCE-COMPUTER. "ABC".
            """, "", """
                       DISPLAY "X".
            """);
        var (ok, errors) = EditionHarness.Compile(source, 85);
        Assert.False(ok);
        string error = Assert.Single(errors);
        Assert.Contains("COBOL7654", error, StringComparison.Ordinal);
        Assert.Contains("computer-name-1 stands", error, StringComparison.Ordinal);
        Assert.Contains("§1985:VI.4.3.3 SR1", error, StringComparison.Ordinal);
    }

    /// <summary>LINAGE-COUNTER OF a file of the containing program that is not GLOBAL names a file this program
    /// cannot reference; the message says that, citing the 1985 rule of local names (§1985:II.6.2.1 "A local name, however,
    /// may be used only to refer to the object with which it is associated from within the program in which the local name
    /// is declared"), and not that the file lacks the LINAGE clause it has.</summary>
    [Fact]
    public void LinageCounterOfALocalFileOfTheContainer_At85_SaysItIsNotVisible()
    {
        string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. OUTER.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT F ASSIGN TO "ECTF.TXT".
                   DATA DIVISION.
                   FILE SECTION.
                   FD  F LINAGE IS 10 LINES.
                   01  FR PIC X(10).
                   PROCEDURE DIVISION.
                   P0.
                       CALL "INNER".
                       STOP RUN.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. INNER.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  N PIC 99.
                   PROCEDURE DIVISION.
                   P1.
                       MOVE LINAGE-COUNTER OF F TO N.
                       EXIT PROGRAM.
                   END PROGRAM INNER.
                   END PROGRAM OUTER.
            """;
        var (ok, errors) = EditionHarness.Compile(source, 85);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL0863", StringComparison.Ordinal));
        Assert.Contains("names no file this program can reference", error, StringComparison.Ordinal);
        Assert.Contains("§1985:II.6.2.1", error, StringComparison.Ordinal);
    }

    /// <summary>PAGE-COUNTER OF a report of the containing program that is not GLOBAL
    /// names a report this program cannot reference; the message says that and cites the rule of local names of the edition in
    /// force, and not that the qualifier fails to name a report description entry it does name.</summary>
    [Theory]
    [InlineData(85, "§1985:II.6.2.1")]
    [InlineData(2002, "§2002:8.4.5.1.1")]
    [InlineData(2014, "§2014:8.4.5.1.1")]
    [InlineData(2023, "§2023:8.4.6.2.2")]
    public void PageCounterOfALocalReportOfTheContainer_SaysItIsNotVisible(int std, string rule)
    {
        string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. OUTER.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT RPT-F ASSIGN TO "ECTR.TXT".
                   DATA DIVISION.
                   FILE SECTION.
                   FD  RPT-F REPORT IS R1.
                   REPORT SECTION.
                   RD  R1 PAGE LIMIT IS 20 LINES.
                   01  TYPE DETAIL LINE PLUS 1.
                       05  COLUMN 1 PIC X(3) VALUE "ABC".
                   PROCEDURE DIVISION.
                   P0.
                       CALL "INNER".
                       STOP RUN.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. INNER.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  N PIC 99.
                   PROCEDURE DIVISION.
                   P1.
                       MOVE PAGE-COUNTER OF R1 TO N.
                       EXIT PROGRAM.
                   END PROGRAM INNER.
                   END PROGRAM OUTER.
            """;
        var (ok, errors) = EditionHarness.Compile(source, std);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL2729", StringComparison.Ordinal));
        Assert.Contains("names no report this program can reference", error, StringComparison.Ordinal);
        Assert.Contains(rule, error, StringComparison.Ordinal);
        Assert.DoesNotContain("the qualifier shall name a report", error, StringComparison.Ordinal);
    }

    /// <summary>LINE-COUNTER and PAGE-COUNTER OF a FILE-name draw COBOL2729 worded as "a file-name cannot qualify
    /// the counter; only a report-name can" (§1985:XIII.3.5.3 SR3 at 85, the edition's qualification rule otherwise), never the
    /// GLOBAL report-scope explanation.</summary>
    [Theory]
    [InlineData(85, "LINE-COUNTER", "§1985:XIII.3.5.3 SR3")]
    [InlineData(85, "PAGE-COUNTER", "§1985:XIII.3.5.3 SR3")]
    [InlineData(2023, "LINE-COUNTER", "§2023:8.4.2.2.3 SR9")]
    [InlineData(2023, "PAGE-COUNTER", "§2023:8.4.2.2.3 SR10")]
    public void CounterOfAFileName_SaysOnlyAReportNameQualifies(int std, string counter, string rule)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB6713.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT RPT-F ASSIGN TO "ECTR.TXT".
                   DATA DIVISION.
                   FILE SECTION.
                   FD  RPT-F REPORT IS R1.
                   REPORT SECTION.
                   RD  R1 PAGE LIMIT IS 20 LINES.
                   01  D1 TYPE DETAIL LINE PLUS 1.
                       02  COLUMN 1 PIC 99 SOURCE {counter} OF RPT-F.
                   PROCEDURE DIVISION.
                       STOP RUN.
            """;
        var (ok, errors) = EditionHarness.Compile(source, std);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL2729", StringComparison.Ordinal));
        Assert.Contains("is declared as a file-name", error, StringComparison.Ordinal);
        Assert.Contains("and only a report-name can qualify " + counter, error, StringComparison.Ordinal);
        Assert.Contains(rule, error, StringComparison.Ordinal);
        Assert.DoesNotContain("GLOBAL", error, StringComparison.Ordinal);
    }

    /// <summary>LINE-COUNTER OF a visible data-name, condition-name, index-name or
    /// paragraph-name says only a report-name qualifies the counter, never the GLOBAL report-scope explanation.</summary>
    [Theory]
    [InlineData(85, "WS-X", "a data item")]
    [InlineData(2023, "WS-X", "a data item")]
    [InlineData(2023, "WS-C", "a condition-name")]
    [InlineData(2023, "IX-1", "an index-name")]
    [InlineData(85, "MAIN-PARA", "a procedure-name")]
    [InlineData(2023, "MAIN-PARA", "a procedure-name")]
    public void CounterOfAVisibleNonReportName_SaysOnlyAReportNameQualifies(int std, string qualifier, string kind)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB6762.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  WS-X PIC 9 VALUE 0.
                       88  WS-C VALUE 1.
                   01  WS-T.
                       02  WS-E PIC 9 OCCURS 3 INDEXED BY IX-1.
                   REPORT SECTION.
                   RD  R1 PAGE LIMIT IS 20 LINES.
                   01  D1 TYPE DETAIL LINE PLUS 1.
                       02  COLUMN 1 PIC 99 SOURCE WS-X.
                   PROCEDURE DIVISION.
                   MAIN-PARA.
                       MOVE LINE-COUNTER OF {qualifier} TO WS-X.
                       STOP RUN.
            """;
        var (ok, errors) = EditionHarness.Compile(source, std);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL2729", StringComparison.Ordinal));
        Assert.Contains($"is declared as {kind}", error, StringComparison.Ordinal);
        Assert.Contains("and only a report-name can qualify LINE-COUNTER", error, StringComparison.Ordinal);
        Assert.DoesNotContain("GLOBAL", error, StringComparison.Ordinal);
    }

    /// <summary>The same wrong-kind explanation when the counter is written in a REPORT SECTION clause, which binds
    /// once the procedure-names are collected: a paragraph-name or section-name qualifier is "a procedure-name", never the GLOBAL
    /// report-scope explanation.</summary>
    [Theory]
    [InlineData(85, "LINE-COUNTER", "MAIN-PARA")]
    [InlineData(85, "PAGE-COUNTER", "MAIN-SEC")]
    [InlineData(2023, "LINE-COUNTER", "MAIN-SEC")]
    [InlineData(2023, "PAGE-COUNTER", "MAIN-PARA")]
    public void CounterOfAProcedureNameInAReportClause_SaysOnlyAReportNameQualifies(int std, string counter, string qualifier)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB6772.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  WS-X PIC 9 VALUE 0.
                   REPORT SECTION.
                   RD  R1 PAGE LIMIT IS 20 LINES.
                   01  D1 TYPE DETAIL LINE PLUS 1.
                       02  COLUMN 1 PIC 99 SOURCE {counter} OF {qualifier}.
                   PROCEDURE DIVISION.
                   MAIN-SEC SECTION.
                   MAIN-PARA.
                       MOVE 1 TO WS-X.
                       STOP RUN.
            """;
        var (ok, errors) = EditionHarness.Compile(source, std);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL2729", StringComparison.Ordinal));
        Assert.Contains("is declared as a procedure-name", error, StringComparison.Ordinal);
        Assert.Contains("and only a report-name can qualify " + counter, error, StringComparison.Ordinal);
        Assert.DoesNotContain("GLOBAL", error, StringComparison.Ordinal);
    }

    /// <summary>LINAGE-COUNTER OF a REPORT-name or a DATA-name draws COBOL0863 worded as "a report-name (data-name)
    /// cannot qualify LINAGE-COUNTER; only a file-name whose entry has a LINAGE clause can", never the GLOBAL file-scope explanation.</summary>
    [Theory]
    [InlineData(85, "R1", "a report-name")]
    [InlineData(2023, "R1", "a report-name")]
    [InlineData(85, "WS-X", "a data item")]
    [InlineData(2023, "WS-X", "a data item")]
    [InlineData(85, "WS-C", "a condition-name")]
    [InlineData(2023, "WS-C", "a condition-name")]
    [InlineData(85, "IX-1", "an index-name")]
    [InlineData(2023, "IX-1", "an index-name")]
    [InlineData(85, "MAIN-PARA", "a procedure-name")]
    [InlineData(2023, "MAIN-PARA", "a procedure-name")]
    [InlineData(85, "SEC-1", "a procedure-name")]
    [InlineData(2023, "SEC-1", "a procedure-name")]
    public void LinageCounterOfAWrongKindOfName_SaysOnlyAFileNameQualifies(int std, string qualifier, string kind)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB6751.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT P1 ASSIGN TO "ECTR1.TXT".
                       SELECT P2 ASSIGN TO "ECTR2.TXT".
                   DATA DIVISION.
                   FILE SECTION.
                   FD  P1 REPORT IS R1.
                   FD  P2 LINAGE IS 10 LINES.
                   01  P2-REC PIC X(10).
                   WORKING-STORAGE SECTION.
                   01  WS-X PIC 9 VALUE 0.
                       88  WS-C VALUE 1.
                   01  WS-T.
                       02  WS-E PIC 9 OCCURS 3 INDEXED BY IX-1.
                   REPORT SECTION.
                   RD  R1 PAGE LIMIT IS 20 LINES.
                   01  D1 TYPE DETAIL LINE PLUS 1.
                       02  COLUMN 1 PIC 99 SOURCE WS-X.
                   PROCEDURE DIVISION.
                   SEC-1 SECTION.
                   MAIN-PARA.
                       MOVE LINAGE-COUNTER OF {qualifier} TO WS-X.
                       STOP RUN.
            """;
        var (ok, errors) = EditionHarness.Compile(source, std);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL0863", StringComparison.Ordinal));
        Assert.Contains($"is declared as {kind}", error, StringComparison.Ordinal);
        Assert.Contains("and only the file-name of a file", error, StringComparison.Ordinal);
        Assert.DoesNotContain("GLOBAL", error, StringComparison.Ordinal);
    }

    /// <summary>The programs each refused at every edition by one code, each citing at 85 the rule of the 1985 text and not
    /// another edition's rule (or the wrong 1985 module). Keyed by a name; the source is in <see cref="Pb6010Source"/>.</summary>
    public static TheoryData<string, string, string, string> Pb6010Cases => new()
    {
        // §1985:X.4.6.3 SR1 "The GLOBAL clause may be specified only in data description entries whose level-number is 01 in
        // the File Section or the Working-Storage Section, file description entries, or report description entries."
        { "cd-record-global", "COBOL2404", "§1985:X.4.6.3 SR1", "§1985:X.4.3.3 SR4" },
        // §1985:IX.4.8.3 SR1 (the indexed I-O module's USE) "A USE statement, when present, must immediately follow a section
        // header in the declaratives portion of the Procedure Division".
        { "use-outside-indexed", "COBOL2377", "§1985:IX.4.8.3 SR1", "§1985:VII.4.6.3" },
        // §1985:VI.4.5.4 GR4: alphabet-name-1 referenced "in the COLLATING SEQUENCE phrase of a SORT or MERGE statement".
        { "sort-collating-not-alphabet", "COBOL5989", "§1985:VI.4.5.4 GR4", "§2023:" },
        // §1985:XIII.3.19.3 SR1 "If identifier-1 is defined in the Report Section, identifier-1 must reference a sum counter."
        { "sum-page-counter", "COBOL9504", "§1985:XIII.3.19.3 SR1", "§2023:" },
        // §1985:X.4.6.3 SR1, the edition gate's relaxation row linkage-global-2002 (rule1985).
        { "linkage-global", "COBOL0900", "§1985:X.4.6.3 SR1", "§2023:" },
        // The areas rows (COBOL3734/3735) are asked of the registry itself, ConstructRegistryDriftTests
        // .EveryRelaxationRow_CitesIts1985RuleAt85: this harness compiles no fixed-form area check.
    };

    private static string Pb6010Source(string name) => name switch
    {
        "cd-record-global" => Program("", """
                   COMMUNICATION SECTION.
                   CD  CDIN FOR INPUT
                       SYMBOLIC QUEUE IS IN-QUEUE
                       MESSAGE COUNT IS IN-COUNT.
                   01  CDIN-REC GLOBAL PIC X(87).
            """, """
                       DISPLAY "X".
            """),
        "use-outside-indexed" => """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. ECTU.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT IX ASSIGN TO "ECTIX"
                           ORGANIZATION IS INDEXED
                           ACCESS MODE IS RANDOM
                           RECORD KEY IS K.
                   DATA DIVISION.
                   FILE SECTION.
                   FD  IX.
                   01  IX-REC.
                       05  K PIC X(4).
                   PROCEDURE DIVISION.
                   MAIN-P.
                       USE AFTER STANDARD EXCEPTION PROCEDURE ON IX.
                       STOP RUN.
            """,
        "sort-collating-not-alphabet" => """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. ECTS.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT SF ASSIGN TO "ECTSF".
                   DATA DIVISION.
                   FILE SECTION.
                   SD  SF.
                   01  SR.
                       05  SK PIC X(4).
                   PROCEDURE DIVISION.
                   MAIN-P.
                       SORT SF ON ASCENDING KEY SK COLLATING SEQUENCE IS ALPH
                           INPUT PROCEDURE IS IN-P OUTPUT PROCEDURE IS OUT-P.
                       STOP RUN.
                   IN-P.
                       EXIT.
                   OUT-P.
                       EXIT.
            """,
        "sum-page-counter" => """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. ECTR.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT PRT ASSIGN TO "ECTRF".
                   DATA DIVISION.
                   FILE SECTION.
                   FD  PRT REPORT IS R-1.
                   WORKING-STORAGE SECTION.
                   01  W PIC X VALUE "A".
                   REPORT SECTION.
                   RD  R-1 CONTROL IS FINAL
                       PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
                       LAST DETAIL 15 FOOTING 18.
                   01  DE-1 TYPE DE LINE PLUS 1.
                       02  COLUMN 1 PIC X SOURCE W.
                   01  CF-1 TYPE CF FINAL LINE PLUS 1.
                       02  SC COLUMN 1 PIC 99 SUM PAGE-COUNTER.
                   PROCEDURE DIVISION.
                   MAIN-P.
                       STOP RUN.
            """,
        "linkage-global" => """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. ECTL.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01  L PIC X GLOBAL.
                   PROCEDURE DIVISION USING L.
                   MAIN-P.
                       EXIT PROGRAM.
            """,
        _ => throw new ArgumentOutOfRangeException(nameof(name), name, "no such PB6010 program"),
    };

    /// <summary>At <c>--std 85</c> each refusal cites the rule of the 1985 text (the module of the file it names,
    /// for a USE), never another edition's clause; from 2002 the same refusal cites the 2023 rule it always did.</summary>
    [Theory]
    [MemberData(nameof(Pb6010Cases))]
    public void Pb6010Refusal_At85_CitesThe1985Rule(string name, string code, string cites, string never)
    {
        var (ok, errors) = EditionHarness.Compile(Pb6010Source(name), 85);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains(code, StringComparison.Ordinal) && e.Contains("§1985:", StringComparison.Ordinal)
            || e.Contains(code, StringComparison.Ordinal) && e.Contains(never, StringComparison.Ordinal));
        Assert.Contains(cites, error, StringComparison.Ordinal);
        Assert.DoesNotContain(never, error, StringComparison.Ordinal);
    }

    /// <summary>An out-of-order comment-entry paragraph is quoted by its header as written, never with the
    /// period the reference-format conversion writes for its discarded entry (<c>'AUTHOR. .'</c>).</summary>
    [Fact]
    public void OutOfOrderCommentParagraph_At85_IsQuotedByItsHeader()
    {
        string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. ECTC.
                   DATE-WRITTEN. 1985-01-01.
                   AUTHOR. A WRITER.
                   PROCEDURE DIVISION.
                   MAIN-P.
                       STOP RUN.
            """;
        var (ok, errors) = EditionHarness.Compile(source, 85);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL2987", StringComparison.Ordinal));
        Assert.Contains("'AUTHOR.' is written after 'DATE-WRITTEN.'", error, StringComparison.Ordinal);
        Assert.DoesNotContain(". .'", error, StringComparison.Ordinal);
    }

    /// <summary>kb/Work PB7482: the SPECIAL-NAMES clauses are written in the sequence the edition's OWN general format
    /// prints, since no syntax rule of the paragraph frees it — §1985:IV.2.1 "Clauses must be written in the sequence given
    /// in the general formats"; §2002:5.1, §2014:5.2 and §2023:5.2.1 "shall be written in the compilation group in the
    /// sequence given in the general format, unless otherwise specified by the rules of that format". The 1985
    /// (§1985:VI.4.5.2) and 2002 (§2002:12.2.6.1) figures print the switch-name entry FIRST; the 2014 (§2014:12.3.6.1)
    /// and 2023 (§2023:12.3.7.2) figures print it after DECIMAL-POINT. So a switch entry written before DECIMAL-POINT is
    /// legal at 85 and 2002 alone and one written after it at 2014 and 2023 alone, and each refusal is ONE COBOL2987, at
    /// the clause written too late, citing that edition's figure and sequence rule.</summary>
    [Theory]
    [InlineData(85, "§1985:VI.4.5.2's general format", "(§1985:IV.2.1)")]
    [InlineData(2002, "ISO §2002:12.2.6.1's general format", "(§2002:5.1)")]
    [InlineData(2014, "ISO §2014:12.3.6.1's general format", "(§2014:5.2)")]
    [InlineData(2023, "ISO §2023:12.3.7.2's general format", "(§2023:5.2.1)")]
    public void SpecialNamesSwitchEntry_TakesItsOwnEditionsPlace(int edition, string figure, string sequenceRule)
    {
        string switchFirst = Program("""
                   CONFIGURATION SECTION.
                   SPECIAL-NAMES.
                       SWITCH-1 IS PB-SW
                       DECIMAL-POINT IS COMMA.
            """, "", "");
        string switchLast = Program("""
                   CONFIGURATION SECTION.
                   SPECIAL-NAMES.
                       DECIMAL-POINT IS COMMA
                       SWITCH-1 IS PB-SW.
            """, "", "");
        bool firstIsLegal = edition < 2014;
        var (legalOk, legalErrors) = EditionHarness.Compile(firstIsLegal ? switchFirst : switchLast, edition);
        Assert.True(legalOk, string.Join("\n", legalErrors));
        var (ok, errors) = EditionHarness.Compile(firstIsLegal ? switchLast : switchFirst, edition);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL2987", StringComparison.Ordinal));
        string late = firstIsLegal ? "'SWITCH-1 IS PB-SW' is written after 'DECIMAL-POINT IS COMMA'"
                                   : "'DECIMAL-POINT IS COMMA' is written after 'SWITCH-1 IS PB-SW'";
        Assert.Contains(late, error, StringComparison.Ordinal);
        Assert.Contains(figure, error, StringComparison.Ordinal);
        Assert.Contains(sequenceRule, error, StringComparison.Ordinal);
    }

    /// <summary>A reserved word written where computer-name-1 stands is the name written as something that
    /// is none (COBOL7654), at every edition, citing the computer-name rule and the reserved-word rule of the edition in force:
    /// §1985:VI.4.4.3 SR1 / §1985:VI.4.3.3 SR1 "Computer-name is a system-name" and §1985:III.2 (a reserved word "must not appear
    /// in the program as user-defined words or system-names"); §2023:8.3.2.1 SR1 "Reserved words shall not be used as
    /// user-defined words or system-names".</summary>
    [Theory]
    [InlineData("OBJECT-COMPUTER. GLOBAL.", 85, "§1985:VI.4.4.3 SR1", "§1985:III.2")]
    [InlineData("SOURCE-COMPUTER. MERGE.", 85, "§1985:VI.4.3.3 SR1", "§1985:III.2")]
    [InlineData("OBJECT-COMPUTER. GLOBAL.", 2023, "§2023:8.3.2.3.1", "§2023:8.3.2.1 1)")]
    [InlineData("SOURCE-COMPUTER. MERGE.", 2023, "§2023:8.3.2.3.1", "§2023:8.3.2.1 1)")]
    public void ReservedWordAsComputerName_IsNoSystemName(string paragraph, int edition, string computerNameRule, string reservedRule)
    {
        string source = Program($"""
                   CONFIGURATION SECTION.
                   {paragraph}
            """, "", """
                       DISPLAY "X".
            """);
        var (ok, errors) = EditionHarness.Compile(source, edition);
        Assert.False(ok);
        string error = Assert.Single(errors);
        Assert.Contains("COBOL7654", error, StringComparison.Ordinal);
        Assert.Contains("computer-name-1 stands", error, StringComparison.Ordinal);
        Assert.Contains(computerNameRule, error, StringComparison.Ordinal);
        Assert.Contains(reservedRule, error, StringComparison.Ordinal);
    }

    /// <summary>A paragraph qualified by a section-name declared twice, under both of which the paragraph
    /// lies, is a nonunique reference no qualifier separates; the refusal names the qualification rule of the edition in force:
    /// §1985:IV.4.3.8.1 SRL2.1 "uniqueness must be established through a sequence of qualifiers which precludes any ambiguity of
    /// reference"; §2002:8.4.1.1.2 SR1 and §2014:8.4.1.1.2 SR1 "uniqueness shall be established through a sequence of qualifiers
    /// that precludes any ambiguity of reference"; §2023:8.4.2.2.3 SR1 the same words. Each checked with cite.py --check.</summary>
    [Theory]
    [InlineData(85, "§1985:IV.4.3.8.1 SRL2.1", "§2023:")]
    [InlineData(2002, "§2002:8.4.1.1.2 SR1", "§2023:")]
    [InlineData(2014, "§2014:8.4.1.1.2 SR1", "§2023:")]
    [InlineData(2023, "§2023:8.4.2.2.3 SR1", "§1985:")]
    public void ParagraphQualifiedByADuplicatedSection_CitesTheRuleOfTheEditionInForce(int std, string cites, string never)
    {
        string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. ECTQ.
                   PROCEDURE DIVISION.
                   S0 SECTION.
                   P0.
                       PERFORM P2 OF S1.
                       STOP RUN.
                   S1 SECTION.
                   P2.
                       DISPLAY "S1 P2".
                   S1 SECTION.
                   P2.
                       DISPLAY "S1B P2".
            """;
        var (ok, errors) = EditionHarness.Compile(source, std);
        Assert.False(ok);
        string error = Assert.Single(errors, e => e.Contains("COBOL2121", StringComparison.Ordinal));
        Assert.Contains("'P2 OF S1': the paragraph reference is not unique", error, StringComparison.Ordinal);
        Assert.Contains(cites, error, StringComparison.Ordinal);
        Assert.DoesNotContain(never, error, StringComparison.Ordinal);
    }
}
