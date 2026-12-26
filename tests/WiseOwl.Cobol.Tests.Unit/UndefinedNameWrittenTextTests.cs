// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// At --std 2002 the lexer writes a character 2002's Annex D does not fold but 2023's table does (U+10A0,
/// §2002:8.1.2.1 GR4c) as a private-use stand-in (<c>CobolNames.EditionSpelling</c>). A diagnostic that prints a word's
/// spelling (COBOL1639's "gives the name" clause) prints the word the user wrote, never the stand-in.
/// </summary>
public sealed class UndefinedNameWrittenTextTests
{
    private const string Program = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. UNDEF.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 AႠB PIC X.
               PROCEDURE DIVISION.
                   DISPLAY ZႠB
                   STOP RUN.
        """;

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void UndefinedNameDiagnostic_PrintsTheWordAsWritten(int edition)
    {
        string dir = ScratchDirectory.Create("pb6176undef");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, Program);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            string all = string.Join("\n", r.Diagnostics.Errors());
            Assert.Contains("gives the name 'ZႠB'", all);
            Assert.False(CobolNames.HasReservedSpelling(all), "a stand-in character reached a diagnostic: " + all);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string ClauseOperands = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. CLAUSEOPS.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT F ASSIGN TO "f.dat".
               DATA DIVISION.
               FILE SECTION.
               FD F LINAGE IS ZႠB LINES.
               01 R PIC X.
               WORKING-STORAGE SECTION.
               01 G.
                  05 AႠB PIC X.
                  05 T PIC X OCCURS 1 TO 5 DEPENDING ON NႠ.
               66 REN RENAMES QႠ.
               PROCEDURE DIVISION.
                   PERFORM NOPARႠ
                   STOP RUN.
        """;

    /// <summary>Each undefined operand a data division clause or a PERFORM names is printed as written: the LINAGE operand and the
    /// OCCURS DEPENDING ON operand (<c>WrittenDataName</c>), the RENAMES operand and the procedure-name
    /// (<c>ProcedureNameShape.AsWritten</c>).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ClauseOperandDiagnostics_PrintTheWordAsWritten(int edition)
    {
        string dir = ScratchDirectory.Create("pb6176clause");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, ClauseOperands);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            string all = string.Join("\n", r.Diagnostics.Errors());
            Assert.Contains("LINAGE clause operand 'ZႠB'", all);
            Assert.Contains("gives the name 'ZႠB'", all);
            Assert.Contains("OCCURS DEPENDING ON 'NႠ'", all);
            Assert.Contains("RENAMES QႠ", all);
            Assert.Contains("PERFORM 'NOPARႠ' names no procedure", all);
            Assert.False(CobolNames.HasReservedSpelling(all), "a stand-in character reached a diagnostic: " + all);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string OperandsOfSeveralWords = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SEVWORDS.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 G.
                  02 A PIC X(4).
                  02 N PIC 9(4).
               01 P USAGE POINTER.
               PROCEDURE DIVISION.
                   ADD 1 TO A
                     *> a remark
                     OF G
                   COMPUTE N = ALL
                     "AB"
                   INITIALIZE P REPLACING DATA-POINTER DATA BY ALL "Z"
                   MOVE Q  IN  G TO N
                   STOP RUN.
        """;

    /// <summary>An operand of several words is quoted as the source holds it, its words separated, so that a search of the source for
    /// the quoted text finds it: a qualified reference and an ALL literal. A line break, with the comment lines in it, is one space.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void OperandOfSeveralWords_IsQuotedAsWritten(int edition)
    {
        string dir = ScratchDirectory.Create("quotedwords");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, OperandsOfSeveralWords);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            string all = string.Join("\n", r.Diagnostics.Errors());
            Assert.Contains("'A OF G'", all);
            Assert.Contains("'ALL \"AB\"'", all);
            Assert.Contains("BY the literal ALL \"Z\"", all);
            Assert.Contains("'Q  IN  G'", all);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string Declared = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. LISTED.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT FႠ ASSIGN TO "f.dat".
               DATA DIVISION.
               FILE SECTION.
               FD FႠ.
               01 RႠ PIC X.
               WORKING-STORAGE SECTION.
               01 AႠB PIC X.
               01 G.
                  05 TႠ PIC X OCCURS 3 INDEXED BY IႠ.
                  05 FLAGႠ PIC X.
                     88 CONDႠ VALUE "Y".
               PROCEDURE DIVISION.
               PARႠ.
                   MOVE "Y" TO FLAGႠ
                   DISPLAY AႠB TႠ (IႠ)
                   STOP RUN.
        """;

    /// <summary>The listing's data map and cross-reference print each declared name as written: a data-name, a record-name, a
    /// condition-name, an index-name, a file-name and a paragraph-name (<c>NameEntry.Written</c>).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void ListingDataMapAndCrossReference_PrintTheWordsAsWritten(int edition)
    {
        string dir = ScratchDirectory.Create("pb6176listing");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, Declared);
            string listingBase = Path.Combine(dir, "p");
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline,
                Listing: new WiseOwl.Cobol.Listing.ListingRequest(OutputBase: listingBase) { Sections = WiseOwl.Cobol.Listing.ListingSectionSet.All }),
                new RoslynBackend());
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            string listing = File.ReadAllText(listingBase + ".lst");
            string[] mapAndXref = listing[listing.IndexOf("CROSS-REFERENCE", StringComparison.Ordinal)..].Split('\n');
            foreach (string word in new[] { "AႠB", "RႠ", "TႠ", "FLAGႠ", "CONDႠ", "IႠ", "FႠ", "PARႠ" })
                Assert.Contains(mapAndXref, line => line.Contains(" " + word + " ", StringComparison.Ordinal));
            Assert.False(CobolNames.HasReservedSpelling(string.Concat(mapAndXref)), "a stand-in character reached the cross-reference");
            string dataMap = listing[..listing.IndexOf("CROSS-REFERENCE", StringComparison.Ordinal)];
            // The .NET line names the generated C# member and the CONNECTOR line the run-time registry key: names the run time compares, not the program's words.
            string[] dataMapLines = [.. dataMap[dataMap.LastIndexOf("LVL KIND", StringComparison.Ordinal)..].Split('\n').Where(l => !l.TrimStart().StartsWith(".NET", StringComparison.Ordinal) && !l.TrimStart().StartsWith("CONNECTOR", StringComparison.Ordinal))];
            Assert.False(CobolNames.HasReservedSpelling(string.Concat(dataMapLines)), "a stand-in character reached the data map");
            Assert.Contains(dataMapLines, line => line.Contains(" AႠB ", StringComparison.Ordinal));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string OwnNames = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. OWNNAMES.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 RႠ2 REDEFINES NOSUCHႠX PIC X.
               01 SႠ3 SAME AS NOSUCHႠY.
               01 VႠ4 PIC X VALUE 5.
               01 G.
                  05 AႠ5 PIC X.
                  05 BႠ6 REDEFINES AႠ5 PIC X VALUE "A".
               PROCEDURE DIVISION.
                   STOP RUN.
        """;

    /// <summary>A diagnostic about a data item names the item (<c>DataItem.DisplayName</c>, the build's own entry name) and a REDEFINES
    /// target (<c>DataItem.RedefinesTargetDisplayName</c>) as the program wrote them, never as the 2002 stand-in.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void DiagnosticsAboutAnItem_PrintItsOwnNameAndRedefinesTargetAsWritten(int edition)
    {
        string dir = ScratchDirectory.Create("pb6176own");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, OwnNames);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            string all = string.Join("\n", r.Diagnostics.Errors());
            Assert.Contains("'RႠ2' REDEFINES 'NOSUCHႠX'", all);
            Assert.Contains("'SႠ3': SAME AS 'NOSUCHႠY'", all);
            Assert.Contains("data item 'VႠ4'", all);
            Assert.Contains("data item 'BႠ6'", all);
            Assert.Contains("redefined entry 'AႠ5'", all);
            Assert.False(CobolNames.HasReservedSpelling(all), "a stand-in character reached a diagnostic: " + all);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string ProgramNames = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PႠG COMMON RECURSIVE.
               PROCEDURE DIVISION.
                   STOP RUN.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NႠ INITIAL.
               PROCEDURE DIVISION.
                   GOBACK.
               END PROGRAM NႠ.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NႠ.
               PROCEDURE DIVISION.
                   GOBACK.
               END PROGRAM NႠ.
               END PROGRAM QႠG.
        """;

    /// <summary>A diagnostic about a program names it, its container and a mismatched end marker as the program wrote them
    /// (<c>BoundUnit.WrittenName</c>; <c>EndMarkerPass</c> quotes the written source), never as the 2002 stand-in.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void DiagnosticsAboutAProgram_PrintItsNameAsWritten(int edition)
    {
        string dir = ScratchDirectory.Create("pb6176prog");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, ProgramNames);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            string all = string.Join("\n", r.Diagnostics.Errors());
            Assert.Contains("program 'PႠG': COMMON may be specified only in a CONTAINED program", all);
            Assert.Contains("program 'NႠ' is INITIAL but is contained in the recursive program 'PႠG'", all);
            Assert.Contains("program 'NႠ' contained in 'PႠG' repeats the name", all);
            Assert.Contains("the end marker names 'QႠG', but the program-name declared in the PROGRAM-ID paragraph it ends is 'PႠG'", all);
            Assert.False(CobolNames.HasReservedSpelling(all), "a stand-in character reached a diagnostic: " + all);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string ClassName = """
               IDENTIFICATION DIVISION.
               CLASS-ID. CႠK INHERITS NOSUCHႠ.
               END CLASS CႠK.
        """;

    private const string MethodName = """
               IDENTIFICATION DIVISION.
               CLASS-ID. CMETH INHERITS BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY. CLASS BASE.
               OBJECT.
               PROCEDURE DIVISION.
               IDENTIFICATION DIVISION.
               METHOD-ID. MႠX.
               PROCEDURE DIVISION.
                   GOBACK.
               END METHOD MႠX.
               IDENTIFICATION DIVISION.
               METHOD-ID. MႠX.
               PROCEDURE DIVISION.
                   GOBACK.
               END METHOD MႠX.
               END OBJECT.
               END CLASS CMETH.
        """;

    private const string ConditionName = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. CONDNAME.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 F PIC X.
                  88 CႠND VALUE "A".
               PROCEDURE DIVISION.
                   SET CႠND TO FALSE.
                   STOP RUN.
        """;

    private const string ReportName = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. REPNAME.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT RFILE ASSIGN TO "r.txt".
               DATA DIVISION.
               FILE SECTION.
               FD RFILE REPORT IS RႠP.
               REPORT SECTION.
               RD RႠP PAGE LIMIT 10 LINES HEADING 12.
               01 TYPE PH.
                  05 LINE 1 COLUMN 1 PIC X(5) VALUE "HELLO".
               PROCEDURE DIVISION.
                   STOP RUN.
        """;

    /// <summary>A diagnostic names an object-class-name (<c>OoClassSymbol.DisplayName</c>), a method-name (<c>OoMethodSymbol.DisplayName</c>), a condition-name
    /// (<c>Condition88.DisplayName</c>) and a report-name (<c>ReportModel.DisplayName</c>) as the program wrote them.</summary>
    [Theory]
    [InlineData(ClassName, "class 'CႠK': INHERITS FROM 'NOSUCHႠ'")]
    [InlineData(MethodName, "a second method named 'MႠX'")]
    [InlineData(ConditionName, "the VALUE clause of condition-name 'CႠND'")]
    [InlineData(ReportName, "RD 'RႠP': the HEADING integer 12")]
    public void DiagnosticsAboutAClassMethodConditionOrReport_PrintTheNameAsWritten(string source, string expected)
    {
        string dir = ScratchDirectory.Create("pb6176sib");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2002), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            string all = string.Join("\n", r.Diagnostics.Errors());
            Assert.Contains(expected, all);
            Assert.False(CobolNames.HasReservedSpelling(all), "a stand-in character reached a diagnostic: " + all);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string ListedPrograms = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PႠG.
               PROCEDURE DIVISION.
                   CALL "NႠ"
                   STOP RUN.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NႠ.
               PROCEDURE DIVISION.
                   GOBACK.
               END PROGRAM NႠ.
               END PROGRAM PႠG.
        """;

    /// <summary>The listing's page heading, its program map and its cross-reference print a program-name as written
    /// (<c>SourceUnitFacts</c>' unit names; the program entry's <c>NameEntry.Written</c>). The map's <c>AS</c> line names the
    /// externalized name the run time compares and the generated C# class, which keep the edition spelling.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void ListingProgramNames_PrintAsWritten(int edition)
    {
        string dir = ScratchDirectory.Create("pb6176proglst");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, ListedPrograms);
            string listingBase = Path.Combine(dir, "p");
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline,
                Listing: new WiseOwl.Cobol.Listing.ListingRequest(OutputBase: listingBase) { Sections = WiseOwl.Cobol.Listing.ListingSectionSet.All }),
                new RoslynBackend());
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            string[] lines = File.ReadAllText(listingBase + ".lst").Split('\n');
            Assert.Contains(lines, l => l.Contains("PAGE 1", StringComparison.Ordinal) && l.Contains(" PႠG ", StringComparison.Ordinal));
            string[] printed = [.. lines.Where(l => !l.TrimStart().StartsWith("AS ", StringComparison.Ordinal)
                && !l.TrimStart().StartsWith(".NET", StringComparison.Ordinal) && !l.TrimStart().StartsWith("CONNECTOR", StringComparison.Ordinal))];
            Assert.False(CobolNames.HasReservedSpelling(string.Concat(printed)), "a stand-in character reached the listing");
            int xref = Array.FindIndex(lines, l => l.StartsWith("CROSS-REFERENCE", StringComparison.Ordinal));
            Assert.True(xref >= 0, "the listing has no cross-reference");
            foreach (string word in new[] { "PႠG", "NႠ" })
                Assert.Contains(lines[xref..], line => line.Contains(" " + word + " ", StringComparison.Ordinal));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
