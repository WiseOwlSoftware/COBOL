// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The reports of a faulty subscript list, one for each rule the reference breaks and none for a rule whose precondition it does not meet.
/// <list type="bullet">
///   <item>An item that is no table element takes no subscript (§2023:8.4.2.3.3 SR2; §2014:8.4.1.2.2 SR2; §2002:8.4.1.2.2 SR2;
///   §1985:IV.4.3.8.2.3 SR1): COBOL2096. What the list says is then not judged. SR4 asks that an index-name correspond to an entry "in the
///   hierarchy of the table being referenced" (§1985:IV.4.3.8.2.3 SR3 in the same words), and no table is.</item>
///   <item>A table element's subscripts are as many as its OCCURS clauses (SR3; §1985:IV.4.3.8.2.3 SR2): COBOL2097. SR4 speaks of the
///   hierarchy and not of the position, so an index-name of another table breaks it whatever the count is: COBOL1961.</item>
///   <item>A name that identifies nothing (§2023:8.4.2.1) has no description for any of these rules: COBOL1639.</item>
///   <item>Reference modification has the same order: whether the item admits it (§2023:8.4.3.3.3 SR1, COBOL1647) comes before its
///   positions.</item>
/// </list>
/// Each case gives the exact set of errors with the place of each, relative to the operand's line.
/// </summary>
public sealed class SubscriptFaultReportTests
{
    private const string Data =
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. SUBFAULT.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
        + "       01 W PIC 9(4).\n          88 CW VALUE 1.\n       01 G.\n          05 GW PIC 9(4).\n       01 N PIC 9 VALUE 1.\n       01 X PIC X(4).\n"
        + "       01 IDXI USAGE INDEX.\n"
        + "       01 T1.\n          05 E PIC 9(4) OCCURS 3 INDEXED BY IX.\n             88 CE VALUE 1.\n"
        + "       01 T2.\n          05 R OCCURS 3 INDEXED BY JX.\n             10 F PIC 9(4) OCCURS 3 INDEXED BY KX.\n";

    private const string Procedure = "       PROCEDURE DIVISION.\n       PARA-1.\n";

    /// <summary>The errors of a program whose operand stands alone on a line in area B, each as "code@column of the operand's line"; an
    /// error on any other line keeps its line, so it matches no expectation. Empty for a program the edition accepts.</summary>
    private static string Errors(string head, string operand, string tail, int edition)
    {
        int line = head.Count(static c => c == '\n') + 1;
        var (ok, errors) = EditionHarness.Compile($"{head}           {operand}\n{tail}", edition);
        var places = errors.Select(e => Regex.Match(e.ToString(), @"\((\d+),(\d+)\): error (COBOL\d+)")).Select(m =>
        {
            Assert.True(m.Success);
            return m.Groups[3].Value + "@" + (m.Groups[1].Value == line.ToString(System.Globalization.CultureInfo.InvariantCulture)
                ? "" : m.Groups[1].Value + ",") + m.Groups[2].Value;
        }).ToArray();
        Assert.Equal(places.Length == 0, ok);
        return string.Join(' ', places);
    }

    private static string StatementErrors(string before, string operand, string after, int edition) =>
        Errors($"{Data}{Procedure}           {before}\n", operand, $"           {after}\n           STOP RUN.\n", edition);

    private static void AtEditions(int[] editions, string expected, Func<int, string> errors)
    {
        foreach (int edition in editions) Assert.Equal($"{edition}: {expected}", $"{edition}: {errors(edition)}");
    }

    private static readonly int[] Every = [85, 2002, 2014, 2023];
    private static readonly int[] From2002 = [2002, 2014, 2023];

    [Theory]
    [InlineData("E (IX)", "")]
    [InlineData("F (JX KX)", "")]
    [InlineData("E (2) (1:2)", "")]
    [InlineData("W (IX)", "COBOL2096@12")]                       // no table: the one report, whatever the subscripts are
    [InlineData("W (1)", "COBOL2096@12")]
    [InlineData("W (IX + 1)", "COBOL2096@12")]
    [InlineData("W (IX JX)", "COBOL2096@12")]
    [InlineData("W (X)", "COBOL2096@12")]
    [InlineData("W (NOPE)", "COBOL2096@12")]
    [InlineData("W (ALL)", "COBOL2096@12")]
    [InlineData("G (IX)", "COBOL2096@12")]
    [InlineData("GW (IX)", "COBOL2096@12")]
    [InlineData("IDXI (IX)", "COBOL2096@12")]
    [InlineData("W (IX) (1:1)", "COBOL2096@12")]
    [InlineData("W (IX) (0:1)", "COBOL2096@12")]
    [InlineData("E (JX)", "COBOL1961@12")]                       // a table, another table's index-name
    [InlineData("F (JX IX)", "COBOL1961@12")]
    [InlineData("E (1 1)", "COBOL2097@12")]                      // a table, a wrong count
    [InlineData("F (JX)", "COBOL2097@12")]
    [InlineData("E (JX 1)", "COBOL1961@12 COBOL2097@12")]        // both facts hold
    [InlineData("F (IX)", "COBOL1961@12 COBOL2097@12")]
    [InlineData("E", "COBOL2270@12")]
    [InlineData("E (1:1)", "COBOL2270@12")]
    [InlineData("E (NOPE)", "COBOL1639@15")]                     // a table: the subscript itself is judged
    [InlineData("NOPE (IX)", "COBOL1639@12")]                    // no description at all
    [InlineData("NOPE (IX) (1:1)", "COBOL1639@12")]
    [InlineData("NOPE (NOPE2)", "COBOL1639@12")]
    [InlineData("NOPE (NOPE2:1)", "COBOL1639@12")]
    [InlineData("IDXI (1:1)", "COBOL1647@12")]                   // an item that admits no reference modification
    [InlineData("IDXI (0:1)", "COBOL1647@12")]
    [InlineData("IDXI (IX:1)", "COBOL1647@12")]
    [InlineData("IDXI (NOPE:1)", "COBOL1647@12")]
    [InlineData("IDXI (IX) (1:1)", "COBOL2096@12")]
    public void ASendingOperand_GetsOneReportForEachRuleItBreaks(string operand, string expected) =>
        AtEditions(Every, expected, edition => StatementErrors("MOVE", operand, "TO X.", edition));

    /// <summary>The rule is the reference's own, so the statement it stands in does not change the reports.</summary>
    [Theory]
    [InlineData("MOVE 1 TO", ".")]
    [InlineData("ADD 1 TO", ".")]
    [InlineData("COMPUTE", "= 1.")]
    [InlineData("DISPLAY", ".")]
    [InlineData("INITIALIZE", ".")]
    [InlineData("IF", "= 1 CONTINUE.")]
    [InlineData("EVALUATE", "WHEN 1 CONTINUE END-EVALUATE.")]
    [InlineData("SET IX TO", ".")]
    [InlineData("PERFORM VARYING N FROM 1 BY 1 UNTIL", "= 1 CONTINUE END-PERFORM.")]
    public void AReferenceGetsTheSameReports_InEveryStatement(string before, string after)
    {
        AtEditions(Every, "", edition => StatementErrors(before, "E (IX)", after, edition));
        AtEditions(Every, "COBOL2096@12", edition => StatementErrors(before, "W (IX)", after, edition));
        AtEditions(Every, "COBOL1961@12", edition => StatementErrors(before, "E (JX)", after, edition));
        AtEditions(Every, "COBOL1961@12 COBOL2097@12", edition => StatementErrors(before, "E (JX 1)", after, edition));
    }

    /// <summary>A condition-name takes the subscripts of its conditional variable (§2023:8.4.2.3.3 SR2 names both).</summary>
    [Theory]
    [InlineData("CE (IX)", "")]
    [InlineData("CW (IX)", "COBOL2096@12")]
    [InlineData("CW (ALL)", "COBOL2096@12")]
    [InlineData("CE (JX)", "COBOL1961@12")]
    [InlineData("CE (JX 1)", "COBOL1961@12 COBOL2097@12")]
    public void AConditionName_GetsTheReportsOfItsVariable(string operand, string expected) =>
        AtEditions(Every, expected, edition => StatementErrors("IF", operand, "CONTINUE.", edition));

    /// <summary>An index-name in an arithmetic expression is no index-name-1 of the general format (§2023:8.4.2.3.2), so its use is the
    /// fault and not the table it belongs to. COBOL-85 has no such subscript (§1985:IV.4.3.8.2.2), which its format says of any item.</summary>
    [Theory]
    [InlineData("E (JX * 2)", "COBOL0900@15", "COBOL1637@15")]
    [InlineData("W (IX * 2)", "COBOL2096@12 COBOL0900@15", "COBOL2096@12")]
    public void AnIndexNameInAnArithmeticExpression_IsNotAskedForItsTable(string operand, string at85, string from2002)
    {
        AtEditions([85], at85, edition => StatementErrors("MOVE", operand, "TO X.", edition));
        AtEditions(From2002, from2002, edition => StatementErrors("MOVE", operand, "TO X.", edition));
    }

    /// <summary>A clause of the data division reads its reference through the same rules: the DEFAULT clause of the validate facility
    /// (§2023:13.18.17), from COBOL-2002.</summary>
    [Theory]
    [InlineData("E (1)", "")]
    [InlineData("W (IX)", "COBOL2096@12")]
    [InlineData("W (NOPE)", "COBOL2096@12")]
    [InlineData("E (JX)", "COBOL1961@12")]
    [InlineData("E (JX 1)", "COBOL1961@12 COBOL2097@12")]
    [InlineData("NOPE (IX)", "COBOL1639@12")]
    public void AClauseOperand_GetsTheSameReports(string operand, string expected) =>
        AtEditions(From2002, expected, edition =>
            Errors($"{Data}       01 V PIC 9(4) DEFAULT IS\n", operand, $"           .\n{Procedure}           STOP RUN.\n", edition));

    /// <summary>The length of a constant entry at COBOL-2002; the later editions admit literal subscripts alone in it.</summary>
    [Theory]
    [InlineData("E (IX)", "")]
    [InlineData("W (IX)", "COBOL2096@12")]
    [InlineData("W (NOPE)", "COBOL2096@12")]
    [InlineData("E (JX)", "COBOL1961@12")]
    [InlineData("E (JX 1)", "COBOL1961@12 COBOL2097@12")]
    public void TheLengthOfAConstantEntry_GetsTheSameReports(string operand, string expected) =>
        AtEditions([2002], expected, edition =>
            Errors($"{Data}       01 C CONSTANT AS LENGTH OF\n", operand, $"           .\n{Procedure}           STOP RUN.\n", edition));
}
