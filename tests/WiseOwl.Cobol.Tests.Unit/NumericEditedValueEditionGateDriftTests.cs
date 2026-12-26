// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONE RULE, EVERY FORMAT: ISO §2023:13.18.63.3 SR6's edition reaches every general format of the VALUE clause
/// that SR6 lets carry a numeric literal on a numeric-edited subject, and the formats it leaves out take none.
///
/// <para>SR6 — "If the item is of category numeric-edited, then, subject to Syntax rules 2 and 3, literals in
/// formats 1, 2, and 4 of the VALUE clause may be numeric when they shall be converted to their numeric-edited
/// forms according to the rules for the MOVE statement" — is the only rule that admits a numeric literal on a
/// numeric-edited subject, and Annex E.3.3 item 43 dates it as a COBOL-2023 addition. Format 3, the condition-name
/// VALUE, is not in its list: a condition-name over a numeric-edited item writes the edited image (SR7) at every
/// edition, and a numeric literal there is refused at every edition (kb/Work PB7278).</para>
///
/// <para><b>Why a property and not only a golden.</b> The rule was written down TWICE — its literal-FORM half in
/// <c>ValueLiteralScreen.ValidateValueCategory</c>, which the item VALUE, the level-88 set and the group VALUE all funnel
/// through, and its EDITION half inline in <c>ValueLiteralScreen.ScreenValueLiteral</c>, which only the item VALUE
/// reaches. The two places covered different formats, so at <c>--std 85</c> the format-1 spelling
/// <c>01 X PIC ZZ9.99 VALUE 10.</c> was refused while a format-4 report entry
/// <c>03 COLUMN 1 PIC ZZ9.99 VALUE 10.</c> was accepted and printed the COBOL-2023 edited image. A corpus fixture
/// pins each of those programs; this pins the PROPERTY across the formats, so a new site — or one that stops
/// consulting the screen — fails here rather than in a user's program at the wrong edition.</para>
/// </summary>
public sealed class NumericEditedValueEditionGateDriftTests
{
    /// <summary>Every general format of the VALUE clause that §2023:13.18.63.3 SR6 names, each carrying a numeric
    /// literal on a numeric-edited subject — the exact construct Annex E.3.3 item 43 introduced. The literal zero
    /// is a numeric literal like any other: SR6's last sentence ("the integer and decimal forms
    /// of the literal zero may also be specified for either format") separates the fixed-point from the
    /// floating-point formats inside the 2023 permission and exempts nothing below it.</summary>
    public static TheoryData<string, string> GatedFormats() => new()
    {
        { "FORMAT1-item-zero", Data("       01  X  PIC ZZ9 VALUE 0.\r\n") },
        { "FORMAT1-item-decimal-zero", Data("       01  X  PIC ZZ9.99 VALUE 0.0.\r\n") },
        { "FORMAT1-item-float-edited-zero", Data("       01  X  PIC -9.9(3)E+99 VALUE 0.\r\n") },
        { "FORMAT1-item", Data("       01  X  PIC ZZ9.99 VALUE 10.\r\n") },
        { "FORMAT2-table", Data("       01  T.\r\n"
            + "           05  E  PIC ZZ9.99 OCCURS 2 VALUE 10 FROM (1) TO (2).\r\n") },
        { "FORMAT4-report-section", Report("           03  COLUMN 1 PIC ZZ9.99 VALUE 10.\r\n") },
    };

    /// <summary>Below the edition that introduced it (Annex E.3.3 item 43), EVERY format is refused by name.</summary>
    [Theory]
    [MemberData(nameof(GatedFormats))]
    public void NumericLiteralOnANumericEditedSubject_IsRefusedBelow2023_InEveryFormat(string label, string src)
    {
        // A floating-point edited subject is itself a COBOL-2002 construct: at 85 its PICTURE's own gate refuses the entry
        // alone (VersionConformancePass, which this data-binder harness does not run), and no VALUE rule is asked of it
        // (kb/Work PB7430; EditionGateAloneTests). Its numeric literal is measured where the subject exists.
        int[] editions = label.Contains("float-edited", StringComparison.Ordinal) ? [2002, 2014] : [85, 2002, 2014];
        foreach (int edition in editions)
            Assert.True(Bind(label + edition, src, edition).Any(d => d.Contains("COBOL0900", StringComparison.Ordinal)),
                $"{label} at --std {edition}: a numeric literal on a numeric-edited subject drew no COBOL0900. "
                + "ISO §2023:13.18.63.3 SR6's permission is a COBOL-2023 addition (Annex E.3.3 item 43), so every "
                + "format it reaches shall be refused below that edition — this format's arm stopped consulting "
                + "the one screen (kb/Work PB921).");
    }

    /// <summary>And at the edition that introduced it, NONE of them is — the over-rejection half of the same
    /// property, which is what a gate widened to more formats can get wrong.</summary>
    [Theory]
    [MemberData(nameof(GatedFormats))]
    public void NumericLiteralOnANumericEditedSubject_IsAcceptedAt2023_InEveryFormat(string label, string src)
        => Assert.DoesNotContain(Bind(label + "2023", src, 2023),
            d => d.Contains("COBOL0900", StringComparison.Ordinal));

    /// <summary>Format 3 is not in SR6's list, and no earlier edition admits the numeric literal either
    /// (§2014:13.18.63.2 SR4, §2002:13.16.61.2 SR4, §1985:VI.5.15.4 GR1b), so a condition-name's numeric literal over a
    /// numeric-edited conditional variable is refused at EVERY edition, once, by the literal-class diagnostic and not by
    /// the edition gate (kb/Work PB7278).</summary>
    [Theory]
    [InlineData("FORMAT3-condition-name", "       01  X  PIC ZZ9.99.\r\n           88  X-TEN  VALUE 10.\r\n")]
    [InlineData("FORMAT3-condition-name-zero", "       01  X  PIC ZZ9.\r\n           88  X-ZERO  VALUE 0.\r\n")]
    [InlineData("FORMAT3-condition-name-range", "       01  X  PIC ZZ9.99.\r\n           88  X-RANGE  VALUE 1 THRU 9.\r\n")]
    public void NumericLiteralOnANumericEditedConditionName_IsRefusedAtEveryEdition(string label, string ws)
    {
        foreach (int edition in new[] { 85, 2002, 2014, 2023 })
        {
            List<string> diagnostics = Bind(label + edition, Data(ws), edition);
            Assert.Single(diagnostics, d => d.Contains("COBOL1657", StringComparison.Ordinal));
            Assert.DoesNotContain(diagnostics, d => d.Contains("COBOL0900", StringComparison.Ordinal));
        }
    }

    /// <summary>The operands SR6's edition does NOT gate, at the LOWEST edition — the screen's complement: the
    /// figurative constant ZERO or ZEROES (no numeric literal; Annex E.2 item 28 changed only its stored image at
    /// 2023) and §2023:13.18.63.3 SR7's alphanumeric/national edited image, which was always the pre-2023 spelling.
    /// None of these may be refused at COBOL-85.</summary>
    [Theory]
    [InlineData("EDITED-IMAGE", "       01  X  PIC ZZ9.99 VALUE \" 10.00\".\r\n")]
    [InlineData("COND-EDITED-IMAGE", "       01  X  PIC ZZ9.99.\r\n           88  X-TEN  VALUE \" 10.00\".\r\n")]
    [InlineData("FIGURATIVE-ZERO", "       01  X  PIC ZZ9 VALUE ZERO.\r\n")]
    [InlineData("COND-FIGURATIVE-ZERO", "       01  X  PIC ZZ9.\r\n           88  X-ZERO  VALUE ZERO.\r\n")]
    [InlineData("NOT-NUMERIC-EDITED", "       01  X  PIC 9(3) VALUE 10.\r\n")]
    public void TheLiteralsSr6DoesNotGate_AreNotRefusedAtTheLowestEdition(string label, string ws)
        => Assert.DoesNotContain(Bind(label, Data(ws), 85),
            d => d.Contains("COBOL0900", StringComparison.Ordinal));

    // ── harness ─────────────────────────────────────────────────────────────────────────────────────────────

    private static string Data(string ws) =>
        "       IDENTIFICATION DIVISION.\r\n"
        + "       PROGRAM-ID. NEVGATE.\r\n"
        + "       DATA DIVISION.\r\n"
        + "       WORKING-STORAGE SECTION.\r\n"
        + ws
        + "       PROCEDURE DIVISION.\r\n"
        + "       MAIN-PARA.\r\n"
        + "           STOP RUN.\r\n";

    private static string Report(string entry) =>
        "       IDENTIFICATION DIVISION.\r\n"
        + "       PROGRAM-ID. NEVGATER.\r\n"
        + "       ENVIRONMENT DIVISION.\r\n"
        + "       INPUT-OUTPUT SECTION.\r\n"
        + "       FILE-CONTROL.\r\n"
        + "           SELECT PRT ASSIGN TO \"nevgater.txt\".\r\n"
        + "       DATA DIVISION.\r\n"
        + "       FILE SECTION.\r\n"
        + "       FD  PRT REPORT IS R-NE.\r\n"
        + "       REPORT SECTION.\r\n"
        + "       RD  R-NE PAGE LIMIT 20 LINES.\r\n"
        + "       01  DET TYPE DE LINE PLUS 1.\r\n"
        + entry
        + "       PROCEDURE DIVISION.\r\n"
        + "       MAIN-PARA.\r\n"
        + "           STOP RUN.\r\n";

    private static List<string> Bind(string label, string src, int edition)
    {
        string path = Path.Combine(Path.GetTempPath(),
            "cn_nevgate_" + new string(label.Where(char.IsLetterOrDigit).ToArray())
            + "_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, src);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(85) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            Assert.NotNull(tree);
            var program = tree!.compilationGroup().SelectMany(g => g.programUnit()).First();
            var binder = new DataBinder(new EditionContext(EditionInfo.Of(edition)));
            binder.Bind(program);
            return binder.Edition.Diagnostics.ToList();
        }
        finally
        {
            FileHarness.TryDelete(path);
        }
    }
}
