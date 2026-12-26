// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>⛔ EVERY POSITION THE STANDARD WRITES AS A SENDING IDENTIFIER, BY EVERY FORMAT OF AN IDENTIFIER. §2023:8.4.3.1.3 SR1 admits any
/// format where a general format says identifier, so what a position accepts is decided by the class, category and usage of the
/// item the identifier references and by the position's own syntax rule, never by the format it is written in. The table states, for
/// each position, what its rule answers for each class, and a class with no braces answers alike for a declared item, a table
/// element, a reference modification, a function-identifier with and without the word FUNCTION, an inline method invocation, an
/// object property, an object-view, an address-identifier and a counter register.
/// <para>The forms in braces are those the text separates: an intrinsic function whose type has no usage display or national
/// (§2023:15.2 GR2, GR4, GR5) where a rule asks for that usage; a FROM phrase's restriction of a function-identifier to certain
/// functions; an address-identifier, which is no operand of an arithmetic or boolean expression; <c>identifier AS name</c>
/// after CALL, which is the statement's own AS phrase; a declared item, which an activation passes BY REFERENCE, so that its
/// description has to match the formal parameter's; and a data item (COBOL2045) beside an expression (COBOL0844) as a
/// SUM clause's addend.</para></summary>
public sealed partial class SendingIdentifierPositionTests
{
    /// <summary>The identifiers, by the class of the item each references. <c>INT</c> is an unsigned integer, <c>PTR</c> a
    /// data-pointer, <c>PRG</c> a program-pointer.</summary>
    private const string Forms = """
        AN   | XD | T1X OF T1 OF G1 (2) | XL (3:2) | FUNCTION UPPER-CASE("ab") | UPPER-CASE("ab") | FUNCTION UFX | UFX() | UFX | FUNCTION UPPER-CASE("ccabcc") (3:2) | OB :: "GETX" | OB :: "GETXL" (3:2) | PX OF OB | PX OF UFO() | PXL OF OB (3:2)
        INT  | ND | FUNCTION ABS(NS) | ABS(NS) | FUNCTION UFN | UFN() | OB :: "GETN" | PN OF OB | LINAGE-COUNTER OF LFIL
        BOOL | BD | BL (2:1) | FUNCTION BOOLEAN-OF-INTEGER(1 1) | BOOLEAN-OF-INTEGER(1 1) | FUNCTION UFB | UFB() | OB :: "GETB" | PB OF OB
        PTR  | PT | ADDRESS OF XD | FUNCTION UFP(PT) | UFP(PT) | OB :: "GETP" (PT)
        PRG  | PQ | ADDRESS OF PROGRAM "AB" | FUNCTION UFPP | UFPP() | OB :: "GETPP"
        OBJ  | OB | FUNCTION UFO | UFO() | OB :: "GETO" | OB AS KC | PO OF OB | UFO() AS KC
        NULL | NULL
        """;

    /// <summary>position | the entry or statement, <c>?</c> the identifier | the position's rule | for each class <c>ok</c> or the
    /// diagnostics (the COBOL prefix omitted), with the forms that differ in braces. <c>name@2002</c> is the row COBOL-2002 has in
    /// place of <c>name</c>: §2002:14.8.33.2 SR8 and SR9 restrict only an intrinsic function, where from COBOL-2014 REWRITE's
    /// rule is about every function.</summary>
    private const string Positions = """
        MOVE            | MOVE ? TO R                                                    | §2023:14.9.25.3 SR1                    | AN=ok INT=ok BOOL=ok PTR=0809 PRG=0809 OBJ=0809 NULL=2576
        DISPLAY         | DISPLAY ?                                                      | §2023:14.9.11.3 SR1                    | AN=ok INT=ok BOOL=ok PTR=1694 PRG=1694 OBJ=1694 NULL=2576
        WRITE-FROM      | WRITE QR FROM ?                                                | §2023:14.9.51.3 SR4 and SR6            | AN=ok INT=ok{1914: FUNCTION ABS(NS), ABS(NS), FUNCTION UFN, UFN()} BOOL=ok{1914: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1), FUNCTION UFB, UFB()} PTR=0809{0809 1914: FUNCTION UFP(PT), UFP(PT)} PRG=0809{0809 1914: FUNCTION UFPP, UFPP()} OBJ=0809{0809 1914: FUNCTION UFO, UFO()} NULL=2576
        REWRITE-FROM    | REWRITE QR FROM ?                                              | §2023:14.9.35.3 SR6 and SR9            | AN=ok INT=ok{1914: FUNCTION ABS(NS), ABS(NS), FUNCTION UFN, UFN()} BOOL=ok PTR=0809{0809 1914: FUNCTION UFP(PT), UFP(PT)} PRG=0809{0809 1914: FUNCTION UFPP, UFPP()} OBJ=0809{0809 1914: FUNCTION UFO, UFO()} NULL=2576
        REWRITE-FROM@2002 | REWRITE QR FROM ?                                              | §2023:14.9.35.3 SR6 and SR9            | AN=ok INT=ok{1914: FUNCTION ABS(NS), ABS(NS)} BOOL=ok PTR=0809 PRG=0809 OBJ=0809 NULL=2576
        RELEASE-FROM    | RELEASE SR FROM ?                                              | §2023:14.9.32.3 SR2 and SR3            | AN=ok INT=ok{1914: FUNCTION ABS(NS), ABS(NS), FUNCTION UFN, UFN()} BOOL=ok{1914: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1), FUNCTION UFB, UFB()} PTR=0809{0809 1914: FUNCTION UFP(PT), UFP(PT)} PRG=0809{0809 1914: FUNCTION UFPP, UFPP()} OBJ=0809{0809 1914: FUNCTION UFO, UFO()} NULL=2576
        INIT-AN         | INITIALIZE R REPLACING ALPHANUMERIC DATA BY ?                  | §2023:14.9.20.3 SR4                    | AN=ok INT=ok BOOL=ok PTR=2031 PRG=2031 OBJ=2031 NULL=2031
        INIT-NUM        | INITIALIZE N REPLACING NUMERIC DATA BY ?                       | §2023:14.9.20.3 SR4                    | AN=ok INT=ok BOOL=2031 PTR=2031 PRG=2031 OBJ=2031 NULL=2031
        INIT-BOOL       | INITIALIZE BR REPLACING BOOLEAN DATA BY ?                      | §2023:14.9.20.3 SR4                    | AN=ok INT=2031 BOOL=ok PTR=2031 PRG=2031 OBJ=2031 NULL=2031
        INIT-PTR        | INITIALIZE PU REPLACING DATA-POINTER DATA BY ?                 | §2023:14.9.20.3 SR4                    | AN=1983 INT=1983 BOOL=1983 PTR=ok PRG=1983 OBJ=1983 NULL=ok
        INIT-PRG        | INITIALIZE PR REPLACING PROGRAM-POINTER DATA BY ?              | §2023:14.9.20.3 SR4                    | AN=1983 INT=1983 BOOL=1983 PTR=1983 PRG=ok OBJ=1983 NULL=ok
        INIT-OBJ        | INITIALIZE O2 REPLACING OBJECT-REFERENCE DATA BY ?             | §2023:14.9.20.3 SR4                    | AN=1983 INT=1983 BOOL=1983 PTR=1983 PRG=1983 OBJ=ok NULL=ok
        CALL            | CALL ?                                                         | §2023:14.9.4.3 SR1                     | AN=ok INT=1681 BOOL=1681 PTR=1681 PRG=ok OBJ=1681{1760: OB AS KC, UFO() AS KC} NULL=2576
        CANCEL          | CANCEL ?                                                       | §2023:14.9.5.3 SR1                     | AN=ok INT=1696 BOOL=1696 PTR=1696 PRG=1696 OBJ=1696 NULL=2576
        INVOKE-NAME     | INVOKE UO ?                                                    | §2023:14.9.23.3 SR8                    | AN=ok INT=0866 BOOL=0866 PTR=0866 PRG=0866 OBJ=0866 NULL=0823
        ADDR-PROGRAM    | SET PR TO ADDRESS OF PROGRAM ?                                 | §2023:8.4.3.13.3 SR1                   | AN=ok INT=2157 BOOL=2157 PTR=2157 PRG=2157 OBJ=2157 NULL=2576
        INSPECT         | INSPECT ? TALLYING M FOR CHARACTERS                            | §2023:14.9.22.3 SR1                    | AN=ok INT=ok{1626: FUNCTION ABS(NS), ABS(NS)} BOOL=ok{1626: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1)} PTR=1626 PRG=1626 OBJ=1626 NULL=5506
        INSPECT-ALL     | INSPECT W TALLYING M FOR ALL ?                                 | §2023:14.9.22.3 SR2 and SR4            | AN=ok INT=ok{0847: FUNCTION ABS(NS), ABS(NS)} BOOL=2306{0847 2306: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1)} PTR=0847 PRG=0847 OBJ=0847 NULL=2576
        INSPECT-BEFORE  | INSPECT W TALLYING M FOR CHARACTERS BEFORE INITIAL ?           | §2023:14.9.22.3 SR2 and SR4            | AN=ok INT=ok{0847: FUNCTION ABS(NS), ABS(NS)} BOOL=2306{0847 2306: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1)} PTR=0847 PRG=0847 OBJ=0847 NULL=2576
        INSPECT-BY      | INSPECT W REPLACING ALL "zz" BY ?                              | §2023:14.9.22.3 SR2 and SR4            | AN=ok INT=ok{0847: FUNCTION ABS(NS), ABS(NS)} BOOL=2306{0847 2306: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1)} PTR=0847 PRG=0847 OBJ=0847 NULL=2576
        INSPECT-CONV    | INSPECT W CONVERTING ? TO "12"                                 | §2023:14.9.22.3 SR2 and SR4            | AN=ok INT=ok{0847: FUNCTION ABS(NS), ABS(NS)} BOOL=2306{0847 2306: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1)} PTR=0847 PRG=0847 OBJ=0847 NULL=2576
        STRING          | STRING ? DELIMITED BY SIZE INTO R                              | §2023:14.9.43.3 SR1                    | AN=ok INT=ok{1626: FUNCTION ABS(NS), ABS(NS)} BOOL=ok{1626: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1)} PTR=1626 PRG=1626 OBJ=1626 NULL=2576
        STRING-DELIM    | STRING XL DELIMITED BY ? INTO R                                | §2023:14.9.43.3 SR1                    | AN=ok INT=ok{1626: FUNCTION ABS(NS), ABS(NS)} BOOL=ok{1626: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1)} PTR=1626 PRG=1626 OBJ=1626 NULL=2576
        UNSTRING        | UNSTRING ? DELIMITED BY "B" INTO R                             | §2023:14.9.48.3 SR2                    | AN=ok INT=1651 BOOL=1651 PTR=1651 PRG=1651 OBJ=1651 NULL=5506
        UNSTRING-DELIM  | UNSTRING XL DELIMITED BY ? INTO R                              | §2023:14.9.48.3 SR2                    | AN=ok INT=1651 BOOL=1651 PTR=1651 PRG=1651 OBJ=1651 NULL=2576
        PERFORM-TIMES   | PERFORM ? TIMES CONTINUE END-PERFORM                           | §2023:14.9.28.3 SR2                    | AN=1646 INT=ok BOOL=1646 PTR=1646 PRG=1646 OBJ=1646 NULL=2269
        GO-DEPENDING    | IF M = 9 GO TO EX1 EX2 DEPENDING ON ? END-IF                   | §2023:14.9.17.3 SR1                    | AN=2324 INT=ok BOOL=2324 PTR=2324 PRG=2324 OBJ=2324 NULL=0001
        WRITE-ADV       | WRITE LR AFTER ADVANCING ? LINES                               | §2023:14.9.51.3 SR14                   | AN=2365 INT=ok BOOL=2365 PTR=2365 PRG=2365 OBJ=2365 NULL=2576
        STOP-STATUS     | IF M = 9 STOP RUN WITH NORMAL STATUS ? END-IF                  | §2023:14.9.42.3 SR2                    | AN=ok INT=ok BOOL=ok{1704: FUNCTION BOOLEAN-OF-INTEGER(1 1), BOOLEAN-OF-INTEGER(1 1)} PTR=1704 PRG=1704 OBJ=1704 NULL=2576
        SET-LOCALE      | SET LOCALE LC_ALL TO ?                                         | §2023:14.9.39.3 SR27                   | AN=1668 INT=1668 BOOL=1668 PTR=ok PRG=1668 OBJ=1668 NULL=0901 1639
        SET-PTR         | SET PU TO ?                                                    | §2023:14.9.39.3 SR17                   | AN=0869 INT=0869 BOOL=0869 PTR=ok PRG=0869 OBJ=0869 NULL=ok
        SET-PRG         | SET PR TO ?                                                    | §2023:14.9.39.3 SR21                   | AN=0869 INT=0869 BOOL=0869 PTR=0869 PRG=ok OBJ=0869 NULL=ok
        SET-OBJ         | SET O2 TO ?                                                    | §2023:14.9.39.3 SR9                    | AN=0867 INT=0867 BOOL=0867 PTR=0867{0869: ADDRESS OF XD} PRG=0867{0869: ADDRESS OF PROGRAM "AB"} OBJ=ok NULL=ok
        SET-IX          | SET IX TO ?                                                    | §2023:14.9.39.3 SR2                    | AN=0844{2326: XD, T1X OF T1 OF G1 (2), XL (3:2), PX OF OB, PX OF UFO(), PXL OF OB (3:2)} INT=ok BOOL=0844{2326: BD, BL (2:1), PB OF OB} PTR=0869{1637: ADDRESS OF XD} PRG=0869{1637: ADDRESS OF PROGRAM "AB"} OBJ=0867 NULL=0867
        SET-IX-UP       | SET IX UP BY ?                                                 | §2023:8.8.1.1                          | AN=0844 INT=ok BOOL=0844 PTR=0844{9590: ADDRESS OF XD} PRG=0844{0901 5506: ADDRESS OF PROGRAM "AB"} OBJ=0844 NULL=5506
        CALL-CONTENT    | CALL TK USING BY CONTENT ?                                     | §2023:14.8.2.3.3 rule 2                | AN=ok INT=ok BOOL=ok PTR=1688 PRG=1688 OBJ=1688 NULL=1688
        INVOKE-CONTENT  | INVOKE OB "TAKEX" USING BY CONTENT ? RETURNING R2              | §2023:14.8.2.3.3 rule 2                | AN=ok INT=ok BOOL=ok PTR=0828 PRG=0828 OBJ=0828 NULL=0828
        INVOKE-PTR      | INVOKE OB "TAKEP" USING BY CONTENT ? RETURNING R2              | §2023:14.8.2.3.3 rule 2                | AN=0828 INT=0828 BOOL=0828 PTR=ok PRG=0828 OBJ=0828 NULL=ok
        INVOKE-OBJ      | INVOKE OB "TAKEO" USING BY CONTENT ? RETURNING R2              | §2023:14.8.2.3.3 rule 2                | AN=0828 INT=0828 BOOL=0828 PTR=0828 PRG=0828 OBJ=ok NULL=ok
        INLINE-ARG      | MOVE OB :: "TAKEX" (?) TO R                                    | §2023:14.8.2.3.2 and §2023:14.8.2.3.3  | AN=ok INT=ok{0828: ND} BOOL=ok{0828: BD, BL (2:1)} PTR=0828 PRG=0828 OBJ=0828 NULL=0828
        FUNC-ARG        | MOVE FUNCTION LOWER-CASE(?) TO R                               | §2023:15.57.3                          | AN=ok INT=1627 BOOL=1627 PTR=1627 PRG=1627 OBJ=1627 NULL=2576
        UFUNC-ARG       | MOVE UFT(?) TO R                                               | §2023:14.8.2.3.2 and §2023:14.8.2.3.3  | AN=ok INT=ok{2470: ND} BOOL=ok{2470: BD, BL (2:1)} PTR=2470 PRG=2470 OBJ=2470 NULL=2470
        COMPUTE         | COMPUTE N = ? + 1                                              | §2023:8.8.1.1                          | AN=0844 INT=ok BOOL=0844 PTR=0844{9590: ADDRESS OF XD} PRG=0844{0901 5506: ADDRESS OF PROGRAM "AB"} OBJ=0844 NULL=2269
        ADD             | ADD ? TO N                                                     | §2023:14.9.2.3 SR2                     | AN=0844 INT=ok BOOL=0844 PTR=0844 PRG=0844 OBJ=0844 NULL=2576
        MOVE-CORR       | MOVE CORRESPONDING ? TO G1                                     | §2023:14.9.25.3 SR12                   | AN=1757 INT=1757 BOOL=1757 PTR=1757 PRG=1757 OBJ=1757 NULL=5506
        ADD-CORR        | ADD CORRESPONDING ? TO G1                                      | §2023:14.9.2.3 SR6                     | AN=1757 INT=1757 BOOL=1757 PTR=1757 PRG=1757 OBJ=1757 NULL=5506
        SUBTRACT-CORR   | SUBTRACT CORRESPONDING ? FROM G1                               | §2023:14.9.44.3 SR6                    | AN=1757 INT=1757 BOOL=1757 PTR=1757 PRG=1757 OBJ=1757 NULL=5506
        B-COMPUTE       | COMPUTE BR = B-NOT ?                                           | §2023:8.8.2                            | AN=1511 INT=1511 BOOL=ok PTR=1511{9590: ADDRESS OF XD} PRG=1511{0901 5506: ADDRESS OF PROGRAM "AB"} OBJ=1511 NULL=2576
        B-CONDITION     | IF ? CONTINUE END-IF                                           | §2023:8.8.4.3                          | AN=2318 INT=2318 BOOL=ok PTR=2318 PRG=2318 OBJ=2318 NULL=2318
        B-EVALUATE      | EVALUATE TRUE WHEN ? CONTINUE END-EVALUATE                     | §2023:14.9.13.3                        | AN=1634 INT=1634 BOOL=ok PTR=1634 PRG=1634 OBJ=1634 NULL=1634
        RELATION        | IF ? = "AB" CONTINUE END-IF                                    | §2023:8.8.4.2                          | AN=ok INT=ok{2532: FUNCTION ABS(NS), ABS(NS)} BOOL=5995 PTR=0869 PRG=0869 OBJ=0868 NULL=0869
        EVALUATE        | EVALUATE ? WHEN "AB" CONTINUE END-EVALUATE                     | §2023:14.9.13.3                        | AN=ok INT=ok{2532: FUNCTION ABS(NS), ABS(NS)} BOOL=5995 PTR=0869 PRG=0869 OBJ=0868 NULL=0869
        SUBSCRIPT       | MOVE TK2 (?) TO N                                              | §2023:8.4.2.3.2                        | AN=0844 INT=ok BOOL=0844 PTR=0844{2363: ADDRESS OF XD} PRG=0844{2363: ADDRESS OF PROGRAM "AB"} OBJ=0844 NULL=2363
        REFMOD          | MOVE XL (? :1) TO R                                            | §2023:8.4.3.3.3 SR4                    | AN=0844 INT=ok BOOL=0844 PTR=0844{2363: ADDRESS OF XD} PRG=0844{2363: ADDRESS OF PROGRAM "AB"} OBJ=0844 NULL=2363
        DEFAULT         | 01 V# PIC AA DEFAULT IS ?                                      | §2023:13.18.17.3 SR2                   | AN=ok INT=0819 BOOL=0819 PTR=0809 PRG=0809 OBJ=0809 NULL=2576
        VAL-STATUS      | 01 V# PIC XX VALIDATE-STATUS IS ? WHEN ERROR FOR VT            | §2023:13.18.62.3 SR1                   | AN=ok INT=ok BOOL=ok PTR=0809 PRG=0809 OBJ=0809 NULL=2576
        SOURCE          | 02 COL PLUS 1 PIC X(4) SOURCE IS ?                             | §2023:13.18.53.3 SR2                   | AN=ok INT=ok{2904: LINAGE-COUNTER OF LFIL} BOOL=ok PTR=2770{9590: ADDRESS OF XD} PRG=2770{0901 5506: ADDRESS OF PROGRAM "AB"} OBJ=2770 NULL=5506
        SUM             | 02 COL PLUS 1 PIC 99 SUM ?                                     | §2023:13.18.54.3 SR5                   | AN=0844{2045: XD, T1X OF T1 OF G1 (2), XL (3:2), PXL OF OB (3:2)} INT=ok{2904: LINAGE-COUNTER OF LFIL} BOOL=0844{2045: BD, BL (2:1)} PTR=0844{2045: PT; 9590: ADDRESS OF XD} PRG=0844{2045: PQ; 0001 0901: ADDRESS OF PROGRAM "AB"} OBJ=0844{2045: OB} NULL=5506
        """;

    /// <summary>The diagnostics by which the grammar refuses a cell: its position has no such alternative (NULL is no identifier of a
    /// computed operand; an address-identifier is no operand of an expression, §2023:8.8.1.1). A syntax error ends the
    /// compilation before the program is bound, so such a cell is compiled in a program of its own.</summary>
    private static readonly HashSet<string> SyntaxErrors = ["0001", "0901", "2269", "5506", "9590"];

    private sealed record Cell(string Position, string Form, string Rule, string Line, string Expected)
    {
        public bool RefusedByTheGrammar => Expected.Split(' ').Any(SyntaxErrors.Contains);
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void EveryPosition_JudgesAnIdentifierByWhatItReferences_InEveryFormat(int edition)
    {
        var cells = CellsOf(edition).Where(c => !c.RefusedByTheGrammar).ToList();
        var (source, lines) = Program(cells);
        var byLine = CodesByLine(EditionHarness.Compile(source, edition).Diagnostics);
        var wrong = new StringBuilder();
        for (int i = 0; i < cells.Count; i++)
        {
            string found = byLine.TryGetValue(lines[i], out var codes) ? string.Join(' ', codes) : "ok";
            if (found != cells[i].Expected)
                wrong.AppendLine(CultureInfo.InvariantCulture,
                    $"{cells[i].Position}: {cells[i].Form}: {found}, and {cells[i].Rule} answers {cells[i].Expected}");
        }
        foreach (int line in byLine.Keys.Except(lines))
            wrong.AppendLine(CultureInfo.InvariantCulture, $"line {line}, outside the table: {string.Join(' ', byLine[line])}");
        Assert.True(wrong.Length == 0, wrong.ToString());
    }

    /// <summary>The cells an expression's or a literal's syntax excludes, each in a program that is otherwise accepted.</summary>
    [Fact]
    public void AnIdentifierTheGrammarOfThePositionExcludes_IsRefusedAtTheOperand()
    {
        var refused = CellsOf(2023).Where(c => c.RefusedByTheGrammar).ToList();
        Assert.NotEmpty(refused);
        var accepted = refused.AsParallel().WithDegreeOfParallelism(4).Where(cell =>
        {
            var (source, lines) = Program([cell]);
            return !CodesByLine(EditionHarness.Compile(source, 2023).Diagnostics).TryGetValue(lines[0], out var codes)
                || !codes.Overlaps(SyntaxErrors);
        }).Select(c => $"{c.Position}: {c.Form} ({c.Rule})").ToList();
        Assert.True(accepted.Count == 0, "accepted, or refused elsewhere than at the operand:\n" + string.Join("\n", accepted));
    }

    /// <summary>The program around the cells is accepted, so a cell's diagnostics are the cell's, and the table is not empty.</summary>
    [Fact]
    public void TheProgramWithNoCell_IsAccepted()
    {
        var (ok, diagnostics) = EditionHarness.Compile(Program([]).Source, 2002);
        Assert.True(ok, string.Join("\n", diagnostics));
        Assert.True(CellsOf(2023).Count > 2000);
    }

    /// <summary>A restricted pointer's implicit SET (§2023:14.9.20.4 GR4) is refused in the words of the source: the address-identifier as
    /// written, never the temporary item that holds its address, and the restriction the address has from its operand (§2023:8.4.3.11.4 GR2).</summary>
    [Fact]
    public void ARefusedImplicitSet_NamesTheAddressIdentifierAsWritten()
    {
        var (ok, diagnostics) = EditionHarness.Compile("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. ISET.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 ST TYPEDEF STRONG.
               02 SA PIC X(3).
            01 SG TYPE ST.
            01 P USAGE POINTER.
            PROCEDURE DIVISION.
            MP.
                INITIALIZE P REPLACING DATA-POINTER DATA BY ADDRESS OF SG.
                GOBACK.
            END PROGRAM ISET.
            """, 2023);
        Assert.False(ok);
        var refusal = Assert.Single(diagnostics, d => d.ToString().Contains("error COBOL0869", StringComparison.Ordinal));
        Assert.Contains("the implicit SET 'P' TO 'ADDRESS OF SG'", refusal.Message, StringComparison.Ordinal);
        Assert.Contains("§2023:8.4.3.11.4 GR2", refusal.Message, StringComparison.Ordinal);
    }

    private static Dictionary<int, SortedSet<string>> CodesByLine(IReadOnlyList<Diagnostic> diagnostics)
    {
        var byLine = new Dictionary<int, SortedSet<string>>();
        foreach (var match in diagnostics.Select(d => Diagnostic().Match(d.ToString())).Where(m => m.Success))
        {
            int line = int.Parse(match.Groups[1].Value, CultureInfo.InvariantCulture);
            if (!byLine.TryGetValue(line, out var codes)) byLine[line] = codes = new SortedSet<string>(StringComparer.Ordinal);
            codes.Add(match.Groups[2].Value);
        }
        return byLine;
    }

    [GeneratedRegex(@"\((\d+),\d+\): error COBOL(\d+)")]
    private static partial Regex Diagnostic();

    [GeneratedRegex(@"([A-Z]+)=(ok|[\d ]*\d)(?:\{([^}]*)\})?(?= [A-Z]+=|$)")]
    private static partial Regex Answer();

    private static List<Cell> CellsOf(int edition)
    {
        var forms = Rows(Forms).ToDictionary(r => r[0], r => r[1..]);
        var rows = Rows(Positions).ToList();
        var replaced = rows.Where(r => r[0].EndsWith("@2002", StringComparison.Ordinal)).Select(r => r[0][..^5]).ToHashSet();
        var cells = new List<Cell>();
        foreach (var row in rows)
        {
            string name = row[0];
            bool of2002 = name.EndsWith("@2002", StringComparison.Ordinal);
            if (of2002 ? edition != 2002 : edition == 2002 && replaced.Contains(name)) continue;
            var answers = Answer().Matches(row[3]);
            Assert.Equal(forms.Count, answers.Count);
            foreach (Match answer in answers)
            {
                var apart = answer.Groups[3].Value.Split("; ", StringSplitOptions.RemoveEmptyEntries).Select(e => e.Split(": ", 2))
                    .SelectMany(e => e[1].Split(", ").Select(form => (form, codes: e[0]))).ToDictionary(e => e.form, e => e.codes);
                foreach (string form in forms[answer.Groups[1].Value])
                    cells.Add(new Cell(name, form, row[2], row[1].Replace("?", form, StringComparison.Ordinal),
                        apart.Remove(form, out var codes) ? codes : answer.Groups[2].Value));
                Assert.True(apart.Count == 0, $"{name}: no such form as {string.Join(", ", apart.Keys)}");
            }
        }
        return cells;
    }

    private static IEnumerable<string[]> Rows(string table) =>
        table.ReplaceLineEndings("\n").Split('\n').Select(line => line.Split(" | ").Select(cell => cell.Trim()).ToArray());

    /// <summary>The program with one line for each cell, and the number of each cell's line.</summary>
    private static (string Source, List<int> Lines) Program(List<Cell> cells)
    {
        var text = new List<string>();
        var lines = new int[cells.Count];
        foreach (string line in Fixture.ReplaceLineEndings("\n").Split('\n'))
        {
            if (line.Trim() is not ("@DATA@" or "@SOURCES@" or "@SUMS@" or "@STATEMENTS@")) { text.Add(line); continue; }
            for (int i = 0; i < cells.Count; i++)
            {
                if (SlotOf(cells[i].Position) != line.Trim()) continue;
                text.Add(cells[i].Line.Replace("#", i.ToString(CultureInfo.InvariantCulture), StringComparison.Ordinal) + ".");
                lines[i] = text.Count;
            }
        }
        return (string.Join('\n', text), [.. lines]);
    }

    private static string SlotOf(string position) => position switch
    {
        "DEFAULT" or "VAL-STATUS" => "@DATA@",
        "SOURCE" => "@SOURCES@",
        "SUM" => "@SUMS@",
        _ => "@STATEMENTS@",
    };

    /// <summary>A class, functions and a program that hold an item, a property, a method and a user-defined function of each class, and
    /// the receiving items.</summary>
    private const string Fixture = """
        IDENTIFICATION DIVISION.
        CLASS-ID. KC INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY. CLASS BASE CLASS KC.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 PX PIC XX VALUE "AB" PROPERTY.
        01 PXL PIC X(6) VALUE "zzABzz" PROPERTY.
        01 PS PIC X VALUE "A" PROPERTY.
        01 PN PIC 9 VALUE 2 PROPERTY.
        01 PB PIC 1 VALUE B"1" PROPERTY.
        01 PO USAGE OBJECT REFERENCE KC PROPERTY.
        PROCEDURE DIVISION.
        METHOD-ID. GETX.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC XX.
        PROCEDURE DIVISION RETURNING R.
            MOVE "AB" TO R.
        END METHOD GETX.
        METHOD-ID. ABM.
        DATA DIVISION.
        PROCEDURE DIVISION.
            DISPLAY "INVOKED".
        END METHOD ABM.
        METHOD-ID. GETXL.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC X(6).
        PROCEDURE DIVISION RETURNING R.
            MOVE "zzABzz" TO R.
        END METHOD GETXL.
        METHOD-ID. GETS.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC X.
        PROCEDURE DIVISION RETURNING R.
            MOVE "A" TO R.
        END METHOD GETS.
        METHOD-ID. GETN.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9.
        PROCEDURE DIVISION RETURNING R.
            MOVE 2 TO R.
        END METHOD GETN.
        METHOD-ID. TAKEX.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC XX.
        01 R PIC XX.
        PROCEDURE DIVISION USING A RETURNING R.
            MOVE A TO R.
        END METHOD TAKEX.
        METHOD-ID. TAKEP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A USAGE POINTER.
        01 B PIC XX BASED.
        01 R PIC XX.
        PROCEDURE DIVISION USING A RETURNING R.
            IF A = NULL MOVE "NU" TO R ELSE SET ADDRESS OF B TO A MOVE B TO R END-IF.
        END METHOD TAKEP.
        METHOD-ID. GETP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A USAGE POINTER.
        01 R USAGE POINTER.
        PROCEDURE DIVISION USING A RETURNING R.
            SET R TO A.
        END METHOD GETP.
        METHOD-ID. TAKEO.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A USAGE OBJECT REFERENCE KC.
        01 R PIC XX.
        PROCEDURE DIVISION USING A RETURNING R.
            IF A = NULL MOVE "NU" TO R ELSE MOVE "OB" TO R END-IF.
        END METHOD TAKEO.
        METHOD-ID. TAKEV.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A USAGE POINTER.
        01 R PIC XX.
        PROCEDURE DIVISION USING BY VALUE A RETURNING R.
            IF A = NULL MOVE "NU" TO R ELSE MOVE "SE" TO R END-IF.
        END METHOD TAKEV.
        METHOD-ID. GETB.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 1.
        PROCEDURE DIVISION RETURNING R.
            MOVE B"1" TO R.
        END METHOD GETB.
        METHOD-ID. RZ.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 O2 USAGE OBJECT REFERENCE KC.
        PROCEDURE DIVISION RAISING KC.
            INVOKE KC "NEW" RETURNING O2
            CONTINUE.
        END METHOD RZ.
        METHOD-ID. GETPP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R USAGE PROGRAM-POINTER.
        PROCEDURE DIVISION RETURNING R.
            SET R TO ADDRESS OF PROGRAM "AB".
        END METHOD GETPP.
        METHOD-ID. GETO.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R USAGE OBJECT REFERENCE KC.
        PROCEDURE DIVISION RETURNING R.
            SET R TO SELF.
        END METHOD GETO.
        METHOD-ID. SELFI.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 O2 USAGE OBJECT REFERENCE KC.
        PROCEDURE DIVISION.
            SET O2 TO NULL
            CONTINUE
            IF O2 = SELF DISPLAY "SELF" ELSE DISPLAY "OTHER" END-IF.
        END METHOD SELFI.
        END OBJECT.
        END CLASS KC.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UFX.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC XX.
        PROCEDURE DIVISION RETURNING R.
            MOVE "AB" TO R
            GOBACK.
        END FUNCTION UFX.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UFS.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC X.
        PROCEDURE DIVISION RETURNING R.
            MOVE "A" TO R
            GOBACK.
        END FUNCTION UFS.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UFN.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9.
        PROCEDURE DIVISION RETURNING R.
            MOVE 2 TO R
            GOBACK.
        END FUNCTION UFN.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UFT.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC XX.
        01 R PIC XX.
        PROCEDURE DIVISION USING A RETURNING R.
            MOVE A TO R
            GOBACK.
        END FUNCTION UFT.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UFP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A USAGE POINTER.
        01 R USAGE POINTER.
        PROCEDURE DIVISION USING BY VALUE A RETURNING R.
            SET R TO A
            GOBACK.
        END FUNCTION UFP.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UFB.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 1.
        PROCEDURE DIVISION RETURNING R.
            MOVE B"1" TO R
            GOBACK.
        END FUNCTION UFB.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UFPP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R USAGE PROGRAM-POINTER.
        PROCEDURE DIVISION RETURNING R.
            SET R TO ADDRESS OF PROGRAM "AB"
            GOBACK.
        END FUNCTION UFPP.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UFO.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY. CLASS KC.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R USAGE OBJECT REFERENCE KC.
        PROCEDURE DIVISION RETURNING R.
            INVOKE KC "NEW" RETURNING R
            GOBACK.
        END FUNCTION UFO.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DRV.
        PROCEDURE DIVISION.
            CALL "GM"
            STOP RUN.
        END PROGRAM DRV.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. AB.
        PROCEDURE DIVISION.
            DISPLAY "CALLED"
            GOBACK.
        END PROGRAM AB.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. TK.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC XX.
        PROCEDURE DIVISION USING A.
            DISPLAY "TK" A
            GOBACK.
        END PROGRAM TK.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. TKP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A USAGE POINTER.
        01 B PIC XX BASED.
        PROCEDURE DIVISION USING A.
            IF A = NULL DISPLAY "NU" ELSE SET ADDRESS OF B TO A DISPLAY B END-IF
            GOBACK.
        END PROGRAM TKP.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. GM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY. CLASS KC
            FUNCTION UFX FUNCTION UFS FUNCTION UFN FUNCTION UFT FUNCTION UFP FUNCTION UFPP FUNCTION UFO
            PROPERTY PX PROPERTY PXL PROPERTY PS PROPERTY PN PROPERTY PO PROPERTY PB FUNCTION UFB
            PROGRAM TK PROGRAM TKP
            FUNCTION BOOLEAN-OF-INTEGER INTRINSIC FUNCTION UPPER-CASE INTRINSIC FUNCTION ABS INTRINSIC.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT LFIL ASSIGN TO "LFIL.TXT" ORGANIZATION IS SEQUENTIAL.
            SELECT RFIL ASSIGN TO "RFIL.TXT" ORGANIZATION IS SEQUENTIAL.
            SELECT QFIL ASSIGN TO "QFIL.DAT" ORGANIZATION IS SEQUENTIAL.
            SELECT SW ASSIGN TO "SW.DAT".
        DATA DIVISION.
        FILE SECTION.
        FD LFIL LINAGE IS 9 LINES.
        01 LR PIC X(4).
        FD RFIL REPORT IS RP.
        FD QFIL.
        01 QR PIC X(4).
        SD SW.
        01 SR PIC X(4).
        WORKING-STORAGE SECTION.
        01 XD PIC XX VALUE "AB".
        01 XL PIC X(6) VALUE "zzABzz".
        01 SDD PIC X VALUE "A".
        01 ND PIC 9 VALUE 2.
        01 NS PIC S9 VALUE 2.
        01 G1.
           02 T1 OCCURS 3.
              03 T1X PIC XX VALUE "AB".
              03 T1N PIC 9 VALUE 2.
        01 R PIC X(4) VALUE SPACES.
        01 M PIC 99 VALUE 0.
        01 N PIC 99 VALUE 4.
        01 K PIC 99 VALUE 0.
        01 W PIC X(6) VALUE "xABxAx".
        01 PT USAGE POINTER.
        01 PU USAGE POINTER.
        01 PQ USAGE PROGRAM-POINTER.
        01 PR USAGE PROGRAM-POINTER.
        01 OB USAGE OBJECT REFERENCE KC.
        01 O2 USAGE OBJECT REFERENCE KC.
        01 UO USAGE OBJECT REFERENCE.
        01 TB.
           02 TE OCCURS 3 ASCENDING KEY TK1 INDEXED BY IX.
              03 TK1 PIC XX.
              03 TK2 PIC 9.
        01 BP PIC XX BASED.
        01 R2 PIC XX VALUE SPACES.
        01 BD PIC 1 VALUE B"1".
        01 BL PIC 1(3) VALUE B"010".
        01 BR PIC 1 VALUE B"0".
        01 VT PIC XX.
        @DATA@
        REPORT SECTION.
        RD RP CONTROL IS FINAL PAGE LIMIT 20 LINES.
        01 DL TYPE DE LINE PLUS 1.
           02 COL 1 PIC X(4) VALUE "D".
        01 D2 TYPE DE LINE PLUS 1.
           02 COL 1 PIC X VALUE "S".
        @SOURCES@
        01 CFT TYPE CF FINAL LINE PLUS 1.
           02 COL 1 PIC X VALUE "T".
        @SUMS@
        PROCEDURE DIVISION.
        MP SECTION.
        P1.
            INVOKE KC "NEW" RETURNING OB
            SET PO OF OB TO OB
            SET UO TO OB
            SET PT TO ADDRESS OF XD
            SET PQ TO ADDRESS OF PROGRAM "AB"
            MOVE "AA1AB2AC3" TO TB
            OPEN OUTPUT LFIL
            OPEN OUTPUT RFIL
            INITIATE RP
            VALIDATE VT.
        PX1.
        @STATEMENTS@
        EX1. CONTINUE.
        EX2. CONTINUE.
        EX3.
            DISPLAY "R=" R "|M=" M "|N=" N "|K=" K "|W=" W "|"
            GOBACK.

        END PROGRAM GM.
        """;
}
