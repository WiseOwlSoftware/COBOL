// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// An operand written where a condition is required, and which is none, gets one report at every edition. Which report it is
/// follows from the clause that governs the position:
/// <list type="bullet">
///   <item>SEARCH ALL admits a condition-name alone (§2023:14.9.37.2 Format 2; §1985:VI.6.22.2; §2002:14.8.34.1; §2014:14.9.34.1), so an
///   operand that names or is anything else is refused by that format (COBOL1757), and the left side of an equality by the KEY phrase
///   rule (§2023:14.9.37.3 SR8, COBOL1965).</item>
///   <item>SEARCH's condition-1 "may be any conditional expression" (§2023:14.9.37.3 SR6), as IF's and PERFORM UNTIL's is, so the same
///   operand is refused as no condition (§2023:8.8.4.2.1, COBOL2318).</item>
///   <item>EVALUATE TRUE pairs its subject with the object by Table 15 (§2023:14.9.13.3 SR10; §1985:VI.6.13.3 SR6, COBOL1634).</item>
///   <item>A word that identifies nothing breaks §2023:8.4.2.1 ("a statement shall contain a reference that uniquely identifies that
///   resource") in every position, and nothing can be said of its kind (COBOL1639).</item>
/// </list>
/// Each case gives the exact set of errors with the place of each, relative to the operand's line.
/// </summary>
public sealed class ConditionOperandReportTests
{
    private const string Switch = "           SWITCH-1 IS SW ON STATUS IS SW-ON";
    private const string Class = "           CLASS UCLASS IS \"A\" THRU \"C\"";

    /// <summary>The declarations. The general format of the SPECIAL-NAMES paragraph gives the order of its clauses: the switch before the
    /// class-name in §1985:VI.4.5.2 and §2002:12.2.6.1, after it from COBOL-2014 (§2023:12.3.7.2).</summary>
    private static string Data(int edition) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. CONDOPND.\n       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n"
        + "       SPECIAL-NAMES.\n" + (edition <= 2002 ? $"{Switch}\n{Class}.\n" : $"{Class}\n{Switch}.\n")
        + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 W PIC X.\n       01 W2 PIC 9.\n"
        + "       01 G1.\n          05 DUP PIC X.\n       01 G2.\n          05 DUP PIC X.\n"
        + "       01 T.\n          05 E OCCURS 3 ASCENDING KEY IS K INDEXED BY IX.\n             10 K PIC 9.\n                88 CN VALUE 1.\n"
        + "             10 Q PIC 9.\n                88 CN2 VALUE 1.\n"
        + "       PROCEDURE DIVISION.\n       PARA-1.\n";

    /// <summary>The errors of the statement whose operand stands alone on a line in area B, each as "code@column of the operand's line";
    /// an error on any other line keeps its line, so it matches no expectation. Empty for a program the edition accepts.</summary>
    private static string Errors(string before, string operand, string after, int edition)
    {
        string head = Data(edition) + before;
        string source = head + "\n           " + operand + "\n" + after + "\n           STOP RUN.\n";
        int line = head.Count(static c => c == '\n') + 2;
        var (ok, errors) = EditionHarness.Compile(source, edition);
        var places = errors.Select(e => Regex.Match(e.ToString(), @"\((\d+),(\d+)\): error (COBOL\d+)")).Select(m =>
        {
            Assert.True(m.Success);
            return m.Groups[3].Value + "@" + (m.Groups[1].Value == line.ToString(System.Globalization.CultureInfo.InvariantCulture)
                ? "" : m.Groups[1].Value + ",") + m.Groups[2].Value;
        }).ToArray();
        Assert.Equal(places.Length == 0, ok);
        return string.Join(' ', places);
    }

    private static void AtEveryEdition(string expected, Func<int, string> errors)
    {
        foreach (int edition in new[] { 85, 2002, 2014, 2023 }) Assert.Equal($"{edition}: {expected}", $"{edition}: {errors(edition)}");
    }

    [Theory]
    [InlineData("CN (IX)", "")]                                  // condition-name-1
    [InlineData("K (IX) = 1", "")]                               // data-name-1 IS EQUAL TO literal-1
    [InlineData("K (IX) = 1 AND CN (IX)", "")]
    [InlineData("W", "COBOL1757@12")]                            // a data item
    [InlineData("(W)", "COBOL1757@12")]
    [InlineData("W (1:1)", "COBOL1757@12")]
    [InlineData("K (IX)", "COBOL1757@12")]                       // the key itself, with no relation
    [InlineData("K", "COBOL1757@12")]                            // and with no subscript: a subscript would not make it a condition-name
    [InlineData("\"A\"", "COBOL1757@12")]                        // literals
    [InlineData("5", "COBOL1757@12")]
    [InlineData("ZERO", "COBOL1757@12")]
    [InlineData("W2 + 1", "COBOL1757@12")]                       // an arithmetic expression
    [InlineData("TRUE", "COBOL1757@12")]                         // a truth word
    [InlineData("IX", "COBOL1757@12")]                           // an index-name
    [InlineData("SW", "COBOL1757@12")]                           // a mnemonic-name
    [InlineData("SW-ON", "COBOL1757@12")]                        // a switch-status condition is condition-1's, not condition-name-1's
    [InlineData("UCLASS", "COBOL1757@12")]                       // a class-name
    [InlineData("PARA-1", "COBOL1757@12")]                       // a paragraph-name
    [InlineData("(CN (IX))", "COBOL1757@12")]                    // the format prints no parenthesis
    [InlineData("NOPE", "COBOL1639@12")]                         // no declaration
    [InlineData("(NOPE)", "COBOL1639@13")]
    [InlineData("NOPE (IX)", "COBOL1639@12")]
    [InlineData("DUP", "COBOL1639@12")]                          // two declarations
    [InlineData("CN OF W", "COBOL1639@12")]                      // a condition-name the qualifier does not reach
    [InlineData("CN2 (IX)", "COBOL1965@12")]                     // its data-name is no key (SR9)
    [InlineData("K (IX) = 1 AND W", "COBOL1757@27")]             // no abbreviated relation: Format 2 writes data-name-2 out
    [InlineData("K (IX) = 1 AND NOPE", "COBOL1639@27")]
    [InlineData("CN (IX) AND W", "COBOL1757@24")]
    [InlineData("W AND K (IX) = 1", "COBOL1757@12")]
    [InlineData("W AND W2", "COBOL1757@12 COBOL1757@18")]        // two operands, one report each
    [InlineData("W = 1", "COBOL1965@12")]                        // the KEY side of the relation
    [InlineData("K = 1", "COBOL1965@12")]
    [InlineData("Q = 1", "COBOL1965@12")]
    [InlineData("W (IX) = 1", "COBOL1965@12")]
    [InlineData("PARA-1 = 1", "COBOL1965@12")]
    [InlineData("NOPE = 1", "COBOL1639@12")]
    [InlineData("DUP = 1", "COBOL1639@12")]
    [InlineData("CN (IX) = 1", "COBOL1757@12")]
    [InlineData("W = NOPE", "COBOL1965@12 COBOL1639@16")]        // the sending side still answers for itself
    [InlineData("K (IX) = NOPE (IX)", "COBOL1639@21")]
    [InlineData("K (IX) = K", "COBOL1966@21")]                   // SR10
    [InlineData("K (1) = 1", "COBOL1965@12")]                    // SR8
    [InlineData("K (IX 1) = 1", "COBOL2097@12")]                 // a wrong number of subscripts: §2023:8.4.2.3.3 SR3 alone
    [InlineData("K (1 IX) = 1", "COBOL2097@12")]
    [InlineData("CN (1 IX)", "COBOL2097@12")]
    public void SearchAll(string when, string expected) =>
        AtEveryEdition(expected, e => Errors("           SEARCH ALL E WHEN", when, "               CONTINUE\n           END-SEARCH.", e));

    /// <summary>§2002:14.8.34.2 SR7 (§2014:14.9.34.2 SR7, §2023:14.9.37.3 SR9) requires the condition-name to be "subscripted by the first
    /// index-name"; §1985:VI.6.22.3 SR4 has no such sentence, so there the table element without its subscript is the fault.</summary>
    [Theory]
    [InlineData(85, "COBOL2270@12")]
    [InlineData(2002, "COBOL1965@12")]
    [InlineData(2014, "COBOL1965@12")]
    [InlineData(2023, "COBOL1965@12")]
    public void SearchAll_AConditionNameWithoutItsSubscript(int edition, string expected) =>
        Assert.Equal(expected, Errors("           SEARCH ALL E WHEN", "CN", "               CONTINUE\n           END-SEARCH.", edition));

    /// <summary>A KEY phrase whose data-name identifies nothing (§2023:13.18.38.3 SR3) leaves the keys of the table unknown. That is one fault,
    /// reported at the OCCURS clause, and no operand of the WHEN phrase is refused for it. A name written in the WHEN phrase that identifies
    /// nothing is a fault of its own (§2023:8.4.2.1).</summary>
    [Theory]
    [InlineData("K (IX) = 1", "")]
    [InlineData("CN (IX)", "")]
    [InlineData("K (IX) = 1 AND CN2 (IX)", "")]
    [InlineData("NOK (IX) = 1", " COBOL1639@{0},12")]
    [InlineData("W", " COBOL1757@{0},12")]
    public void SearchAll_WithARefusedKeyPhrase(string when, string expected)
    {
        foreach (int edition in new[] { 85, 2002, 2014, 2023 })
        {
            string head = Data(edition).Replace("KEY IS K ", "KEY IS NOK ") + "           SEARCH ALL E WHEN\n";
            var (_, errors) = EditionHarness.Compile(head + $"           {when}\n               CONTINUE\n           END-SEARCH.\n           STOP RUN.\n", edition);
            string places = string.Join(' ', errors.Select(e => Regex.Replace(e.ToString(), @"^.*?\((\d+),(\d+)\): error (COBOL\d+)[\s\S]*$", "$3@$1,$2")));
            Assert.Equal($"{edition}: COBOL2353@17,16" + string.Format(System.Globalization.CultureInfo.InvariantCulture, expected, head.Count(static c => c == '\n') + 1),
                $"{edition}: {places}");
        }
    }

    [Theory]
    [InlineData("CN (IX)", "")]
    [InlineData("SW-ON", "")]
    [InlineData("K (IX) = 1 AND 2", "")]                         // an abbreviated relation
    [InlineData("W", "COBOL2318@12")]
    [InlineData("(W)", "COBOL2318@12")]
    [InlineData("K (IX)", "COBOL2318@12")]
    [InlineData("5", "COBOL2318@12")]
    [InlineData("TRUE", "COBOL2318@12")]
    [InlineData("UCLASS", "COBOL2318@12")]
    [InlineData("NOPE", "COBOL1639@12")]
    [InlineData("DUP", "COBOL1639@12")]
    [InlineData("CN (IX) AND W", "COBOL2318@24")]
    [InlineData("W AND W2", "COBOL2318@12 COBOL2318@18")]
    [InlineData("W OR NOPE", "COBOL2318@12 COBOL1639@17")]
    public void SearchIfAndPerformUntil(string condition, string expected)
    {
        AtEveryEdition(expected, e => Errors("           SEARCH E WHEN", condition, "               CONTINUE\n           END-SEARCH.", e));
        AtEveryEdition(expected, e => Errors("           IF", condition, "               CONTINUE\n           END-IF.", e));
        AtEveryEdition(expected, e => Errors("           PERFORM UNTIL", condition, "               CONTINUE\n           END-PERFORM.", e));
    }

    [Theory]
    [InlineData("CN (IX)", "")]
    [InlineData("W", "COBOL1634@12")]
    [InlineData("K (IX)", "COBOL1634@12")]
    [InlineData("5", "COBOL1634@12")]
    [InlineData("IX", "COBOL1634@12")]
    [InlineData("NOPE", "COBOL1639@12")]                         // declared as a condition-name it would be a permitted object
    [InlineData("(NOPE)", "COBOL1639@13")]
    [InlineData("DUP", "COBOL1639@12")]
    [InlineData("PARA-1", "COBOL1639@12")]
    public void EvaluateTrue(string selectionObject, string expected) =>
        AtEveryEdition(expected, e => Errors("           EVALUATE TRUE WHEN", selectionObject, "               CONTINUE\n           END-EVALUATE.", e));

    /// <summary>The selection subject is one operand of every pair, so a subject that identifies nothing is reported once.</summary>
    [Theory]
    [InlineData("NOPE", "COBOL1639@12")]
    [InlineData("DUP", "COBOL1639@12")]
    public void EvaluateSubject(string subject, string expected) =>
        AtEveryEdition(expected, e => Errors("           EVALUATE", subject, "               WHEN TRUE CONTINUE\n               WHEN FALSE CONTINUE\n           END-EVALUATE.", e));

    /// <summary>A dynamic-capacity table in another table takes the bound of its scan from the occurrence a WHEN phrase names
    /// (§2023:14.9.37.4 GR1). A WHEN operand in error may be the one that was to name it, so its own report is the only one; a WHEN phrase
    /// without error that references no element of the table leaves the search unbounded (COBOL2075). The table begins with COBOL-2014.</summary>
    [Theory]
    [InlineData("SEARCH ALL", "K (IA IX) = 1", "")]
    [InlineData("SEARCH ALL", "Q (IA IX) = 1", "COBOL1965@19,12")]
    [InlineData("SEARCH ALL", "W", "COBOL1757@19,12")]
    [InlineData("SEARCH ALL", "NOPE = 1", "COBOL1639@19,12")]
    [InlineData("SEARCH", "Q (IA IX) = 1", "")]
    [InlineData("SEARCH", "NOPE = 1", "COBOL1639@19,12")]
    [InlineData("SEARCH", "W = 1", "COBOL2075@18,*")]
    public void ANestedDynamicTable(string verb, string when, string expected)
    {
        string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. CONDDYN.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
            + "       01 W PIC 9.\n       01 T.\n          05 A OCCURS 2 INDEXED BY IA.\n             10 E OCCURS DYNAMIC CAPACITY IN C\n"
            + "                ASCENDING KEY IS K INDEXED BY IX.\n                15 K PIC 9.\n                15 Q PIC 9.\n"
            + "       PROCEDURE DIVISION.\n       PARA-1.\n           MOVE 1 TO W.\n           SET IA TO 1.\n           SET IX TO 1.\n"
            + $"           DISPLAY W.\n           {verb} E WHEN\n           {when}\n               CONTINUE\n           END-SEARCH.\n           STOP RUN.\n";
        foreach (int edition in new[] { 2014, 2023 })
        {
            var (_, errors) = EditionHarness.Compile(source, edition);
            string places = string.Join(' ', errors.Select(e => Regex.Replace(e.ToString(), @"^.*?\((\d+),(\d+)\): error (COBOL\d+)[\s\S]*$", "$3@$1,$2")));
            Assert.Equal($"{edition}: {expected.Replace("18,*", $"18,{13 + verb.Length}")}", $"{edition}: {places}");
        }
    }
}
