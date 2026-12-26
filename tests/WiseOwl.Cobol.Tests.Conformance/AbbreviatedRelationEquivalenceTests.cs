// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ AN ABBREVIATED COMBINED RELATION CONDITION IS ITS EXPANSION (kb/Work PB7432). §2002:8.8.4.2.4.3 GR1 /
/// §2023:8.8.4.12.4 GR1: "The effect of using abbreviations is as if the last preceding stated subject were inserted in place
/// of the omitted subject, and the last stated relational operator were inserted in place of the omitted relational
/// operator." So every rule a relation enforces (class and category compatibility, the index, pointer and object-reference
/// pairs, a multi-character ALL literal against a numeric item) is asked of each implied relation exactly as of the written
/// one, at every edition.
/// <para>Three things are NOT an implied relation, and the tests pin each:</para>
/// <list type="bullet">
/// <item>A boolean operand after a connective is a complete simple condition (§2002:8.8.4.1.2, §2023:8.8.4.3), and "the
/// insertion of an omitted subject and/or relational operator terminates once a complete simple condition is encountered"
/// (the same GR1). <c>X = "A" OR B"1"</c> is <c>(X = "A") OR B"1"</c>, which is legal, and a boolean item longer than one
/// position there breaks the simple boolean condition's own SR1.</item>
/// <item>No relation may be abbreviated after a boolean relation (§2023:8.8.4.12.3 SR1).</item>
/// <item>Parentheses end the consecutive sequence (§2023:8.8.4.12.1: "no parentheses are used within such a consecutive
/// sequence"), so a bare operand inside them is no condition.</item>
/// </list>
/// </summary>
public sealed class AbbreviatedRelationEquivalenceTests
{
    private const string Ws85 = "01 X PIC X(4).|01 N PIC 9(4).|01 NI PIC 9V9.|01 T.|   05 E PIC X OCCURS 4 INDEXED BY I.|"
        + "01 G.|   05 G1 PIC X.|   05 G2 PIC 9.";

    private const string Ws2002 = Ws85 + "|01 B PIC 1(4).|01 B1 PIC 1 VALUE B\"1\".|01 B0 PIC 1 VALUE B\"0\".|"
        + "01 NN PIC N(4).|01 P USAGE POINTER.|01 Q USAGE POINTER.|01 O USAGE OBJECT REFERENCE.";

    private static string Program(int edition, string statements) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB7432.\n       DATA DIVISION.\n"
        + "       WORKING-STORAGE SECTION.\n"
        + string.Concat((edition < 2002 ? Ws85 : Ws2002).Split('|').Select(l => "       " + l + "\n"))
        + "       PROCEDURE DIVISION.\n       MAIN.\n"
        + string.Concat(statements.Split('|').Select(l => "           " + l + "\n"))
        + "           STOP RUN.\n";

    private static string[] Codes(int edition, string condition) =>
        [.. EditionHarness.GetDiagnostics(Program(edition, $"IF {condition}|    DISPLAY \"Y\"|END-IF."), edition)
            .Select(d => Regex.Match(d.ToString(), @"COBOL\d{4}").Value).Order()];

    /// <summary>Each row's abbreviated condition draws exactly the diagnostics of its expansion; <paramref name="code"/> is
    /// the relation rule both break, or null for a legal pair.</summary>
    [Theory]
    // §1985:VI.6.3.1.1.2 / §2023:8.8.4.2.5 — a noninteger numeric operand against a character operand
    [InlineData(85, "X = \"A\" OR NI", "X = \"A\" OR X = NI", "COBOL2532")]
    [InlineData(85, "X = \"A\" OR \"B\" OR NI", "X = \"A\" OR X = \"B\" OR X = NI", "COBOL2532")]
    [InlineData(85, "X NOT = \"A\" AND NOT > \"B\" OR NI", "X NOT = \"A\" AND X NOT > \"B\" OR X NOT > NI", "COBOL2532")]
    [InlineData(85, "G = \"AB\" OR NI", "G = \"AB\" OR G = NI", "COBOL2532")]
    [InlineData(2002, "X = \"A\" OR NI", "X = \"A\" OR X = NI", "COBOL2532")]
    [InlineData(2023, "X NOT = \"A\" AND NOT > \"B\" OR NI", "X NOT = \"A\" AND X NOT > \"B\" OR X NOT > NI", "COBOL2532")]
    // §1985:VI.6.3.1.1.3 / §2023:8.8.4.2.13 — the index pairs
    [InlineData(85, "I = 1 OR X", "I = 1 OR I = X", "COBOL2533")]
    [InlineData(2023, "I = 1 OR X", "I = 1 OR I = X", "COBOL2533")]
    // the pointer and object-reference comparisons (§2023:8.8.4.2.16, §2023:8.8.4.2.15)
    [InlineData(2002, "P = Q OR X", "P = Q OR P = X", "COBOL0869")]
    [InlineData(2002, "X = \"A\" OR P", "X = \"A\" OR X = P", "COBOL0869")]
    [InlineData(2023, "P = Q OR > Q", "P = Q OR P > Q", "COBOL0869")]
    [InlineData(2002, "O = O OR X", "O = O OR O = X", "COBOL0868")]
    // a boolean object written with its operator is an implied relation like any other (§2023:8.8.4.2.2)
    [InlineData(2002, "X = \"A\" OR = B\"1\"", "X = \"A\" OR X = B\"1\"", "COBOL5995")]
    // a multi-character ALL literal compared with a numeric item, removed by COBOL-2002 (§2023:8.3.3.6.3 SR3)
    [InlineData(2002, "N = 1 OR ALL \"12\"", "N = 1 OR N = ALL \"12\"", "COBOL0902")]
    // legal pairs
    [InlineData(85, "X = \"A\" OR \"B\"", "X = \"A\" OR X = \"B\"", null)]
    [InlineData(85, "N > 1 OR \"AB\"", "N > 1 OR N > \"AB\"", null)]
    [InlineData(2002, "X = \"A\" OR N\"B\"", "X = \"A\" OR X = N\"B\"", null)]
    [InlineData(2023, "N = 1 OR > 5", "N = 1 OR N > 5", null)]
    public void AnAbbreviatedRelation_IsAskedEveryRuleItsExpansionIs(int edition, string abbreviated, string expanded, string? code)
    {
        string[] fromExpanded = Codes(edition, expanded);
        Assert.Equal(fromExpanded, Codes(edition, abbreviated));
        if (code is null) Assert.Empty(fromExpanded);
        else Assert.Equal([code], fromExpanded.Distinct());
    }

    /// <summary>A boolean operand after the connective ends the insertion (GR1): it is a simple boolean condition of its own,
    /// true for 1 and false for 0 (§2002:8.8.4.1.2.3 GR1), never the object of an implied relation.</summary>
    [Fact]
    public void ABooleanOperandAfterTheConnective_IsACompleteSimpleCondition()
    {
        var (ok, stdout, detail) = EditionHarness.CompileAndRun(Program(2002,
            "MOVE \"Z\" TO X.|"
            + "IF X = \"A\" OR B\"1\" DISPLAY \"T1\" ELSE DISPLAY \"F1\" END-IF.|"
            + "IF X = \"A\" OR B\"0\" DISPLAY \"T2\" ELSE DISPLAY \"F2\" END-IF.|"
            + "IF X = \"A\" OR B1 DISPLAY \"T3\" ELSE DISPLAY \"F3\" END-IF.|"
            + "IF X = \"A\" OR NOT B0 DISPLAY \"T4\" ELSE DISPLAY \"F4\" END-IF.|"
            + "IF X = \"Z\" AND B0 DISPLAY \"T5\" ELSE DISPLAY \"F5\" END-IF."), 2002);
        Assert.True(ok, detail);
        Assert.Equal(["T1", "F2", "T3", "T4", "F5"], stdout.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries));
    }

    /// <summary>The rules that make the abbreviated form differ from its expansion, each the abbreviated form's own: a
    /// boolean item longer than one position as the simple boolean condition (§2002:8.8.4.1.2.2 SR1), an abbreviation after a
    /// boolean relation (§2023:8.8.4.12.3 SR1), and a bare operand inside parentheses, which end the sequence
    /// (§2023:8.8.4.12.1).</summary>
    [Theory]
    [InlineData(2002, "X = \"A\" OR B", "COBOL1511")]
    [InlineData(2023, "B = B\"1\" OR \"A\"", "COBOL2723")]
    [InlineData(2002, "B = B\"1\" OR > B\"0\"", "COBOL2723")]
    [InlineData(85, "X = \"A\" OR (\"B\" OR \"C\")", "COBOL2318")]
    public void TheAbbreviatedFormsOwnRules(int edition, string condition, string code)
    {
        string[] codes = Codes(edition, condition);
        Assert.NotEmpty(codes);
        Assert.All(codes, c => Assert.Equal(code, c));
    }
}
