// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ TWO DESCRIPTIONS OF AN EXTERNAL FILE THAT DISAGREE ARE REFUSED UNLESS AN ACTIVATION CAN RAISE THE CONDITION THE DIFFERENCE IS (kb/Work PB9326).
/// ISO §2023:14.8.4.1 has the check made when it "is enabled in both the activating and activated runtime elements"; §2023:14.6.13.1.3 lets the implementor refuse a group whose
/// fatal condition the compiler detects and whose checking is not enabled. A group with checking in one half only would run with no condition and two organizations of
/// one file, so it is refused; one with checking in both halves is compiled, and its CALL raises the condition (the suite's <c>suite23_ec_external_*</c> cases).
/// Which condition a difference is: §2023:14.8.4.4 with §2023:12.4.5.3 GR1 (the entry, the presence of FILE STATUS and RELATIVE KEY included), §2023:14.8.4.2 (the items' storage).
/// </summary>
public sealed class ExternalFileDisagreementCheckingTests
{
    private const string File = "EC-EXTERNAL-FILE-MISMATCH", Data = "EC-EXTERNAL-DATA-MISMATCH";

    private static string Turn(string? names, bool on = true) => names is null ? "" : $"\n       >>TURN {names} CHECKING {(on ? "ON" : "OFF")}";

    private static string Entry(string select, string fd) => $"""
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB9326"
            {select}.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL{fd}.
       01  XR PIC X(4).
       WORKING-STORAGE SECTION.
       01  E1 PIC 99 IS EXTERNAL.
       01  E2 PIC 99 IS EXTERNAL.
       01  S1 PIC XX IS EXTERNAL.
       01  S2 PIC XX IS EXTERNAL.
       01  NM PIC X(8) VALUE "PB9326S".
       01  I PIC 9.
""";

    /// <summary>PB9326M, which activates PB9326S by <paramref name="activation"/>. The checking before each program's environment division and the checking of the
    /// activating statement are apart: the group's directives are written at the two headers and before the statement.</summary>
    private static string Group(string? mainHeader, string? statement, string? subHeader, string selectM, string selectS, string fdM = "", string fdS = "",
        string activation = "CALL \"PB9326S\"") => $"""
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9326M.{Turn(mainHeader)}
{Entry(selectM, fdM)}
       PROCEDURE DIVISION.{Turn("EC-ALL", on: false)}{Turn(statement)}
       P1.
           {activation}.
           STOP RUN.{Turn("EC-ALL", on: false)}
       END PROGRAM PB9326M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9326S.{Turn(subHeader)}
{Entry(selectS, fdS)}
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM PB9326S.
""";

    private const string Sequential = " ORGANIZATION IS SEQUENTIAL", Relative = " ORGANIZATION IS RELATIVE";

    private static (bool Ok, IReadOnlyList<Diagnostic> Diagnostics) Compile(string source, int edition = 2023)
    {
        var (ok, diags) = EditionHarness.Compile(source, edition, format: InitialReferenceFormat.Fixed);
        return (ok, [.. diags]);
    }

    private static void Refused(string source, string code, int edition = 2023)
    {
        var (ok, diags) = Compile(source, edition);
        Assert.True(!ok && diags.Count == 1 && diags[0].Code == code, $"expected exactly {code}; got:\n  " + string.Join("\n  ", diags));
    }

    private static void Accepted(string source)
    {
        var (ok, diags) = Compile(source);
        Assert.True(ok, string.Join("\n  ", diags));
    }

    /// <summary>§2023:14.8.4.1: checking in one half only raises nothing, so the group is refused; in both halves it is compiled. The header of the
    /// activating program is no half of the check of the program it calls.</summary>
    [Theory]
    [InlineData(null, null, null, false)]
    [InlineData(null, null, File, false)]
    [InlineData(null, File, null, false)]
    [InlineData(File, File, null, false)]
    [InlineData(File, null, File, false)]
    [InlineData(null, File, File, true)]
    [InlineData(null, Data, Data, false)]
    [InlineData(null, Data, File, false)]
    [InlineData(null, "EC-EXTERNAL", "EC-ALL", true)]
    public void An_entry_that_differs_is_the_activations_only_with_both_halves(string? mainHeader, string? statement, string? subHeader, bool accepted)
    {
        string source = Group(mainHeader, statement, subHeader, Sequential, Relative);
        if (accepted) Accepted(source); else Refused(source, "COBOL6847");
    }

    /// <summary>The refusal stands where the later entry writes the clause that differs, and at the entry when it writes none. <paramref name="at"/> is that
    /// text, whose last occurrence in the source is the later entry's.</summary>
    [Theory]
    [InlineData(Sequential, Relative, "ORGANIZATION IS RELATIVE")]
    [InlineData(Sequential, Relative, "ORGANIZATION IS RELATIVE", 85)]
    [InlineData(Relative, "", "SELECT XF")]                                                      // the organization is not written, and differs
    [InlineData(" RESERVE 2 AREAS", " RESERVE 3 AREAS", "RESERVE 3")]
    [InlineData(" RESERVE 2 AREAS", "", "SELECT XF")]
    [InlineData(Relative + " ACCESS IS RANDOM\n            RELATIVE KEY IS E1", Relative + " ACCESS IS DYNAMIC\n            RELATIVE KEY IS E1", "ACCESS IS DYNAMIC")]
    [InlineData("", "", "OPTIONAL", 2023, "SELECT XF", "SELECT OPTIONAL XF")]
    [InlineData("", "", "ASSIGN TO \"OTHER\"", 2023, "ASSIGN TO \"PB9326\"", "ASSIGN TO \"OTHER\"")]
    public void The_refusal_stands_at_the_clause_that_differs(string selectM, string selectS, string at, int edition = 2023, string? replaced = null, string? by = null)
    {
        string source = Group(null, null, null, selectM, selectS).Replace("       >>TURN EC-ALL CHECKING OFF\n", "");   // which COBOL-85 has not
        if (replaced is not null)
        {
            int later = source.LastIndexOf(replaced, StringComparison.Ordinal);
            source = source[..later] + by + source[(later + replaced.Length)..];
        }
        int offset = source.LastIndexOf(at, StringComparison.Ordinal);
        int line = source[..offset].Count(c => c == '\n'), column = offset - source.LastIndexOf('\n', offset) - 1;

        var (_, diags) = Compile(source, edition);

        var stands = Assert.Single(diags, d => d.Code == "COBOL6847").Location!.Value;
        Assert.Equal((line, column), (stands.Line, stands.Column));
    }

    /// <summary>§2023:12.4.5.3 GR1 h) and i): a clause that one entry alone writes is a difference of the entries (FILE); two items of other storage break §2023:14.8.4.2 too
    /// (FILE or DATA).</summary>
    [Theory]
    [InlineData(" FILE STATUS IS S1", "", File, null)]
    [InlineData(" FILE STATUS IS S1", "", Data, "COBOL1573")]
    [InlineData(" FILE STATUS IS S1", " FILE STATUS IS S2", File, null)]
    [InlineData(" FILE STATUS IS S1", " FILE STATUS IS S2", Data, null)]
    [InlineData(" FILE STATUS IS S1", " FILE STATUS IS S2", "EC-EXTERNAL-FORMAT-CONFLICT", "COBOL1573")]
    [InlineData(Relative + " RELATIVE KEY IS E1", Relative, File, null)]
    [InlineData(Relative + " RELATIVE KEY IS E1", Relative, Data, "COBOL1575")]
    [InlineData(Relative + " RELATIVE KEY IS E1", Relative + " RELATIVE KEY IS E2", File, null)]
    [InlineData(Relative + " RELATIVE KEY IS E1", Relative + " RELATIVE KEY IS E2", Data, null)]
    public void A_status_or_a_relative_key_that_differs_is_the_condition_of_its_rule(string main, string sub, string enabled, string? refusal)
    {
        string source = Group(null, enabled, enabled, main, sub);
        if (refusal is null) Accepted(source); else Refused(source, refusal);
    }

    /// <summary>§2023:14.8.4.2: other LINAGE items are EC-EXTERNAL-DATA-MISMATCH; other integers break §2023:13.4.5.4 GR2 c), which has no condition.</summary>
    [Theory]
    [InlineData(" LINAGE IS E1", " LINAGE IS E2", Data, true)]
    [InlineData(" LINAGE IS E1", " LINAGE IS E2", File, false)]
    [InlineData(" LINAGE IS E1", " LINAGE IS E2", null, false)]
    [InlineData(" LINAGE IS E1", " LINAGE IS 10", Data, true)]
    [InlineData(" LINAGE IS 12", " LINAGE IS 10", Data, false)]
    [InlineData(" LINAGE IS E1", "", Data, false)]
    [InlineData(" LINAGE IS E1", " LINAGE IS E1", null, true)]
    public void Linage_items_are_the_conditions_and_linage_integers_are_not(string main, string sub, string? enabled, bool accepted)
    {
        string source = Group(null, enabled, enabled, "", "", main, sub);
        if (accepted) Accepted(source); else Refused(source, "COBOL6847");
    }

    /// <summary>The activating statement can be nested, and a CALL by an identifier may activate any program.</summary>
    [Theory]
    [InlineData("CALL NM", true)]
    [InlineData("IF I = 1 PERFORM 2 TIMES CALL \"PB9326S\" END-PERFORM END-IF", true)]
    [InlineData("CALL \"OTHER\"", true)]   // PB9326S is another compilation's to activate
    [InlineData("CONTINUE", true)]
    public void The_activation_is_found_wherever_it_is(string activation, bool accepted)
    {
        string source = Group(null, File, File, Sequential, Relative, activation: activation);
        if (accepted) Accepted(source); else Refused(source, "COBOL6847");
    }

    /// <summary>The editions before COBOL-2023 have no EC-EXTERNAL condition, so nothing answers for the difference but the refusal.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void Below_2023_the_difference_is_refused(int edition) =>
        Refused(Group(null, "EC-ALL", "EC-ALL", Sequential, Relative), "COBOL6847", edition);

    /// <summary>A function is an activated element too (§2023:14.8.4.1), and its reference may be in an operand of a condition.</summary>
    [Theory]
    [InlineData("COMPUTE I = FUNCTION PB9326F")]
    [InlineData("IF FUNCTION PB9326F = 1 CONTINUE END-IF")]
    [InlineData("PERFORM UNTIL FUNCTION PB9326F = 1 CONTINUE END-PERFORM")]
    public void A_function_reference_is_an_activation(string statement)
    {
        string Source(string? checking) => $"""
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB9326F.{Turn(checking)}
{Entry(Relative, "")}
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       P1.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION PB9326F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9326M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB9326F.
{Entry(Sequential, "").Replace("       ENVIRONMENT DIVISION.\n", "", StringComparison.Ordinal).Replace("       ENVIRONMENT DIVISION.\r\n", "", StringComparison.Ordinal)}
       PROCEDURE DIVISION.
       P1.
           {statement}.
           STOP RUN.
       END PROGRAM PB9326M.
""";
        Accepted(Source(File));
        Refused(Source(null), "COBOL6847");
    }
}
