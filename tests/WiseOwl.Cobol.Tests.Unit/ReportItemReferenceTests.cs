// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A REPORT SECTION ENTRY'S DATA-NAME IS NOT "UNDEFINED" WHERE IT MAY NOT BE REFERENCED (kb/Work PB1046).
/// ISO §2023:13.8.6.2.3: "Report items shall not be accessed or referred to by any clauses in any other section of the
/// data division or by any other procedure division statements, except in the following cases: 1) Sum counters may
/// be inspected or altered in the procedure division. 2) Report groups of type DETAIL are accessed by the GENERATE
/// statement", and §2023:13.15.3 SR7: "The data-name shall not be referenced in any other way." The reference is refused
/// (COBOL5092), under THAT rule — it used to be told COBOL1639 "no declaration gives the name", false about a
/// name the report section declares. One lookup (the symbol table's, <c>Declarations.ReportEntriesNamed</c>) and one refusal
/// (<c>ReportSectionBinder.ReportEntryReferenceRefused</c>) serve every arm that used to say "not defined"; the complement
/// test names the arms so a fourth cannot be added without asking.
/// </summary>
public sealed class ReportItemReferenceTests
{
    private const string ReportItemCode = "COBOL5092";

    private static string Source(string wsExtra, string reportExtra, string procedure, string globalRd = "",
        string fileExtra = "", string innerProgram = "") => string.Join("\n",
        "       IDENTIFICATION DIVISION.",
        "       PROGRAM-ID. PB1046U.",
        "       ENVIRONMENT DIVISION.",
        "       INPUT-OUTPUT SECTION.",
        "       FILE-CONTROL.",
        "           SELECT PRT ASSIGN TO \"pb1046u.rpt\".",
        fileExtra,
        "       DATA DIVISION.",
        "       FILE SECTION.",
        $"       FD  PRT{(globalRd.Length > 0 ? " GLOBAL" : "")} REPORT IS RR.",
        "       WORKING-STORAGE SECTION.",
        "       01  W PIC X(3) VALUE \"ABC\".",
        "       01  N PIC 9(3) VALUE 7.",
        "       01  PTR USAGE POINTER.",
        wsExtra,
        "       REPORT SECTION.",
        $"       RD  RR{globalRd}.",
        "       01  DL TYPE DETAIL LINE PLUS 1.",
        "           05  PV COLUMN 5 PIC X(3) SOURCE W.",
        "           05  PN COLUMN 10 PIC 9(3) SOURCE N.",
        "           05  SC COLUMN 15 PIC 9(4) SUM N.",
        reportExtra,
        "       PROCEDURE DIVISION.",
        "       MAIN.",
        procedure,
        "           STOP RUN.",
        innerProgram,
        "       END PROGRAM PB1046U.",
        "");

    private static string Inner(string body) => string.Join("\n",
        "       IDENTIFICATION DIVISION.",
        "       PROGRAM-ID. PB1046UI.",
        "       PROCEDURE DIVISION.",
        "       SHOW.",
        body,
        "           EXIT PROGRAM.",
        "       END PROGRAM PB1046UI.");

    /// <summary>§2023:13.8.6.2.3 — every procedure division statement shape that names a printable item, a group entry
    /// or a report group (qualified in every way §2023:8.4.2.2.3 SR4 allows) draws the ONE report-item refusal, never
    /// the undefined-name verdict.</summary>
    [Theory]
    [InlineData("MOVE PV TO W")]
    [InlineData("MOVE W TO PV")]
    [InlineData("DISPLAY PV OF DL")]
    [InlineData("DISPLAY PV OF DL OF RR")]
    [InlineData("DISPLAY PV OF RR")]
    [InlineData("DISPLAY DL")]
    [InlineData("DISPLAY DL OF RR")]
    [InlineData("ADD 1 TO PN")]
    [InlineData("IF PV = \"ABC\" CONTINUE END-IF")]
    [InlineData("SET PTR TO ADDRESS OF PV")]
    [InlineData("MOVE PV(1:2) TO W")]
    [InlineData("INITIALIZE DL")]
    public void AReportEntryReferencedByAProcedureStatement_IsRefusedAsAReportItem(string statement)
    {
        var d = Bind(Source("", "", "           " + statement + "."));
        Assert.Single(d, x => x.Contains(ReportItemCode));
        Assert.DoesNotContain(d, x => x.Contains("COBOL1639"));
    }

    /// <summary>§2023:13.8.6.2.3 SR1 — "Sum counters may be inspected or altered in the procedure division": the SUM entry's
    /// data-name stays referenceable, and only the printable-item faces around it are refused.</summary>
    [Fact]
    public void ASumCounter_IsStillReferenceableInTheProcedureDivision()
    {
        var d = Bind(Source("", "", "           ADD 100 TO SC.\n           MOVE SC TO N."));
        Assert.DoesNotContain(d, x => x.Contains("error"));
    }

    /// <summary>§2023:13.8.6.2.3 SR2 — GENERATE names the DETAIL group, by name and qualified by the report-name.</summary>
    [Theory]
    [InlineData("GENERATE DL")]
    [InlineData("GENERATE DL OF RR")]
    public void AGenerateOfADetailGroup_IsNotAReportItemReference(string statement)
    {
        var d = Bind(Source("", "", "           OPEN OUTPUT PRT.\n           INITIATE RR.\n           " + statement
            + ".\n           TERMINATE RR.\n           CLOSE PRT."));
        Assert.DoesNotContain(d, x => x.Contains("error"));
    }

    /// <summary>§2023:8.4.2.2.3 SR1 (§1985:IV.4.3.8.1 SRL2.1) — a report entry's data-name is a user-defined name like any other, so a
    /// working-storage item that shares its spelling makes the unqualified name nonunique: the reference is the ambiguity (COBOL1639,
    /// counting the report entry), never the item's silently (kb/Work PB5775; it was read as the item's before).</summary>
    [Fact]
    public void AnOrdinaryItemOfTheSameSpelling_MakesTheUnqualifiedNameNonunique()
    {
        var d = Bind(Source("       01  PV PIC X(3) VALUE \"XYZ\".", "", "           MOVE PV TO W."));
        Assert.Single(d, x => x.Contains("COBOL1639") && x.Contains("REPORT SECTION entry"));
        Assert.DoesNotContain(d, x => x.Contains(ReportItemCode));
    }

    /// <summary>The refusal is for a name the qualifiers REACH: a qualifier that is no level above the entry (and not
    /// its report) reaches nothing, so the reference is the undefined-name verdict it always was.</summary>
    [Theory]
    [InlineData("MOVE PV OF W TO W")]
    [InlineData("MOVE PV OF PN TO W")]
    [InlineData("MOVE NOWHERE TO W")]
    public void AReferenceTheQualifiersDoNotReach_KeepsTheUndefinedNameVerdict(string statement)
    {
        var d = Bind(Source("", "", "           " + statement + "."));
        Assert.DoesNotContain(d, x => x.Contains(ReportItemCode));
        Assert.Contains(d, x => x.Contains("COBOL1639"));
    }

    /// <summary>§2023:13.18.27.4 GR1/GR2 — a GLOBAL report's names are visible to the contained program, so a printable
    /// item there is the same refusal; its sum counter and its DETAIL group stay legal. A report WITHOUT the GLOBAL
    /// clause is no name of the contained program at all, so the old verdict is the right one.</summary>
    [Fact]
    public void AGlobalReportsItem_IsRefusedInAContainedProgram_AndANonGlobalOneIsUndefinedThere()
    {
        string legal = Source("", "", "           CALL \"PB1046UI\".", " GLOBAL", innerProgram:
            Inner("           ADD 100 TO SC.\n           GENERATE DL."));
        Assert.DoesNotContain(Bind(legal), x => x.Contains("error"));

        string refused = Source("", "", "           CALL \"PB1046UI\".", " GLOBAL", innerProgram:
            Inner("           DISPLAY PV.\n           DISPLAY DL."));
        var d = Bind(refused);
        Assert.Equal(2, d.Count(x => x.Contains(ReportItemCode)));
        Assert.DoesNotContain(d, x => x.Contains("COBOL1639"));

        string hidden = Source("", "", "           CALL \"PB1046UI\".", "", innerProgram:
            Inner("           DISPLAY PV."));
        var h = Bind(hidden);
        Assert.DoesNotContain(h, x => x.Contains(ReportItemCode));
        Assert.Contains(h, x => x.Contains("COBOL1639"));
    }

    /// <summary>§2023:13.8.6.2.3 — "any clauses in any other section of the data division": the FILE-CONTROL clause that
    /// names a data-name (FILE STATUS) and a working-storage OCCURS … DEPENDING ON each draw the same refusal.</summary>
    [Fact]
    public void AReportEntryNamedByAClauseOfAnotherSection_IsRefusedAsAReportItem()
    {
        var status = Bind(Source("", "", "", fileExtra: "           SELECT DAT ASSIGN TO \"pb1046u.dat\" FILE STATUS IS PN."));
        Assert.Single(status, x => x.Contains(ReportItemCode) && x.Contains("FILE STATUS"));

        var depending = Bind(Source(
            "       01  TAB.\n           05  ELT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON PN.", "", ""));
        Assert.Single(depending, x => x.Contains(ReportItemCode) && x.Contains("DEPENDING ON"));
    }

    /// <summary>kb/Work PB3766 — the clauses of a CONTAINED program's own data division reach the container's GLOBAL
    /// report items (§2023:13.18.27.4 GR1), so a FILE STATUS clause and an OCCURS … DEPENDING ON object that name one are
    /// refused as report items too: the GLOBAL reports are inherited before the unit's post-build resolvers run, and
    /// they were inherited after, so both said "not defined". Without the GLOBAL clause the name is no name of the
    /// contained program at all, and the old verdicts stand.</summary>
    [Fact]
    public void ADataDivisionClauseOfAContainedProgram_NamingAGlobalReportItem_IsRefusedAsAReportItem()
    {
        const string innerData = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1046UI.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT DAT ASSIGN TO "pb3766u.dat" FILE STATUS IS PV.
                   DATA DIVISION.
                   FILE SECTION.
                   FD  DAT.
                   01  DAT-REC PIC X(3).
                   WORKING-STORAGE SECTION.
                   01  TB.
                       05  ELT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON PN.
                   PROCEDURE DIVISION.
                   SHOW.
                       EXIT PROGRAM.
                   END PROGRAM PB1046UI.
            """;
        var global = Bind(Source("", "", "           CALL \"PB1046UI\".", " GLOBAL", innerProgram: innerData));
        Assert.Single(global, x => x.Contains(ReportItemCode) && x.Contains("FILE STATUS 'PV'"));
        Assert.Single(global, x => x.Contains(ReportItemCode) && x.Contains("DEPENDING ON 'PN'"));
        Assert.DoesNotContain(global, x => x.Contains("COBOL1639") || x.Contains("COBOL0851"));

        var local = Bind(Source("", "", "           CALL \"PB1046UI\".", "", innerProgram: innerData));
        Assert.DoesNotContain(local, x => x.Contains(ReportItemCode));
        Assert.Contains(local, x => x.Contains("COBOL1639"));
        Assert.Contains(local, x => x.Contains("COBOL0851"));
    }

    /// <summary>The text of a member in a source file: from its <paramref name="declaration"/> to the next closing brace
    /// at class-member indentation (four spaces), so a member of the class is sliced exactly.</summary>
    private static string MethodText(string file, string declaration)
    {
        string text = File.ReadAllText(file);
        int start = text.IndexOf(declaration, StringComparison.Ordinal);
        Assert.True(start >= 0, $"{declaration} not found in {file}");
        int end = text.IndexOf("\n    }", start, StringComparison.Ordinal);
        return text[start..end];
    }

    /// <summary>The complement of the scans above (feedback_measure_the_selectors_complement): the arms that
    /// used to say "not defined" about a report entry's name each ask the one refusal before they say it, and nothing
    /// else reports the descriptor. The data division's file-control arms are named by MEMBER (kb/Work PB3768): a
    /// file-level substring would stay green when a new arm in the same file forgot the question.</summary>
    [Fact]
    public void EveryUndefinedNameArm_AsksTheOneRefusal()
    {
        string root = TestRepo.Src("WiseOwl.Cobol.Compiler");
        foreach (string rel in new[]
                 {
                     Path.Combine("Binding", "NameResolution.cs"),       // procedure division: ReportUnidentified
                     Path.Combine("Binding", "Passes", "OdoResolvePass.cs"),   // OCCURS … DEPENDING ON
                 })
            Assert.Contains("ReportEntryReferenceRefused(", File.ReadAllText(Path.Combine(root, rel)));

        string dataBinder = Path.Combine(root, "Binding", "DataBinder.cs");
        // FILE STATUS / RELATIVE KEY / LINAGE / APPLY COMMIT and the file clauses' other data-name operands; the one ask that
        // carries the COBOL-85 edge (kb/Work PB5361).
        Assert.Contains("ReportItemOperandRefused(",
            MethodText(dataBinder, "internal DataItem? ResolveClauseOperand("));
        string fileResolve = Path.Combine(root, "Binding", "FileControlBinder.Resolve.cs");   // the file binder's post-build half (kb/Work PB2296 M7)
        foreach (string arm in new[]
                 {
                     "private void ResolveAssignUsing(",          // ASSIGN … USING (kb/Work PB3768)
                     "internal void ResolveFiles(",               // RECORD KEY / ALTERNATE RECORD KEY (kb/Work PB3768's sibling)
                 })
            Assert.Contains("_host.ResolveClauseOperand(", MethodText(fileResolve, arm));   // through the one resolver (kb/Work PB6473)

        var reporters = new[] { root, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains("Generated", StringComparison.Ordinal) && !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Where(f => File.ReadAllText(f).Contains("DiagnosticCatalog.ReportItemReference", StringComparison.Ordinal))
            .ToList();
        // Every reporter is a file of the report section's binder (kb/Work PB6669), and one is.
        Assert.NotEmpty(reporters);
        Assert.Empty(reporters.Except(TestRepo.ReportSectionSources(), StringComparer.Ordinal));
    }

    /// <summary>kb/Work PB4226: a SEARCH ALL Format 2 condition-name operand the written reference does not reach is the
    /// condition binder's verdict, given once: a report entry of a NEARER source element is the referenced item (ISO
    /// §2023:8.4.6.2.1 GR3a) and draws the report-item refusal alone, and a misqualified condition-name the misqualified
    /// wording alone. The SEARCH ALL screen used to add its own COBOL1965 to both, calling the report entry a
    /// condition-name.</summary>
    [Theory]
    [InlineData("WHEN CN", ReportItemCode)]
    [InlineData("WHEN EKC OF K", "COBOL1639")]
    public void ASearchAllConditionNameTheReferenceDoesNotReach_IsReportedOnce(string when, string code)
    {
        string source = string.Join("\n",
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. PB4226C.",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       01 G IS GLOBAL.",
            "          05 K PIC 9.",
            "             88 CN VALUE 1.",
            "       PROCEDURE DIVISION.",
            "           STOP RUN.",
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. PB4226D.",
            "       ENVIRONMENT DIVISION.",
            "       INPUT-OUTPUT SECTION.",
            "       FILE-CONTROL.",
            "           SELECT RPTF ASSIGN TO \"pb4226d.rpt\".",
            "       DATA DIVISION.",
            "       FILE SECTION.",
            "       FD RPTF REPORT IS R1.",
            "       WORKING-STORAGE SECTION.",
            "       01 T.",
            "          05 E OCCURS 3 ASCENDING KEY IS EK INDEXED BY IX.",
            "             10 EK PIC 9.",
            "                88 EKC VALUE 1.",
            "       REPORT SECTION.",
            "       RD R1.",
            "       01 DL TYPE DETAIL.",
            "          05 LINE PLUS 1.",
            "             10 CN COLUMN 1 PIC 9 SOURCE 5.",
            "       PROCEDURE DIVISION.",
            "           SEARCH ALL E",
            "               AT END DISPLAY \"END\"",
            "               " + when,
            "                   DISPLAY \"HIT\"",
            "           END-SEARCH",
            "           GOBACK.",
            "       END PROGRAM PB4226D.",
            "       END PROGRAM PB4226C.");
        var d = Bind(source);
        Assert.Single(d, x => x.Contains(code));
        Assert.DoesNotContain(d, x => x.Contains("COBOL1965"));
    }

    /// <summary>kb/Work PB4226 arm 2: an RD's OCCURS … DEPENDING ON naming a report entry is refused under the rule the
    /// REPORT SECTION's own clauses break, ISO §2023:13.15.3 SR7 ("The data-name shall not be referenced in any other way"),
    /// never §2023:13.8.6.2.3 (the other sections' rule) and never COBOL1639's "not declared" / "not under the given
    /// qualifiers" (the report section declares the name). A sum counter is told where the report section admits one;
    /// a working-storage item of another spelling is data-name-1 as written.</summary>
    [Theory]
    [InlineData("PN", ReportItemCode, false)]
    [InlineData("SC", ReportItemCode, true)]
    [InlineData("N", null, false)]
    public void AnRdOccursDependingOnObject_NamingAReportEntry_IsRefusedUnderSr7(string depending, string? code, bool sumCounter)
    {
        var d = Bind(Source("", $"           05  COLUMN 20 PIC X VALUE \"A\" OCCURS 1 TO 3 DEPENDING ON {depending} STEP 2.", ""));
        Assert.DoesNotContain(d, x => x.Contains("COBOL1639"));
        if (code is null) { Assert.DoesNotContain(d, x => x.Contains(ReportItemCode)); return; }
        string refusal = Assert.Single(d, x => x.Contains(code));
        Assert.Contains("§2023:13.15.3 SR7", refusal);
        Assert.DoesNotContain("§2023:13.8.6.2.3", refusal);
        Assert.Equal(sumCounter, refusal.Contains("§2023:13.18.53.3 SR4", StringComparison.Ordinal));
    }

    /// <summary>kb/Work PB4226's siblings, the other report-section clauses that name a report entry: an RD CODE clause's
    /// identifier-1 draws the one report-item refusal under §2023:13.15.3 SR7 (it was "does not resolve to a data item" AND a
    /// second COBOL5092 from the procedure phase), and a PRESENT WHEN condition draws §2023:13.15.3 SR16's COBOL1559 alone (the
    /// procedure phase added COBOL5092 under §2023:13.8.6.2.3). An undeclared CODE operand keeps its one COBOL2713.</summary>
    [Theory]
    [InlineData("RD  RR CODE IS PV.", "", ReportItemCode)]
    [InlineData("RD  RR CODE IS XQ.", "", "COBOL2713")]
    [InlineData("RD  RR.", "           05  COLUMN 20 PIC 9 VALUE 1 PRESENT WHEN PN = 5.", "COBOL1559")]
    public void AReportSectionClauseNamingAReportEntry_DrawsOneVerdict(string rd, string reportExtra, string code)
    {
        var d = Bind(Source("", reportExtra, "").Replace("RD  RR.", rd, StringComparison.Ordinal));
        string verdict = Assert.Single(d);
        Assert.Contains(code, verdict);
        if (code == ReportItemCode) Assert.Contains("§2023:13.15.3 SR7", verdict);
        Assert.DoesNotContain("§2023:13.8.6.2.3", verdict);
    }

    /// <summary>⛔ AT COBOL-85 THE RULE IS THE ENTRY'S FORMAT'S (kb/Work PB6026). ANSI X3.23-1985 has no section rule; each of the
    /// three report group description formats (§1985:XIII.3.9.2) holds its data-name to its own syntax rule: the level 1 entry to
    /// §1985:XIII.3.9.3 SR5, a group entry below it to SR7, an elementary entry to SR10d. The refusal names the rule of the entry
    /// the reference reaches, never SR10d for all three.</summary>
    [Theory]
    [InlineData("DL", "§1985:XIII.3.9.3 SR5: \"In a format 1 entry, data-name-1 is required only when\"")]
    [InlineData("LG", "§1985:XIII.3.9.3 SR7: \"In a format 2 entry, data-name-1 is optional. If present it may be used only to qualify a sum counter reference.\"")]
    [InlineData("PV", "§1985:XIII.3.9.3 SR10d: \"Data-name-1 may be referenced only if the entry defines a sum counter\"")]
    public void AtCobol85_AReportEntryReference_CitesTheRuleOfItsEntrysFormat(string name, string rule)
    {
        var d = Bind(string.Join("\n",
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. PB6026U.",
            "       ENVIRONMENT DIVISION.",
            "       INPUT-OUTPUT SECTION.",
            "       FILE-CONTROL.",
            "           SELECT PRT ASSIGN TO \"pb6026u.rpt\".",
            "       DATA DIVISION.",
            "       FILE SECTION.",
            "       FD  PRT REPORT IS RR.",
            "       WORKING-STORAGE SECTION.",
            "       01  W PIC X(3) VALUE \"ABC\".",
            "       REPORT SECTION.",
            "       RD  RR.",
            "       01  DL TYPE DETAIL.",
            "           05  LG LINE PLUS 1.",
            "               10  PV COLUMN 5 PIC X(3) SOURCE W.",
            "       PROCEDURE DIVISION.",
            "       MAIN.",
            $"           MOVE {name} TO W.",
            "           STOP RUN.",
            ""), dialect: 85);
        string verdict = Assert.Single(d, x => x.Contains(ReportItemCode));
        Assert.Contains(rule, verdict);
        Assert.Single(d, x => x.Contains("§1985:XIII.3.9.3 SR"));
    }

    private static IReadOnlyList<string> Bind(string source, int dialect = 2023)
    {
        string path = Path.Combine(Path.GetTempPath(), $"pb1046_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver { InitialFormat = TestSourceFormat.Inline, DialectLevel = dialect }.Parse(path, diags);
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var edition = new EditionContext(dialect);
            new BinderDriver().Bind(tree!, edition);
            return [.. edition.Diagnostics];
        }
        finally { FileHarness.TryDelete(path); }
    }
}
