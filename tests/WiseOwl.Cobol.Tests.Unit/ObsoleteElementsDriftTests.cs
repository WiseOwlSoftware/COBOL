// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// §1985:I.1.5.2.3: "A conforming implementation of Standard COBOL is required to support obsolete language elements" and "must
/// provide a warning mechanism ... to indicate ... that a program contains obsolete language elements". The
/// warning is the construct registry's COBOL0903 verdict, driven by a row's <c>ObsoleteIn</c>; this class holds the rows that
/// carry <c>ObsoleteIn</c> 85 to the standard's list (§1985:C.1) and to the support the standard requires. The documentation half
/// ("Documentation associated with an implementation must identify all obsolete language elements") is the doc audit
/// <c>scripts/docchecks/manual.py</c> (the user manual's table against these same rows), because no compiler test opens a Markdown
/// file.
/// </summary>
public sealed class ObsoleteElementsDriftTests
{
    private const int FirstEdition = 85;

    private static IEnumerable<ConstructDialectStatus> ObsoleteIn1985() =>
        ConstructRegistry.Entries.Where(e => e.ObsoleteIn == FirstEdition);

    [Fact]
    public void EveryRowObsoleteAt85_CitesTheStandardsObsoleteElementList()
    {
        Assert.NotEmpty(ObsoleteIn1985());
        foreach (var row in ObsoleteIn1985())
            // The list's items are cited by the printed page they stand on, p.XVII-81 to p.XVII-86: an item number is no rule
            // designator of scripts/spec/citation.py.
            Assert.True(Enumerable.Range(81, 6).Any(p => row.Citation.Contains("p.XVII-" + p, StringComparison.Ordinal)),
                $"{row.Id} is obsolete at 85 but its citation names no printed page of the obsolete list (§1985:p.XVII-81 to p.XVII-86): {row.Citation}");
    }

    [Fact]
    public void AHiddenUseForDebuggingSection_IsReportedAtItsPhysicalColumn_NotTheResultantOne()
    {
        // §1985:p.XVII-86 (obsolete list item 18): the section the mode makes comment is still a use of the Debug module. Its COBOL0903 sits where the
        // reader sees the section header: line 11, column 8 of the fixed-form source.
        string source = string.Join('\n',
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. OUTR.", "       PROCEDURE DIVISION.", "       M0.",
            "           CALL \"INNR\".", "           STOP RUN.", "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. INNR.",
            "       PROCEDURE DIVISION.", "       DECLARATIVES.", "       DBG-SEC SECTION.",
            "           USE FOR DEBUGGING ON ALL PROCEDURES.", "       DBG-PARA.", "           DISPLAY \"DBG\".",
            "       END DECLARATIVES.", "       MAIN SECTION.", "       M1.", "           DISPLAY \"IN\".",
            "           EXIT PROGRAM.", "       END PROGRAM INNR.", "       END PROGRAM OUTR.") + "\n";
        string dir = ScratchDirectory.Create("obs85");
        try
        {
            string src = Path.Combine(dir, "hidden.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(85),
                SourceFormat: WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Fixed), new RoslynBackend());
            var warning = Assert.Single(r.Diagnostics.Warnings(), w => w.Code == "COBOL0903");
            Assert.Contains("hidden.cob(11,8)", warning.ToString(), StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]
    [InlineData(85, 0)]
    [InlineData(2002, 2)]
    public void NucleusDebuggingLinesAndTheirSwitch_AreObsoleteFrom2002_NotAt85(int edition, int warnings)
    {
        // kb/Work PB7315. §1985:VI.7.1 p1: "Debugging within the Nucleus module provides the user with debugging lines and a compile
        // time switch for debugging lines"; the obsolete list's item 18 (§1985:p.XVII-86) names the Debug module, and Appendix B
        // marks the clause obsolete only "for debugging sections" (§1985:p.XVII-21). With no debugging section the program holds no
        // obsolete element at 85. COBOL-2002 lists "Debugging lines and the DEBUGGING MODE phrase" as obsolete (§2002:G.2 item 2):
        // one warning for the clause and one for the line.
        string source = string.Join('\n',
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. DLINEON.", "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.", "       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.",
            "       OBJECT-COMPUTER. ANY-COMPUTER.", "       DATA DIVISION.", "       WORKING-STORAGE SECTION.",
            "       01  TOTAL           PIC 999 VALUE 40.", "       PROCEDURE DIVISION.", "       MAIN-PARAGRAPH.",
            "           ADD 2 TO TOTAL.", "      D    DISPLAY \"TRACE: TOTAL IS \" TOTAL.", "           DISPLAY \"DONE\".",
            "           STOP RUN.") + "\n";
        string dir = ScratchDirectory.Create("obs85dl");
        try
        {
            string src = Path.Combine(dir, "dlineon.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition),
                SourceFormat: WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Fixed, CheckOnly: true), new RoslynBackend());
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            Assert.Equal(warnings, r.Diagnostics.Warnings().Count(w => w.Code == "COBOL0903"));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void AnObsoleteElementStaysInForce_WhereTheStandardRequiresItsSupport()
    {
        // §1985:I.1.5.2.3: "required to support obsolete language elements": obsolete is IN FORCE, removed is not.
        foreach (var row in ObsoleteIn1985())
        {
            Assert.Equal(ConstructAvailability.Obsolete, row.Window.StatusAt(FirstEdition));
            Assert.True(row.Window.IsInForceAt(FirstEdition), $"{row.Id} must remain supported at COBOL-{FirstEdition}");
            Assert.True(row.RemovedIn is { } removed && !row.Window.IsInForceAt(removed), $"{row.Id} must be gone from its removal edition");
        }
    }
}
