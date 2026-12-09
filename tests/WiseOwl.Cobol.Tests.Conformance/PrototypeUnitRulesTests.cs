// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ISO §2023:10.6 — the prototype source-unit rules, over EVERY prototype kind (kb/Work PB894). §2023:10.6.2 SR4 says its
/// six restrictions "apply to program prototypes, function prototypes, and method prototypes", so each restriction
/// is asserted on a PROGRAM prototype AND on a FUNCTION prototype: a screen that one arm reaches and the other
/// does not is exactly the two-arm shape this repository keeps producing. Each program carries ONE violation, and
/// the legal twin (<see cref="LinkageAndHeaderOnly_AdmittedSpecialNames_Compile"/>) proves the screen does not
/// over-reject what SR4 c) and e) admit.
/// </summary>
public sealed class PrototypeUnitRulesTests
{
    private const string PrototypeBody = "COBOL2272";
    private const string PrototypeUnitFormat = "COBOL2274";

    private static string Prototype(bool function, string name, string options = "", string environment = "",
        string data = "", string procedure = "", bool endMarker = true)
    {
        string id = function ? "FUNCTION-ID" : "PROGRAM-ID";
        string end = function ? "END FUNCTION" : "END PROGRAM";
        string returning = function ? " RETURNING L-R" : "";
        return $"""
            IDENTIFICATION DIVISION.
            {id}. {name} IS PROTOTYPE.
            {options}
            {environment}
            DATA DIVISION.
            {data}
            LINKAGE SECTION.
            01 L-N PIC 9(4).
            01 L-R PIC 9(4).
            PROCEDURE DIVISION USING L-N{returning}.
            {procedure}
            {(endMarker ? $"{end} {name}." : "")}
            IDENTIFICATION DIVISION.
            PROGRAM-ID. M{name}.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            END PROGRAM M{name}.

            """;
    }

    /// <summary>SR4 a) — "The identification division shall not contain an ARITHMETIC clause."</summary>
    [Theory]
    [InlineData(false, "PUA1")]
    [InlineData(true, "FUA1")]
    public void Sr4a_ArithmeticClause_IsRefused(bool function, string name) =>
        EditionHarness.AssertHasDiagnostic(EditionHarness.GetDiagnostics(
            Prototype(function, name, options: "OPTIONS.\n    ARITHMETIC IS STANDARD-DECIMAL."), 2023), PrototypeBody);

    /// <summary>SR4 b) — "The environment division shall not contain an object-computer paragraph."</summary>
    [Theory]
    [InlineData(false, "PUB1")]
    [InlineData(true, "FUB1")]
    public void Sr4b_ObjectComputer_IsRefused(bool function, string name) =>
        EditionHarness.AssertHasDiagnostic(EditionHarness.GetDiagnostics(
            Prototype(function, name, environment: "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nOBJECT-COMPUTER. X."),
            2023), PrototypeBody);

    /// <summary>SR4 c) — the SPECIAL-NAMES paragraph admits only ALPHABET, CURRENCY, DECIMAL-POINT, LOCALE and
    /// SYMBOLIC CHARACTERS; a CLASS clause is none of them.</summary>
    [Theory]
    [InlineData(false, "PUC1")]
    [InlineData(true, "FUC1")]
    public void Sr4c_ClassClauseInSpecialNames_IsRefused(bool function, string name) =>
        EditionHarness.AssertHasDiagnostic(EditionHarness.GetDiagnostics(
            Prototype(function, name,
                environment: "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nSPECIAL-NAMES.\n    CLASS DIGIT-CLASS IS \"0\" THRU \"9\"."),
            2023), PrototypeBody);

    /// <summary>SR4 d) — "The environment division shall not contain an input-output section."</summary>
    [Theory]
    [InlineData(false, "PUD1")]
    [InlineData(true, "FUD1")]
    public void Sr4d_InputOutputSection_IsRefused(bool function, string name) =>
        EditionHarness.AssertHasDiagnostic(EditionHarness.GetDiagnostics(
            Prototype(function, name, environment: "ENVIRONMENT DIVISION.\nINPUT-OUTPUT SECTION."), 2023),
            PrototypeBody);

    /// <summary>SR4 e) — "The data division may contain only a linkage section."</summary>
    [Theory]
    [InlineData(false, "PUE1", "WORKING-STORAGE SECTION.\n01 W PIC 9.")]
    [InlineData(true, "FUE1", "WORKING-STORAGE SECTION.\n01 W PIC 9.")]
    [InlineData(false, "PUE2", "LOCAL-STORAGE SECTION.\n01 W PIC 9.")]
    [InlineData(true, "FUE2", "LOCAL-STORAGE SECTION.\n01 W PIC 9.")]
    public void Sr4e_NonLinkageSection_IsRefused(bool function, string name, string data) =>
        EditionHarness.AssertHasDiagnostic(EditionHarness.GetDiagnostics(Prototype(function, name, data: data), 2023),
            PrototypeBody);

    /// <summary>SR4 f) — "The procedure division shall contain only a procedure division header." Before PB894
    /// a FUNCTION prototype's statements compiled clean and silently vanished (a prototype emits no body). Each body
    /// element the grammar writes is its own row: a paragraph, a section, and a sentence with no paragraph-name.</summary>
    [Theory]
    [InlineData(false, "PUF1", "P-MAIN.\n    MOVE 1 TO L-R.")]
    [InlineData(true, "FUF1", "P-MAIN.\n    MOVE 1 TO L-R.")]
    [InlineData(false, "PUF2", "S-MAIN SECTION.")]
    [InlineData(true, "FUF2", "S-MAIN SECTION.")]
    [InlineData(false, "PUF3", "MOVE 1 TO L-R.")]
    [InlineData(true, "FUF3", "MOVE 1 TO L-R.")]
    public void Sr4f_ProcedureStatements_AreRefused(bool function, string name, string procedure) =>
        EditionHarness.AssertHasDiagnostic(EditionHarness.GetDiagnostics(
            Prototype(function, name, procedure: procedure), 2023), PrototypeBody);

    /// <summary>§2023:10.6.1 — the prototype formats print the end marker unbracketed.</summary>
    [Theory]
    [InlineData(false, "PUG1")]
    [InlineData(true, "FUG1")]
    public void MissingEndMarker_IsRefused(bool function, string name) =>
        EditionHarness.AssertHasDiagnostic(EditionHarness.GetDiagnostics(
            Prototype(function, name, endMarker: false), 2023), PrototypeUnitFormat);

    /// <summary>The admitted twin: a LINKAGE SECTION, a header-only procedure division and the SR4 c) clauses
    /// compile, for both kinds. ⛔ The assertion is that the COMPILE SUCCEEDS, not merely that 2272 is absent.</summary>
    [Theory]
    [InlineData(false, "PUH1")]
    [InlineData(true, "FUH1")]
    public void LinkageAndHeaderOnly_AdmittedSpecialNames_Compile(bool function, string name)
    {
        var (ok, diagnostics) = EditionHarness.Compile(Prototype(function, name,
            environment: "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nSPECIAL-NAMES.\n    DECIMAL-POINT IS COMMA."),
            2023);
        EditionHarness.AssertNoDiagnostic(diagnostics, PrototypeBody);
        Assert.True(ok, string.Join("\n", diagnostics));
    }

    /// <summary>kb/Work PB6587 - a unit kind the edition's gate refuses (a 2002 introduction at --std 85, COBOL0900) is asked
    /// nothing more: the body screen (COBOL2272) and the shape screen (COBOL2274, whose end-marker rule cites
    /// §1985:X.2.5.4 GR1) draw no second and third verdict. Both prototype kinds, without an end marker AND with a body.</summary>
    [Theory]
    [InlineData(false, "PUG1")]
    [InlineData(true, "FUG1")]
    public void PrototypeBelowItsIntroduction_DrawsTheGateAlone(bool function, string name)
    {
        var diagnostics = EditionHarness.GetDiagnostics(
            Prototype(function, name, procedure: "DISPLAY \"RAN\".", endMarker: false), 85);
        EditionHarness.AssertHasDiagnostic(diagnostics, "COBOL0900");
        EditionHarness.AssertNoDiagnostic(diagnostics, PrototypeBody);
        EditionHarness.AssertNoDiagnostic(diagnostics, PrototypeUnitFormat);
    }

    /// <summary>The in-force twin of the PB6587 rule: at the introducing edition the same units draw both screens.</summary>
    [Theory]
    [InlineData(false, "PUG2")]
    [InlineData(true, "FUG2")]
    public void PrototypeAtItsIntroduction_StillDrawsTheScreens(bool function, string name)
    {
        var diagnostics = EditionHarness.GetDiagnostics(
            Prototype(function, name, procedure: "DISPLAY \"RAN\".", endMarker: false), 2002);
        EditionHarness.AssertHasDiagnostic(diagnostics, PrototypeBody);
        EditionHarness.AssertHasDiagnostic(diagnostics, PrototypeUnitFormat);
    }

    /// <summary>An interface whose one method prototype carries <paramref name="environment"/> and <paramref name="data"/>.</summary>
    private static string MethodPrototype(string name, string environment = "", string data = "") => $"""
        IDENTIFICATION DIVISION.
        INTERFACE-ID. {name}.
        PROCEDURE DIVISION.
        METHOD-ID. PING.
        {environment}
        DATA DIVISION.
        {data}
        LINKAGE SECTION.
        01 L-N PIC 9(4).
        PROCEDURE DIVISION USING L-N.
        END METHOD PING.
        END INTERFACE {name}.

        """;

    /// <summary>⛔ ONE ERROR PER MISPLACED PART OF A METHOD PROTOTYPE (kb/Work PB6239). A method prototype is a method definition
    /// (§2023:9.3.7), so the method-definition rule refuses each of these parts (§2023:12.3.3 SR2, §2023:12.4.3 SR1, §2023:13.4.3 /
    /// §2023:13.5.3 / §2023:13.8.3 / §2023:13.9.3 SR1), and §2023:10.6.2 SR4b, SR4d and SR4e restate the restriction; the part drew
    /// both COBOL2644 or COBOL1519 and COBOL2272. LOCAL-STORAGE is a method's own section, so SR4 e) alone refuses it (COBOL2272).
    /// Each program carries one violation and draws exactly one error, with the code of the rule that owns it.</summary>
    [Theory]
    [InlineData("IMP1", "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nOBJECT-COMPUTER. X.", "", "COBOL2644")]
    [InlineData("IMP2", "ENVIRONMENT DIVISION.\nINPUT-OUTPUT SECTION.\nFILE-CONTROL.", "", "COBOL2644")]
    [InlineData("IMP3", "", "WORKING-STORAGE SECTION.\n01 W-N PIC 9.", "COBOL1519")]
    [InlineData("IMP4", "", "LOCAL-STORAGE SECTION.\n01 W-N PIC 9.", PrototypeBody)]
    public void MethodPrototype_MisplacedPart_DrawsOneError(string name, string environment, string data, string code)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(MethodPrototype(name, environment, data), 2023);
        Assert.False(ok);
        Assert.True(errors.Count == 1 && errors[0].Contains(code, StringComparison.Ordinal),
            $"expected exactly one error, {code}; got {errors.Count}:\n" + string.Join("\n", errors));
    }
}
