// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Editions;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The keyword prefixes of the report-writer LINE, COLUMN, SOURCE and CONTROL clauses are the sets their formats print,
/// with each synonym written in place of the other (§2023:5.3.2: synonymous words "may be written interchangeably and have
/// the same meaning"; kb/Work PB7608), never the cross product of their words. Every combination of the words each
/// grammar rule could spell is parsed, and the parser's verdict is compared with the printed set:
/// <list type="bullet">
/// <item>LINE — ISO §2023:13.18.35.2 Format 1, the rendered diagram: the brace {LINE NUMBER IS | LINE NUMBERS ARE |
/// LINES ARE}, NUMBER / NUMBERS / IS / ARE not underlined (optional within their alternative, §2023:5.2.6.3), and
/// §2023:13.18.35.3 SR2 "LINE and LINES are synonyms", so either spelling opens any alternative (kb/Work PB1221,
/// PB7608).</item>
/// <item>COLUMN — §2023:13.18.14.2 Format 1: the six-way spelling brace {COLUMN NUMBER | COLUMN NUMBERS | COLUMNS |
/// COL NUMBER | COL NUMBERS | COLS} under §2023:13.18.14.3 SR1 ("COLUMN, COL, COLUMNS, and COLS are synonyms"), then the
/// alignment word, then [IS | ARE] split by SR4 ("The keyword ARE may be specified only if COLUMNS, COLS, or NUMBERS is
/// specified") and SR5 ("The keyword IS shall not be specified if COLUMNS, COLS, or NUMBERS is specified") — across the
/// alignment word, which sits between them.</item>
/// <item>SOURCE — §2023:13.18.53.2: the brace {SOURCE IS | SOURCES ARE}, §2023:13.18.53.3 SR1 "SOURCE and SOURCES are
/// synonyms".</item>
/// <item>CONTROL — §2023:13.18.16.2: the brace {CONTROL IS | CONTROLS ARE}, §2023:13.18.16.3 SR1 "CONTROL and CONTROLS are
/// synonyms".</item>
/// </list>
/// The whole matrix is enumerated, so a future grammar edit that re-opens any one combination fails here by name,
/// and an accepted spelling is also checked to have parsed as the clause with ONE operand (a context-sensitive
/// NUMBERS read as a constant-name operand would be a different program).
/// </summary>
public sealed class ReportClauseKeywordPrefixTests
{
    private static readonly string[] Numbers = ["", "NUMBER", "NUMBERS"];
    private static readonly string[] Connectives = ["", "IS", "ARE"];

    /// <summary>§2023:13.18.35.2 Format 1's first brace, one entry per printed alternative: (number word, connective), the
    /// two optional words. The spelling is not asked: LINE and LINES are synonyms (§2023:13.18.35.3 SR2), so either opens
    /// each alternative.</summary>
    private static bool LinePrinted(string number, string connective) =>
        (number is "" or "NUMBER" && connective is "" or "IS")
        || (number is "" or "NUMBERS" && connective is "" or "ARE");

    /// <summary>§2023:13.18.14.2 Format 1's spelling brace, any of the synonyms of §2023:13.18.14.3 SR1 then NUMBER, NUMBERS or
    /// neither, with SR4 and SR5 over the connective.</summary>
    private static bool ColumnPrinted(string spelling, string number, string connective)
    {
        bool plural = spelling is "COLUMNS" or "COLS" || number == "NUMBERS";
        if (connective == "ARE" && !plural) return false;                 // SR4
        if (connective == "IS" && plural) return false;                   // SR5
        return true;
    }

    /// <summary>§2023:13.18.53.2 {SOURCE IS | SOURCES ARE} and §2023:13.18.16.2 {CONTROL IS | CONTROLS ARE}: each word of the
    /// synonym pair opens either alternative, so every spelling with every connective is printed.</summary>
    private const bool SynonymPairPrinted = true;

    public static TheoryData<string, string, string> LineCases()
    {
        var data = new TheoryData<string, string, string>();
        foreach (string s in new[] { "LINE", "LINES" })
            foreach (string n in Numbers)
                foreach (string c in Connectives) data.Add(s, n, c);
        return data;
    }

    public static TheoryData<string, string, string, string> ColumnCases()
    {
        var data = new TheoryData<string, string, string, string>();
        foreach (string s in new[] { "COLUMN", "COL", "COLUMNS", "COLS" })
            foreach (string n in Numbers)
                foreach (string a in new[] { "", "RIGHT" })
                    foreach (string c in Connectives) data.Add(s, n, a, c);
        return data;
    }

    public static TheoryData<string, string> SourceCases()
    {
        var data = new TheoryData<string, string>();
        foreach (string s in new[] { "SOURCE", "SOURCES" })
            foreach (string c in Connectives) data.Add(s, c);
        return data;
    }

    public static TheoryData<string, string> ControlCases()
    {
        var data = new TheoryData<string, string>();
        foreach (string s in new[] { "CONTROL", "CONTROLS" })
            foreach (string c in Connectives) data.Add(s, c);
        return data;
    }

    [Theory]
    [MemberData(nameof(LineCases))]
    public void LinePrefix_ParsesExactlyWhenPrinted(string spelling, string number, string connective)
    {
        var (tree, diags) = Parse(Program(line: Words(spelling, number, connective)));
        AssertVerdict(LinePrinted(number, connective), diags, tree,
            t => Descendants<CobolParserCore.ReportLineClauseContext>(t).Single().reportLineOperand().Length);
    }

    [Theory]
    [MemberData(nameof(ColumnCases))]
    public void ColumnPrefix_ParsesExactlyWhenPrinted(string spelling, string number, string alignment, string connective)
    {
        var (tree, diags) = Parse(Program(column: Words(spelling, number, alignment, connective)));
        AssertVerdict(ColumnPrinted(spelling, number, connective), diags, tree,
            t => Descendants<CobolParserCore.ReportColumnClauseContext>(t).Single(c => c.Start.Line == ColumnLine)
                .reportColumnOperand().Length);
    }

    [Theory]
    [MemberData(nameof(SourceCases))]
    public void SourcePrefix_ParsesExactlyWhenPrinted(string spelling, string connective)
    {
        var (tree, diags) = Parse(Program(source: Words(spelling, connective)));
        AssertVerdict(SynonymPairPrinted, diags, tree,
            t => Descendants<CobolParserCore.ReportSourceClauseContext>(t).Single().reportValueOperand().Length);
    }

    [Theory]
    [MemberData(nameof(ControlCases))]
    public void ControlPrefix_ParsesExactlyWhenPrinted(string spelling, string connective)
    {
        var (tree, diags) = Parse(Program(control: Words(spelling, connective)));
        AssertVerdict(SynonymPairPrinted, diags, tree,
            t => Descendants<CobolParserCore.ReportControlClauseContext>(t).Single().dataReference().Length);
    }

    /// <summary>A printed prefix parses clean and as the clause with its one operand. Any other is NOT read as a
    /// keyword prefix: it is a parse error, or — the one other reading the standard gives it — NUMBERS is not a
    /// keyword there. NUMBERS is a context-sensitive word of the COLUMN and LINE clauses, and ISO §2023:8.10 makes it "a
    /// user-defined word" wherever the general format does not permit it, so `LINE NUMBERS IS 5` is no prefix
    /// `LINE NUMBERS IS`.</summary>
    private static void AssertVerdict(bool printed, DiagnosticBag diags, CobolParserCore.CompilationGroupContext? tree,
        Func<CobolParserCore.CompilationGroupContext, int> operandCount)
    {
        if (printed)
        {
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            Assert.Equal(1, operandCount(tree!));
        }
        else
            Assert.True(diags.HasErrors || operandCount(tree!) != 1,
                "a keyword prefix no format prints was accepted by the parser");
    }

    private static string Words(params string[] words) => string.Join(" ", words.Where(w => w.Length > 0));

    /// <summary>The 1-based source line of the COLUMN clause under test in <see cref="Program"/>.</summary>
    private const int ColumnLine = 16;

    private static string Program(string line = "LINE", string column = "COLUMN", string source = "SOURCE", string control = "") =>
        "IDENTIFICATION DIVISION.\n" +
        "PROGRAM-ID. PB1221U.\n" +
        "ENVIRONMENT DIVISION.\n" +
        "INPUT-OUTPUT SECTION.\n" +
        "FILE-CONTROL.\n" +
        "    SELECT RPT ASSIGN TO \"pb1221u.rpt\".\n" +
        "DATA DIVISION.\n" +
        "FILE SECTION.\n" +
        "FD RPT REPORT IS R-1.\n" +
        "WORKING-STORAGE SECTION.\n" +
        "01 WS-X PIC X VALUE \"S\".\n" +
        "REPORT SECTION.\n" +
        (control.Length > 0 ? $"RD R-1 {control} WS-X.\n" : "RD R-1.\n") +
        "01 DET-A TYPE DE.\n" +
        $"02 {line} PLUS 1.\n" +
        $"03 {column} 5 PIC X VALUE \"A\".\n" +
        $"03 COLUMN 7 PIC X {source} WS-X.\n" +
        "PROCEDURE DIVISION.\n" +
        "MAIN.\n" +
        "    STOP RUN.\n";

    private static (CobolParserCore.CompilationGroupContext? Tree, DiagnosticBag Diags) Parse(string src)
    {
        string path = Path.Combine(Path.GetTempPath(), "pb1221_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, src);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2023) }).Parse(path, diags).Tree;
            return (tree, diags);
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static IEnumerable<T> Descendants<T>(IParseTree node) where T : class
    {
        if (node is T hit) yield return hit;
        for (int i = 0; i < node.ChildCount; i++)
            foreach (var d in Descendants<T>(node.GetChild(i))) yield return d;
    }
}
