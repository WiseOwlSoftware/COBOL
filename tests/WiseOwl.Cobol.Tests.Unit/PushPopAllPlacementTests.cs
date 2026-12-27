// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The ALL form of <c>&gt;&gt;PUSH</c> / <c>&gt;&gt;POP</c> has a POSITION rule:
/// <list type="bullet">
/// <item>ISO §2023:7.3.22.3 SR3 — "If ALL is specified, the PUSH directive shall be specified only in a compilation unit
/// between clauses in divisions other than the procedure division and between statements in the procedure
/// division."</item>
/// <item>ISO §2023:7.3.20.3 SR3 — the same for POP.</item>
/// </list>
/// Both arms (outside a unit; inside a clause or statement) draw the §2023:4.2.2 warning COBOL2344, and each legal
/// position is a control that draws nothing — the rule cannot be satisfied by warning everywhere.
/// </summary>
public sealed class PushPopAllPlacementTests
{
    private const string Code = "COBOL2344";

    [Theory]
    [InlineData("PUSH", "§2023:7.3.22.3 SR3")]
    [InlineData("POP", "§2023:7.3.20.3 SR3")]
    public void BeforeTheFirstUnit_IsOutsideEveryCompilationUnit(string word, string rule)
    {
        var w = Warnings($"""
                   >>{word} ALL
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1005A.
                   PROCEDURE DIVISION.
                       DISPLAY "X"
                       STOP RUN.
            """);
        Assert.Contains(w, x => x.Contains(Code) && x.Contains("outside every compilation unit") && x.Contains(rule));
    }

    /// <summary>§2023:7.3.14.3 SR1, §2023:7.3.15.3 SR1, §2023:7.3.20.3 SR2 and §2023:7.3.22.3 SR2: FLAG-02 and
    /// FLAG-14 "may be specified only between clauses … and only between statements", and a PUSH / POP NAMING one
    /// inherits the rule — each inside a MOVE draws the warning, each between statements draws none.</summary>
    [Theory]
    [InlineData(">>FLAG-02 MOVE-TO-SAME-NAME ON", "§2023:7.3.14.3 SR1")]
    [InlineData(">>FLAG-14 ALL ON", "§2023:7.3.15.3 SR1")]
    [InlineData(">>PUSH FLAG-14", "§2023:7.3.22.3 SR2")]
    [InlineData(">>POP FLAG-02", "§2023:7.3.20.3 SR2")]
    public void FlagDirectivesAndNamedPushPop_InsideAStatement_Warn_BetweenStatements_DoNot(string directive, string rule)
    {
        string Program(bool inside) => $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1065{(inside ? "A" : "B")}.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 X PIC X.
                   PROCEDURE DIVISION.
                       MOVE
                   {(inside ? directive : "")}
                         "A" TO X
                   {(inside ? "" : directive)}
                       DISPLAY X
                       STOP RUN.
            """;
        Assert.Contains(Warnings(Program(inside: true)), x => x.Contains(Code) && x.Contains(rule) && x.Contains("MOVE statement"));
        Assert.DoesNotContain(Warnings(Program(inside: false)), x => x.Contains(Code));
    }

    [Fact]
    public void AfterEndProgram_IsOutside_ButAfterTheLastStatementOfAnOpenProgram_IsInside()
    {
        var closed = Warnings("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1005B.
                   PROCEDURE DIVISION.
                       DISPLAY "X"
                       STOP RUN.
                   END PROGRAM PB1005B.
                   >>POP ALL
            """);
        Assert.Contains(closed, x => x.Contains(Code) && x.Contains("outside every compilation unit"));
        var open = Warnings("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1005C.
                   PROCEDURE DIVISION.
                   >>PUSH ALL
                       DISPLAY "X"
                       STOP RUN.
                   >>POP ALL
            """);
        Assert.DoesNotContain(open, x => x.Contains(Code));
    }

    [Fact]
    public void InsideAStatement_Warns_BetweenNestedStatements_DoesNot()
    {
        var w = Warnings("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1005D.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 A PIC 9 VALUE 1.
                   PROCEDURE DIVISION.
                       IF A = 1
                   >>PUSH ALL
                           DISPLAY "IN"
                   >>POP ALL
                       END-IF
                       MOVE A
                   >>PUSH ALL
                           TO A
                   >>POP ALL
                       STOP RUN.
            """);
        var mine = w.Where(x => x.Contains(Code)).ToList();
        Assert.Single(mine);
        Assert.Contains("inside the MOVE statement", mine[0]);
    }

    [Fact]
    public void InsideAClause_Warns_BetweenClauses_DoesNot()
    {
        var w = Warnings("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1005E.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 A PIC 9(3)
                   >>PUSH ALL
                       VALUE 5.
                   >>POP ALL
                   01 B PIC X(3) VALUE
                   >>PUSH ALL
                       "ABC".
                   >>POP ALL
                   PROCEDURE DIVISION.
                       STOP RUN.
            """);
        var mine = w.Where(x => x.Contains(Code)).ToList();
        Assert.Single(mine);
        Assert.Contains("inside a clause (valueClause)", mine[0]);
    }

    /// <summary>A statement's own phrase (EVALUATE WHEN, SEARCH WHEN, SEARCH ALL WHEN, OPEN's file group)
    /// is part of the statement, so a directive written before it is inside the statement (§2023:7.3.22.3 SR3,
    /// §2023:7.3.15.3 SR1), and between statements it is not.</summary>
    [Theory]
    [InlineData("EVALUATE", "EVALUATE W\n>>PUSH ALL\nWHEN 1 DISPLAY \"A\"\nEND-EVALUATE")]
    [InlineData("SEARCH", "SEARCH T\n>>POP ALL\nAT END DISPLAY \"E\"\nWHEN T (I) = 1 DISPLAY \"A\"\nEND-SEARCH")]
    [InlineData("SEARCH", "SEARCH T\nWHEN\n>>PUSH ALL\nT (I) = 1 DISPLAY \"A\"\nEND-SEARCH")]
    [InlineData("SEARCH", "SEARCH ALL T\nWHEN\n>>FLAG-14 ALL ON\nT (I) = 1 DISPLAY \"A\"\nEND-SEARCH")]
    [InlineData("OPEN", "OPEN INPUT F1\n>>FLAG-14 ALL ON\nOUTPUT F2")]
    public void StatementPhrases_AreInsideTheStatement(string verb, string statement)
    {
        string Program(string body) => $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB6387.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT F1 ASSIGN TO "F1".
                       SELECT F2 ASSIGN TO "F2".
                   DATA DIVISION.
                   FILE SECTION.
                   FD F1.
                   01 R1 PIC X.
                   FD F2.
                   01 R2 PIC X.
                   WORKING-STORAGE SECTION.
                   01 W PIC 9 VALUE 1.
                   01 TB.
                       05 T PIC 9 OCCURS 3 INDEXED BY I.
                   PROCEDURE DIVISION.
                   {body}
                       STOP RUN.
            """;
        var inside = Warnings(Program(statement)).Where(x => x.Contains(Code)).ToList();
        Assert.Single(inside);
        Assert.Contains($"inside the {verb} statement", inside[0]);
        string between = statement.Replace(">>PUSH ALL\n", "").Replace(">>POP ALL\n", "").Replace(">>FLAG-14 ALL ON\n", "")
            + "\n>>PUSH ALL\nDISPLAY W\n>>POP ALL";
        Assert.DoesNotContain(Warnings(Program(between)), x => x.Contains(Code));
    }

    /// <summary>The procedure division header is in the procedure division and is no statement, so
    /// a directive between its USING, RETURNING and RAISING phrases is between no two statements (§2023:7.3.22.3 SR3,
    /// §2023:7.3.15.3 SR1); after the header's period, before the first statement, it is admitted.</summary>
    [Theory]
    [InlineData("USING L1\n>>PUSH ALL\nRETURNING L2.", true)]
    [InlineData("USING L1\n>>FLAG-14 ALL ON\nRETURNING L2.", true)]
    [InlineData("USING L1 RETURNING L2.\n>>PUSH ALL", false)]
    public void ProcedureDivisionHeader_IsNoStatementBoundary(string header, bool inside)
    {
        var w = Warnings($"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB6387H.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01 L1 PIC 9.
                   01 L2 PIC 9.
                   PROCEDURE DIVISION
                   {header}
                       DISPLAY L1
                       GOBACK.
                   END PROGRAM PB6387H.
            """).Where(x => x.Contains(Code)).ToList();
        if (inside)
        {
            Assert.Single(w);
            Assert.Contains("inside the procedure division header", w[0]);
        }
        else Assert.Empty(w);
    }

    [Fact]
    public void NamedForm_HasNoPositionRule()
    {
        // SR3 governs ALL only; a named PUSH/POP answers to SR2 ("where directive-name must not be specified").
        var w = Warnings("""
                   >>PUSH TURN
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB1005F.
                   PROCEDURE DIVISION.
                       DISPLAY "X"
                       STOP RUN.
                   >>POP TURN
            """);
        Assert.DoesNotContain(w, x => x.Contains(Code));
    }

    private static IReadOnlyList<string> Warnings(string source)
    {
        string path = Path.Combine(Path.GetTempPath(), $"pb1005_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2023) });
            var parsed = frontend.Parse(path, diags);
            var tree = parsed.Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var edition = new EditionContext(EditionInfo.Of(2023));
            new CompilationGroupBinder().Bind(tree!, edition, parsed.Directives);
            return [.. edition.Warnings];
        }
        finally { FileHarness.TryDelete(path); }
    }
}
