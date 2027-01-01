// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// Every user-facing diagnostic names the file, line and column the USER edits, through the ONE
/// origin map the preprocessing chain builds: the parse layer (the ANTLR listener, which reports every
/// syntax error at its own line), the binder (whose report sites each carry the position instead of a bare
/// <c>error CODE: message</c>), and the parse-tree conformance passes. A COPY, a REPLACE, a fixed-form
/// continuation join and a NIST archive marker each shift the RESULTANT text; none of them may shift a reported
/// line. Positions are <c>file(line,col)</c>, 1-based, the shape the parse-layer diagnostics always printed.
/// </summary>
public sealed class DiagnosticPositionTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("WiseOwlCobol_Pos_");

    public void Dispose() { ScratchDirectory.Remove(_dir); }

    private void Write(string name, string content) => File.WriteAllText(Path.Combine(_dir, name), content);

    /// <summary>Compile <paramref name="mainName"/> (already written into the test directory) and return every
    /// error + warning line the driver produced. The test directory, which holds the copybooks too, is named as a
    /// <c>--copy</c> search path, as a user names theirs: the default COBOL library is the working directory plus the
    /// --copy directories, never the source file's own (docs/CONFORMANCE.md DOC-A.1-40).</summary>
    private (bool Ok, List<Diagnostic> Lines) Compile(string mainName, int edition = 2023, bool checkOnly = true,
        string? nist = null, InitialReferenceFormat format = TestSourceFormat.Inline, Acceptance acceptance = Acceptance.Default)
    {
        var r = CompiledProgramCache.Compile(new CompilerDriver.Options(
            Path.Combine(_dir, mainName), EditionInfo.Of(edition, acceptance), Path.Combine(_dir, "out.dll"), NistTestName: nist,
            CheckOnly: checkOnly, CopyPaths: [_dir], SourceFormat: format));
        return (r.Success, [.. r.Diagnostics]);
    }

    private static void AssertPositioned(IEnumerable<Diagnostic> lines, string fileName, int line, string codeAndText)
    {
        var all = lines.ToList();
        Assert.True(all.Any(d => d.ToString().Contains($"{fileName}({line},") && d.ToString().Contains(codeAndText)),
            $"expected a diagnostic positioned at {fileName}({line},…) containing '{codeAndText}'; got:\n"
            + string.Join("\n", all.Select(d => d.ToString()).DefaultIfEmpty("(none)")));
    }

    private const string Head =
        "       IDENTIFICATION DIVISION.\n" +
        "       PROGRAM-ID. PB82T.\n" +
        "       DATA DIVISION.\n" +
        "       WORKING-STORAGE SECTION.\n" +
        "       01 W PIC X.\n";

    [Fact] // the parse layer: ANTLR's 1-based line went into a 0-based SourceLocation — every syntax error was one late
    public void ParseError_NamesTheSourceLine()
    {
        Write("p.cob", Head + "       PROCEDURE DIVISION.\n           MOVE 1 TO.\n           STOP RUN.\n");
        var (ok, lines) = Compile("p.cob");
        Assert.False(ok);
        AssertPositioned(lines, "p.cob", 7, "error COBOL");
        Assert.DoesNotContain(lines, d => d.ToString().Contains("p.cob(8,"));
    }

    [Fact] // the binder: a bind-time diagnostic carries file(line,col) — the statement cursor
    public void BindError_NamesFileLineAndColumn()
    {
        Write("b.cob", Head + "       PROCEDURE DIVISION.\n           MOVE UNDEF TO W.\n           STOP RUN.\n");
        var (ok, lines) = Compile("b.cob");
        Assert.False(ok);
        AssertPositioned(lines, "b.cob", 7, "error COBOL1639");
        Assert.Contains(lines, d => d.ToString().Contains("b.cob(7,17): error COBOL1639"));   // column 17 = the U of UNDEF, the reference (MOVE is at 12)
    }

    [Fact] // a diagnostic about an OPERAND stands at the operand, on the line of a continued statement
    public void OperandOnAContinuationLine_NamesItsOwnLineAndColumn()
    {
        const string DataHead =
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB4383.\n       DATA DIVISION.\n"
            + "       WORKING-STORAGE SECTION.\n       01 W PIC X.\n       01 T.\n          05 E OCCURS 2 INDEXED BY IX PIC X.\n"
            + "       PROCEDURE DIVISION.\n";
        // DISPLAY: two undefined names on the second line (the note's repro) — each at its own column, none at DISPLAY's (8,12).
        Write("pb4383a.cob", DataHead + "           DISPLAY W\n               Q-ONE Q-TWO.\n           STOP RUN.\n");
        var (ok, lines) = Compile("pb4383a.cob");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("pb4383a.cob(10,16): error COBOL1639") && d.Message.Contains("'Q-ONE'"));
        Assert.Contains(lines, d => d.ToString().Contains("pb4383a.cob(10,22): error COBOL1639") && d.Message.Contains("'Q-TWO'"));
        Assert.DoesNotContain(lines, d => d.ToString().Contains("pb4383a.cob(9,"));
        // DISPLAY of an index-name operand (the §2023:13.18.38.3 SR7 screen, COBOL1637) on the continuation line: the operand's position.
        Write("pb4383b.cob", DataHead + "           DISPLAY W\n               IX.\n           STOP RUN.\n");
        (ok, lines) = Compile("pb4383b.cob", acceptance: Acceptance.Strict);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("pb4383b.cob(10,16): error COBOL1637"));
        // The sibling arm every verb shares: MOVE's second receiver, undefined, on the continuation line.
        Write("pb4383c.cob", DataHead + "           MOVE \"A\" TO W\n               NOPE.\n           STOP RUN.\n");
        (ok, lines) = Compile("pb4383c.cob");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("pb4383c.cob(10,16): error COBOL1639") && d.Message.Contains("'NOPE'"));
        // The same screen at MOVE's sending operand and at an UNSTRING/STRING sending operand: the index-name's own position.
        Write("pb4383d.cob", DataHead + "           MOVE\n               IX TO W.\n           STOP RUN.\n");
        (ok, lines) = Compile("pb4383d.cob", acceptance: Acceptance.Strict);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("pb4383d.cob(10,16): error COBOL1637"));
        Write("pb4383e.cob", DataHead + "           STRING W\n               IX DELIMITED SIZE INTO W.\n           STOP RUN.\n");
        (ok, lines) = Compile("pb4383e.cob", acceptance: Acceptance.Strict);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("pb4383e.cob(10,16): error COBOL1637"));
    }

    /// <summary>The post-resolution half of the operand-position rule: the screens that run AFTER a reference resolved — the
    /// expression mapping's (§2023:13.18.38.3 SR7 index-name, §2023:8.8.1.1 class, LINAGE-COUNTER, a keyword-omitted function), the
    /// receiving chokepoint's bars, the arithmetic resultant's category (§2023:14.9.2.3 …) and a literal's refusal — name the
    /// OPERAND'S own line and column. The statement is on line 12 of the program below, its continuation on line 13.</summary>
    [Theory]
    [InlineData("           COMPUTE N = 1\n               + IX.", 13, 18, "COBOL1637")]    // §2023:13.18.38.3 SR7: index-name inside an arithmetic expression
    [InlineData("           COMPUTE N = 1\n               + W.", 13, 18, "COBOL0844")]     // §2023:8.8.1.1: alphanumeric item
    [InlineData("           COMPUTE N = 1\n               + G.", 13, 18, "COBOL0844")]     // §2023:8.8.1.1: group item
    [InlineData("           COMPUTE N = 1\n               + IDX.", 13, 18, "COBOL0844")]   // §2023:13.18.60.3 SR10: index data item
    [InlineData("           COMPUTE N = 1\n               + UPPER-CASE(\"B\").", 13, 18, "COBOL1543")]   // §2023:8.4.3.2.3: undeclared keyword-omitted function
    [InlineData("           COMPUTE N = 1\n               + LINAGE-COUNTER.", 13, 18, "COBOL5997")]      // §2023:8.4.3.14: no LINAGE clause
    [InlineData("           COMPUTE N = 1\n               + 1.0E+9000.", 13, 18, "COBOL1661")]          // §2023:8.3.3.3.3 SR3: exponent range
    [InlineData("           ADD 1 TO N\n               W.", 13, 16, "COBOL1675")]            // §2023:14.9.2.3: resultant category
    [InlineData("           ADD 1 TO N\n               NE.", 13, 16, "COBOL1675")]           // §2023:14.9.2.3: numeric-edited barred in place
    [InlineData("           ADD 1 TO N\n               G.", 13, 16, "COBOL1675")]            // group resultant
    [InlineData("           SUBTRACT 1 FROM N\n               IDX.", 13, 16, "COBOL1675")]   // index data item resultant
    [InlineData("           MULTIPLY 2 BY N\n               W.", 13, 16, "COBOL1675")]       // §2023:14.9.26.3 SR1
    [InlineData("           DIVIDE 2 INTO N GIVING N REMAINDER\n               W.", 13, 16, "COBOL1675")]   // §2023:14.9.12.3 SR2
    [InlineData("           MOVE 1 TO N\n               LINE-COUNTER.", 13, 16, "COBOL2197")]          // §2023:8.4.3.15.3
    [InlineData("           ADD 1 TO N\n               LINAGE-COUNTER.", 13, 16, "COBOL2026")]         // §2023:8.4.3.14.3
    [InlineData("           ADD 1 TO N\n               ADDRESS OF W.", 13, 16, "COBOL3979")]           // a data-address-identifier as a receiver
    [InlineData("           ADD \"A\" TO\n               N.", 12, 16, "COBOL0844")]                   // §2023:8.8.1.1: the literal, not the verb
    public void PostResolutionScreen_NamesTheOperandsOwnLineAndColumn(string statement, int line, int column, string code)
    {
        Write("pb4406.cob",
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB4406.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
            + "       01 W PIC X.\n       01 N PIC 9.\n       01 NE PIC 9.9.\n       01 G.\n          05 E OCCURS 2 INDEXED BY IX PIC X.\n"
            + "       01 IDX USAGE INDEX.\n       PROCEDURE DIVISION.\n" + statement + "\n           STOP RUN.\n");
        var (ok, lines) = Compile("pb4406.cob");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains($"pb4406.cob({line},{column}): error {code}"));
        Assert.DoesNotContain(lines, d => d.ToString().Contains("pb4406.cob(12,12): error"));   // the statement's own first token
    }

    /// <summary>A floating-point literal refused for its FORM (§2023:8.3.3.3.3 SR3, an exponent of more than four
    /// digits) is refused once. Its value is not judged again, neither against the decimal128 range of an expression operand
    /// (<c>LiteralOperandBinder.CheckLiteral</c>) nor against the binary64 range of a FLOAT-LONG item's VALUE (§2023:13.18.63.3 SR2,
    /// <c>ValueLiteralScreen</c>), so each written literal draws exactly one COBOL1661. A literal of the admitted form whose value
    /// lies outside those ranges still draws its range refusal.</summary>
    [Fact]
    public void ALiteralRefusedForItsForm_IsRefusedOnce()
    {
        Write("pb6599.cob",
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6599.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
            + "       01 X PIC 9(5).\n       01 F USAGE FLOAT-LONG VALUE 1.5E99999999999.\n       01 G USAGE FLOAT-LONG VALUE 1.5E+999.\n"
            + "       PROCEDURE DIVISION.\n           MOVE 1.5E99999999999 TO X.\n           COMPUTE X = X + 2.5E+9000.\n           STOP RUN.\n");
        var (ok, lines) = Compile("pb6599.cob");
        Assert.False(ok);
        Assert.Single(lines, d => d.ToString().Contains("pb6599.cob(6,") && d.Code == "COBOL1661");    // form only
        Assert.Single(lines, d => d.ToString().Contains("pb6599.cob(9,") && d.Code == "COBOL1661");    // form only
        Assert.Single(lines, d => d.ToString().Contains("pb6599.cob(7,") && d.Code == "COBOL1661" && d.Message.Contains("binary64"));   // admitted form, VALUE range
        Assert.Single(lines, d => d.ToString().Contains("pb6599.cob(10,") && d.Code == "COBOL1661" && d.Message.Contains("decimal128"));   // admitted form, operand range
    }

    /// <summary>The FLAG-14 data-description detectors read the description a TYPE clause stands for, "as though
    /// the data description identified by type-name-1 had been coded in place of the TYPE clause" (§2023:13.18.57.4 GR1). An item
    /// typed by a numeric-edited typedef with VALUE ZERO is flagged VALUE-ZERO (§2023:7.3.15.4 GR4l) like its written twin, and
    /// neither it nor an item typed by PIC X(3) has "no specified length", so neither is flagged VALUE-FIG-CON-LENGTH (GR4 k).</summary>
    [Fact]
    public void FlagFourteen_ReadsTheDescriptionATypeClauseStandsFor()
    {
        Write("pb6715.cob",
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6715.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
            + "       >>FLAG-14 VALUE-ZERO ON\n       >>FLAG-14 VALUE-FIG-CON-LENGTH ON\n"
            + "       01 NE-T TYPEDEF PIC ZZ9.99.\n       01 X-T TYPEDEF PIC X(3).\n       01 W.\n"
            + "          05 A TYPE NE-T VALUE ZERO.\n          05 B PIC ZZ9.99 VALUE ZERO.\n          05 C TYPE X-T VALUE SPACE.\n"
            + "       PROCEDURE DIVISION.\n           DISPLAY A B C.\n           STOP RUN.\n");
        var (ok, lines) = Compile("pb6715.cob");
        Assert.True(ok, string.Join("\n", lines));
        Assert.Single(lines, d => d.ToString().Contains("pb6715.cob(10,") && d.Message.Contains("VALUE-ZERO"));
        Assert.Single(lines, d => d.ToString().Contains("pb6715.cob(11,") && d.Message.Contains("VALUE-ZERO"));
        Assert.DoesNotContain(lines, d => d.Message.Contains("VALUE-FIG-CON-LENGTH"));
    }

    /// <summary>The 2002 Annex F.2 item 108 gate (qualified-index-name-2002) and item 16 gate
    /// (class-condition-alphabet-name-2002) report at the WRITTEN WORD they gate — the qualified index-name, the
    /// alphabet-name — never at the SEARCH / SET / PERFORM / IF statement they sit in, which carries several operands
    /// (ISO §2023:8.4.2.2.3 SR6 names the qualified form; the gate fires once per written reference). Each program is
    /// compiled at COBOL-85, where the construct is below its edition. The statement under test starts on line 14
    /// at column 12, so a report at (14,12) is the statement's position and the failure this test pins.</summary>
    [Theory]
    [InlineData("           SEARCH E VARYING IX OF T\n               WHEN E (IX) = \"A\" CONTINUE\n           END-SEARCH", 14, 29)]   // the SEARCH VARYING index-name (the note's repro)
    [InlineData("           SEARCH E VARYING IX\n               WHEN E (IX OF T) = \"A\" CONTINUE\n           END-SEARCH", 15, 24)]   // a subscript's index-name, on the WHEN line
    [InlineData("           SET IX OF T TO 2", 14, 16)]                                                                       // SET's receiving index-name
    [InlineData("           MOVE \"A\" TO W\n           DISPLAY E (IX OF T)", 15, 23)]                                        // a subscript of another statement
    [InlineData("           PERFORM VARYING IX FROM 1 BY 1\n               UNTIL IX OF T > 2 CONTINUE END-PERFORM", 15, 22)]  // a relation condition's operand
    [InlineData("           IF W = \"A\" AND W IS AL DISPLAY \"Y\" END-IF", 14, 32)]                                              // item 16: the alphabet-name of a class condition
    public void EditionGateOfAWrittenWord_NamesTheWordNotTheStatement(string statement, int line, int column)
    {
        Write("pb4485.cob",
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB4485.\n       ENVIRONMENT DIVISION.\n"
            + "       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n           ALPHABET AL IS NATIVE.\n"
            + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 W PIC X.\n"
            + "       01 T.\n          05 E PIC X OCCURS 3 INDEXED BY IX.\n       PROCEDURE DIVISION.\n       MAIN-P.\n"
            + statement + "\n           STOP RUN.\n");
        var (ok, lines) = Compile("pb4485.cob", edition: 85);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains($"pb4485.cob({line},{column}): error COBOL0900"));
        Assert.DoesNotContain(lines, d => d.ToString().Contains("pb4485.cob(14,12): error"));   // the statement's own first token
    }

    /// <summary>EVERY report <c>NameResolution.ResolveIndexName</c> makes about a written
    /// index-name reference stands at that word, not only the edition gate — the ISO §2023:8.4.2.2.3 SR6 "not defined"
    /// (the qualifier names no table declaring the index-name), the SR1 ambiguity (two tables declare the same index-name,
    /// the bare reference names neither), and the §2023:13.7.3 SR4e refusal of a linkage table's index-name. Default
    /// edition, so the 2002 gate is silent and the position under test is the resolution diagnostic's own. Every statement
    /// here starts at column 12, so a report at column 12 of the reference's line is a statement's position.</summary>
    [Theory]
    [InlineData("           SET IX OF W TO 2", 13, 16, "is not defined")]                                      // SR6: the qualifier names no table of IX
    [InlineData("           SEARCH E VARYING IX OF W\n               WHEN E (1) = \"A\" CONTINUE\n           END-SEARCH", 13, 29, "is not defined")]
    [InlineData("           SET IX TO 2", 13, 16, "does not uniquely identify")]                              // SR1: T and T2 both declare IX
    [InlineData("           MOVE \"A\" TO W\n           DISPLAY E (IX)", 14, 23, "does not uniquely identify")]
    public void ResolutionDiagnosticOfAWrittenIndexName_NamesTheWordNotTheStatement(string statement, int line, int column, string text)
    {
        Write("pb4485r.cob",
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB4485R.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
            + "       01 W PIC X.\n       01 T.\n          05 E PIC X OCCURS 3 INDEXED BY IX.\n"
            + "       01 T2.\n          05 E2 PIC X OCCURS 3 INDEXED BY IX.\n       PROCEDURE DIVISION.\n       MAIN-P.\n"
            + "           CONTINUE\n" + statement + "\n           STOP RUN.\n");
        var (ok, lines) = Compile("pb4485r.cob");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains($"pb4485r.cob({line},{column}): error COBOL1639") && d.ToString().Contains(text));
        Assert.DoesNotContain(lines, d => d.ToString().Contains($"pb4485r.cob({line},12): error COBOL1639"));   // the statement's first token
    }

    /// <summary>SELF is defined only within a method definition (§2023:8.4.3.8.3 SR1), so as an argument of an INVOKE in a program it is
    /// refused, and the refusal stands at the word SELF on its own line.</summary>
    [Fact]
    public void SelfAsAnArgumentOutsideAMethod_IsRefusedAtTheWord()
    {
        Write("selfarg.cob",
            "       IDENTIFICATION DIVISION.\n       CLASS-ID. SELFARGC INHERITS FROM BASE.\n       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n"
            + "       REPOSITORY.\n           CLASS BASE.\n       IDENTIFICATION DIVISION.\n       FACTORY.\n       PROCEDURE DIVISION.\n"
            + "       IDENTIFICATION DIVISION.\n       METHOD-ID. TAKE.\n       DATA DIVISION.\n       LINKAGE SECTION.\n       01 O USAGE OBJECT REFERENCE.\n"
            + "       PROCEDURE DIVISION USING O.\n           GOBACK.\n       END METHOD TAKE.\n       END FACTORY.\n       END CLASS SELFARGC.\n"
            + "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. SELFARGP.\n       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n"
            + "       REPOSITORY.\n           CLASS SELFARGC.\n       PROCEDURE DIVISION.\n           INVOKE SELFARGC \"TAKE\" USING BY CONTENT\n               SELF.\n"
            + "           STOP RUN.\n       END PROGRAM SELFARGP.\n");
        var (ok, lines) = Compile("selfarg.cob");
        Assert.False(ok);
        string refusal = Assert.Single(lines, d => d.Code == "COBOL0828").ToString();
        Assert.Contains("selfarg.cob(28,16): error COBOL0828", refusal);
        Assert.Contains("SELF is defined only within a method definition", refusal);
    }

    /// <summary>A counter register in the WHEN phrase of SEARCH ALL is neither a condition-name (Format 2, §2023:14.9.37.2) nor a data-name of
    /// the KEY phrase (§2023:14.9.37.3 SR8), and each refusal names the register as it is written, never its qualifier F alone.</summary>
    [Theory]
    [InlineData("LINAGE-COUNTER OF F", "COBOL1757", "'LINAGE-COUNTER OF F' is not a condition-name")]
    [InlineData("LINAGE-COUNTER OF F = 1", "COBOL1965", "'LINAGE-COUNTER OF F' is not referenced in the KEY phrase")]
    [InlineData("LINAGE-COUNTER = 1", "COBOL1965", "'LINAGE-COUNTER' is not referenced in the KEY phrase")]
    public void ACounterRegisterInASearchAllWhenPhrase_IsNamedAsWritten(string condition, string code, string text)
    {
        Write("searchreg.cob",
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. SRCHREG.\n       ENVIRONMENT DIVISION.\n       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n"
            + "           SELECT F ASSIGN TO \"searchreg.txt\".\n       DATA DIVISION.\n       FILE SECTION.\n       FD F LINAGE IS 10 LINES.\n       01 R PIC X(10).\n"
            + "       WORKING-STORAGE SECTION.\n       01 T.\n          05 E OCCURS 3 ASCENDING KEY IS K INDEXED BY IX.\n             10 K PIC 9.\n"
            + "       PROCEDURE DIVISION.\n           SEARCH ALL E WHEN\n               " + condition + "\n               CONTINUE\n           END-SEARCH.\n           STOP RUN.\n");
        var (ok, lines) = Compile("searchreg.cob");
        Assert.False(ok);
        string refusal = Assert.Single(lines).ToString();
        Assert.Contains($"searchreg.cob(17,16): error {code}", refusal);
        Assert.Contains(text, refusal);
    }

    /// <summary>A VALUE literal of the wrong class in a type declaration breaks §2023:13.18.63.3 SR7 where it is written, so it is refused once, at
    /// the declaration, however many entries use the type: none, one or two.</summary>
    [Theory]
    [InlineData("")]
    [InlineData("       01 A TYPE NT.\n")]
    [InlineData("       01 A TYPE NT.\n       01 G.\n          05 B TYPE NT.\n")]
    public void AValueLiteralOfATypeDeclaration_IsRefusedOnceAtTheDeclaration(string users)
    {
        Write("typeval.cob",
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. TYPEVAL.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
            + "       01 NT TYPEDEF PIC ZZ9 USAGE NATIONAL VALUE \"ABC\".\n" + users + "       PROCEDURE DIVISION.\n           STOP RUN.\n");
        var (ok, lines) = Compile("typeval.cob");
        Assert.False(ok);
        string refusal = Assert.Single(lines, d => d.ToString().Contains("error")).ToString();
        Assert.Contains("typeval.cob(5,", refusal);
        Assert.Contains("error COBOL5984", refusal);
    }

    [Fact] // the §2023:13.7.3 SR4e refusal of a linkage table's index-name stands at the word
    public void LinkageIndexNameRefusal_NamesTheWordNotTheStatement()
    {
        Write("pb4485l.cob",
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB4485L.\n       DATA DIVISION.\n       LINKAGE SECTION.\n"
            + "       01 T.\n          05 E PIC X OCCURS 3 INDEXED BY IX.\n       PROCEDURE DIVISION.\n       MAIN-P.\n"
            + "           CONTINUE\n           SET IX TO 2\n           STOP RUN.\n");
        var (ok, lines) = Compile("pb4485l.cob");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("pb4485l.cob(10,16): error COBOL2746"));
        Assert.DoesNotContain(lines, d => d.ToString().Contains("pb4485l.cob(10,12): error"));
    }

    [Fact] // a PICTURE string's trimmed clause separator (`PIC X, VALUE …`) must not shift the column
    // of every later token on the line — the lexer restores its column after it seeks back over the ',', so a
    // diagnostic on the VALUE literal does not point one column right. The two lines differ only in ',' versus ' ', so the
    // literal is at the same column in both, and a diagnostic anchored on it must say so.
    public void TokenAfterTrimmedPictureSeparator_KeepsItsColumn()
    {
        string At(string name, string pictureTail)
        {
            Write(name, Head + $"       01 V PIC X{pictureTail} VALUE \"A\"B.\n       PROCEDURE DIVISION.\n           STOP RUN.\n");
            var (ok, lines) = Compile(name);
            Assert.False(ok);
            string d = Assert.Single(lines, l => l.Code == "COBOL2633").ToString();   // §2023:8.3.5 SR5: anchored on the literal
            return d[d.IndexOf($"{name}(", StringComparison.Ordinal)..d.IndexOf(')')];
        }
        Assert.Equal(At("s.cob", " ").Replace("s.cob", ""), At("c.cob", ",").Replace("c.cob", ""));
    }

    [Fact] // the entry cursor: a data-description diagnostic names its entry's line
    public void DataEntryError_NamesTheEntryLine()
    {
        Write("d.cob", Head + "       01 V PIC 9 VALUE 123.\n       PROCEDURE DIVISION.\n           STOP RUN.\n");
        var (ok, lines) = Compile("d.cob");
        Assert.False(ok);
        AssertPositioned(lines, "d.cob", 6, "error COBOL1625");   // §2023:13.18.63.3 SR2: 123 is no value of PIC 9
    }

    [Fact] // COPY: the lines AFTER a COPY are the main file's own; the copied text names the copybook
    public void Copy_MainLinesStayMain_CopiedLinesNameTheCopybook()
    {
        Write("three.cpy", "       01 C1 PIC X.\n       01 C2 PIC X.\n       01 C3 PIC X.\n");
        Write("proc.cpy", "      *> line 1 of proc.cpy\n           MOVE NOPE TO W.\n");
        Write("c.cob", Head
            + "       COPY \"three.cpy\".\n"                 // line 6 (three lines incorporated)
            + "       PROCEDURE DIVISION.\n"                 // line 7
            + "           MOVE UNDEFINED-ITEM TO W.\n"       // line 8 (resultant ordinal 10)
            + "           COPY \"proc.cpy\".\n"              // line 9
            + "           STOP RUN.\n");
        var (ok, lines) = Compile("c.cob");
        Assert.False(ok);
        AssertPositioned(lines, "c.cob", 8, "'UNDEFINED-ITEM' is not defined");
        AssertPositioned(lines, "proc.cpy", 2, "'NOPE' is not defined");
        Assert.DoesNotContain(lines, d => d.ToString().Contains("c.cob(10,"));
    }

    [Fact] // a syntax error INSIDE a copybook names the copybook's own line
    public void ParseErrorInsideCopybook_NamesTheCopybookLine()
    {
        Write("bad.cpy", "      *> line 1\n           MOVE 1 TO.\n");
        Write("k.cob", Head + "       PROCEDURE DIVISION.\n           COPY \"bad.cpy\".\n           STOP RUN.\n");
        var (ok, lines) = Compile("k.cob");
        Assert.False(ok);
        AssertPositioned(lines, "bad.cpy", 2, "error COBOL");
    }

    [Fact] // REPLACE: the statement's own line vanishes from the resultant text; later lines keep their numbers
    public void ReplaceStatement_DoesNotShiftLaterLines()
    {
        Write("r.cob", Head
            + "       REPLACE ==XYZZY== BY ==PLUGH==.\n"    // line 6 — vanishes
            + "       PROCEDURE DIVISION.\n"                 // line 7
            + "           MOVE UNDEF TO W.\n"                // line 8
            + "           STOP RUN.\n");
        var (ok, lines) = Compile("r.cob");
        Assert.False(ok);
        AssertPositioned(lines, "r.cob", 8, "error COBOL1639");
    }

    [Fact] // a fixed-form continuation JOINS two physical lines; the lines after it keep their physical numbers
    public void FixedFormContinuation_DoesNotShiftLaterLines()
    {
        Write("f.cob", Head
            + "       01 L PIC X(30) VALUE \"a continued literal spanning two physi\n"   // line 6
            + "      -    \"cal lines\".\n"                                                // line 7 (joined into 6)
            + "       PROCEDURE DIVISION.\n"                                              // line 8
            + "           MOVE UNDEF TO W.\n"                                             // line 9
            + "           STOP RUN.\n");
        var (ok, lines) = Compile("f.cob", format: InitialReferenceFormat.Fixed);   // a continuation line is a fixed-form rule
        Assert.False(ok);
        AssertPositioned(lines, "f.cob", 9, "error COBOL1639");
    }

    [Fact] // under --nist a CCVS archive marker line is blanked, not dropped — the physical numbering holds
    public void NistArchiveMarker_DoesNotShiftLaterLines()
    {
        Write("n.cob", "*HEADER,COBOL,PB82N\n" + Head + "       PROCEDURE DIVISION.\n           MOVE UNDEF TO W.\n           STOP RUN.\n");
        var (ok, lines) = Compile("n.cob", nist: "PB82N");
        Assert.False(ok);
        AssertPositioned(lines, "n.cob", 8, "error COBOL1639");
    }

    [Fact] // and without --nist the same line is NOT discarded: its indicator area holds 'R' (§2023:6.3.3)
    public void ArchiveMarker_OutsideNist_IsDiagnosedAtItsOwnLine()
    {
        Write("m.cob", "*HEADER,COBOL,PB82N\n" + Head + "       PROCEDURE DIVISION.\n           STOP RUN.\n");
        var (ok, lines) = Compile("m.cob", format: InitialReferenceFormat.Fixed);   // the standard default (§2023:7.3.24.3 GR2)
        Assert.False(ok);
        AssertPositioned(lines, "m.cob", 1, "error COBOL2616");
    }

    /// <summary>A diagnostic names the PHYSICAL COLUMN, in every producer arm of the source
    /// map. The fixed-form logical conversion (§2023:6.5) keeps only the program-text area (positions 8 to margin R), joins a
    /// continuation line's text onto the latest logical line, and the line-entry stage expands a TAB; COPY and REPLACE
    /// splice text of other lengths into a line. The resultant column the parser and the binder hold is none of the
    /// user's columns, so each arm is pinned at the column the programmer's editor shows: `char_neg_typedef85` reports
    /// the word written at column 16 at its physical column, not at the resultant `(5,9)`.</summary>
    [Theory]
    // a plain fixed-form line: the parse error at the '.' written in column 21
    [InlineData("plain", "       PROCEDURE DIVISION.\n           MOVE 1 TO.\n           STOP RUN.\n", "plain.cob(7,21)", "COBOL5506")]
    // the binder's operand cursor on a plain fixed-form line: the undefined UNDEF at column 20 (DISPLAY is at 12)
    [InlineData("cursor", "       PROCEDURE DIVISION.\n           DISPLAY UNDEF.\n           STOP RUN.\n", "cursor.cob(7,20)", "COBOL1639")]
    // a fixed continuation FRAGMENT: the '.' is on the continuation line, at its own line and column
    [InlineData("contin", "       PROCEDURE DIVISION.\n           MOVE \"ABC\n      -    \"DEF\" TO.\n           STOP RUN.\n", "contin.cob(8,20)", "COBOL5506")]
    // a TAB in the program text counts ONE column, as in the editor (the tab expanded to positions 18-24)
    [InlineData("tabbed", "       PROCEDURE DIVISION.\n           MOVE 1\tTO.\n           STOP RUN.\n", "tabbed.cob(7,21)", "COBOL5506")]
    // after a >>SOURCE FORMAT FREE switch the line is read whole: UNDEF at column 12 (DISPLAY is at 4)
    [InlineData("switch", "       >>SOURCE FORMAT FREE\nPROCEDURE DIVISION.\n   DISPLAY UNDEF.\n   STOP RUN.\n", "switch.cob(8,12)", "COBOL1639")]
    public void FixedForm_DiagnosticNamesThePhysicalColumn(string name, string tail, string position, string code)
    {
        Write(name + ".cob", Head + tail);
        var (ok, lines) = Compile(name + ".cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.True(lines.Any(d => d.ToString().Contains(position + ": error " + code)),
            $"expected '{position}: error {code}'; got:\n" + string.Join("\n", lines));
    }

    /// <summary>The period-where-an-operand-is-due sentence cites the rule it states: a
    /// bracketed portion of a general format may be omitted (§2023:5.2.6.2), and only names the clause, with no gloss, true of every format whether or not its
    /// operand is in braces (`MOVE CORRESPONDING G1 TO.` has identifier-4 unbraced); it quotes no brace rule.</summary>
    [Theory]
    [InlineData("MOVE 1 TO.")]
    [InlineData("MOVE CORRESPONDING G1 TO.")]
    public void PeriodWhereAnOperandIsDue_CitesTheBracketRule_NotABraceRule(string statement)
    {
        Write("cite.cob", Head + "       PROCEDURE DIVISION.\n           " + statement + "\n           STOP RUN.\n");
        var (ok, lines) = Compile("cite.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        var line = Assert.Single(lines, d => d.ToString().Contains("error COBOL5506"));
        Assert.Contains("§2023:5.2.6.2", line.ToString().Replace("ISO ", ""));
        Assert.DoesNotContain("within braces", line.Message);
        Assert.DoesNotContain("only a portion", line.Message);   // no gloss the clause does not carry
    }

    [Fact] // the copybook arm and the REPLACE arm keep the physical column
    public void FixedForm_CopybookAndReplacedText_NameThePhysicalColumn()
    {
        Write("cols.cpy", "      *> line 1\n               MOVE 1 TO.\n");   // the '.' in column 25 of the copybook's line 2
        Write("k7.cob", Head + "       PROCEDURE DIVISION.\n           COPY \"cols.cpy\".\n           STOP RUN.\n");
        var (ok, lines) = Compile("k7.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("cols.cpy(2,25): error COBOL5506"));
        // REPLACE substitutes a SHORTER text before the error on the same line: the '.' keeps the column it was written in
        Write("r7.cob", Head + "       REPLACE ==LONG-REPLACED-OPERAND== BY ==1==.\n       PROCEDURE DIVISION.\n"
            + "           MOVE LONG-REPLACED-OPERAND TO.\n           STOP RUN.\n");
        (ok, lines) = Compile("r7.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("r7.cob(8,41): error COBOL5506"));
    }

    /// <summary>Text a REPLACE statement or a REPLACING phrase places is at no column of the user's line: whatever word of it a diagnostic is about,
    /// the position is the replaced word's in the source and the message names the word of the replacement. The text here is longer than the line it
    /// lands on, so a column counted along it would lie beyond the line's end.</summary>
    [Theory]
    [InlineData(InitialReferenceFormat.Fixed)]
    [InlineData(InitialReferenceFormat.Free)]
    public void PlacedText_StandsAtTheReplacedWord(InitialReferenceFormat format)
    {
        const string text = "MOVE NOSUCH-A TO W MOVE NOSUCH-B TO W";
        Write("pr.cob", Head + "       PROCEDURE DIVISION.\n           REPLACE ==XX1== BY ==" + text + "==.\n           XX1\n           MOVE NOSUCH-C TO W.\n           STOP RUN.\n");
        var (ok, lines) = Compile("pr.cob", format: format);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("pr.cob(8,12): error COBOL1639: 'NOSUCH-A'"));
        Assert.Contains(lines, d => d.ToString().Contains("pr.cob(8,12): error COBOL1639: 'NOSUCH-B'"));   // two mistakes at one position are two diagnostics
        Assert.Contains(lines, d => d.ToString().Contains("pr.cob(9,17): error COBOL1639: 'NOSUCH-C'"));

        // COPY REPLACING: the replaced word is in the library text, so the position is there.
        Write("pl.cpy", "           XX1 DISPLAY NOSUCH-C.\n");
        Write("pc.cob", Head + "       PROCEDURE DIVISION.\n           COPY \"pl.cpy\"\n           REPLACING ==XX1== BY\n           ==" + text + "==.\n           STOP RUN.\n");
        (ok, lines) = Compile("pc.cob", format: format);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("pl.cpy(1,12): error COBOL1639: 'NOSUCH-A'"));
        Assert.Contains(lines, d => d.ToString().Contains("pl.cpy(1,12): error COBOL1639: 'NOSUCH-B'"));
        Assert.Contains(lines, d => d.ToString().Contains("pl.cpy(1,24): error COBOL1639: 'NOSUCH-C'"));
    }

    /// <summary>A replacement of a part of a word (REPLACE LEADING) keeps the word's own position, and the words the user wrote keep their columns.</summary>
    [Fact]
    public void PlacedPartOfAWord_StandsAtTheWord()
    {
        Write("pw.cob", Head + "       PROCEDURE DIVISION.\n           REPLACE LEADING ==AB== BY ==LONGER-NAME==.\n           DISPLAY AB-X NOSUCH.\n           STOP RUN.\n");
        var (ok, lines) = Compile("pw.cob");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("pw.cob(8,20): error COBOL1639: 'LONGER-NAME-X'"));
        Assert.Contains(lines, d => d.ToString().Contains("pw.cob(8,25): error COBOL1639: 'NOSUCH'"));
    }

    /// <summary>One mistake, one diagnostic: a record of a CD whose description is refused leaves the CD's area without a place, and the
    /// communication statements that use the CD report nothing more.</summary>
    [Theory]
    [InlineData("INPUT", "RECEIVE C MESSAGE INTO W. ENABLE INPUT C. DISABLE INPUT C. ACCEPT C MESSAGE COUNT.")]
    [InlineData("OUTPUT", "SEND C FROM W WITH EMI. PURGE C. ENABLE OUTPUT C. DISABLE OUTPUT C.")]
    [InlineData("I-O", "SEND C FROM W WITH EMI. RECEIVE C SEGMENT INTO W. PURGE C. ENABLE I-O TERMINAL C.")]
    public void CommunicationStatementOverARefusedRecord_DrawsTheEntrysDiagnosticAlone(string mode, string statements)
    {
        foreach (int edition in (int[])[85, 2002])
        {
            Write("cd.cob", Head + "       COMMUNICATION SECTION.\n       CD C FOR " + mode + ".\n       01 R FLOAT-DECIMAL-16.\n       PROCEDURE DIVISION.\n       P0.\n           "
                + statements.Replace(". ", ".\n           ") + "\n           STOP RUN.\n");
            var (ok, lines) = Compile("cd.cob", edition);
            Assert.False(ok);
            Assert.Contains("cd.cob(8,8): error COBOL1564", Assert.Single(lines, d => d.ToString().Contains("): error ")).ToString());
        }
    }

    /// <summary>One mistake, one diagnostic: an ALPHABET clause that is refused is reported there, and a SORT or MERGE whose COLLATING SEQUENCE
    /// phrase names the alphabet reports nothing more.</summary>
    [Theory]
    [InlineData("SORT SF ASCENDING SR SEQUENCE SWE USING GF GIVING GF")]
    [InlineData("MERGE SF ASCENDING SR SEQUENCE SWE USING GF G2 GIVING G3")]
    public void SortOverARefusedAlphabet_DrawsTheClausesDiagnosticAlone(string statement)
    {
        foreach (int edition in (int[])[85, 2002, 2014, 2023])
        {
            Write("al.cob", "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB9179A.\n       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n"
                + "           ALPHABET SWE IS SV.\n       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n           SELECT SF ASSIGN \"S\".\n           SELECT GF ASSIGN \"G\".\n"
                + "           SELECT G2 ASSIGN \"H\".\n           SELECT G3 ASSIGN \"I\".\n       DATA DIVISION.\n       FILE SECTION.\n       SD SF.\n       01 SR PIC X(5).\n"
                + "       FD GF.\n       01 GR PIC X(5).\n       FD G2.\n       01 GS PIC X(5).\n       FD G3.\n       01 GT PIC X(5).\n       PROCEDURE DIVISION.\n       P0.\n"
                + "           " + statement + ".\n           STOP RUN.\n");
            var (ok, lines) = Compile("al.cob", edition);
            Assert.False(ok);
            Assert.Contains("al.cob(6,12): error COBOL1907", Assert.Single(lines, d => d.ToString().Contains("): error ")).ToString());
        }
    }

    /// <summary>The --nist CCVS placeholder substitution is a MAPPED stage: a placeholder and its
    /// substitute differ in length, and every token to the right of one keeps the column the programmer wrote it at. Each
    /// arm of the stage is pinned with a ')' that closes nothing, written after the placeholder: the
    /// substitute LONGER than the placeholder (<c>XXXXX058</c> → <c>"CONTROL"</c>, 8 → 9), SHORTER (<c>XXXXX083</c> →
    /// <c>DOTNET</c>, 8 → 6), the SELECT-entry arm that rewrites inside a region (<c>XXXXP001</c> → <c>"TF001"</c>), a
    /// DELETED card (<c>XXXXX069</c>, 8 → 0), and a placeholder in COPY library text, which takes the copybook's
    /// own file, line and column.</summary>
    [Fact]
    public void Nist_PlaceholderSubstitution_KeepsTheColumnsToItsRight()
    {
        Write("nx.cob", Head + "       PROCEDURE DIVISION.\n           DISPLAY XXXXX058 W ) .\n           STOP RUN.\n");
        var (ok, lines) = Compile("nx.cob", edition: 85, nist: "NX");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("nx.cob(7,31): error COBOL2995"));   // longer: the ')' is in column 31

        Write("ns.cob", "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. NS.\n       ENVIRONMENT DIVISION.\n"
            + "       CONFIGURATION SECTION.\n       OBJECT-COMPUTER. XXXXX083 ) .\n"   // shorter: the ')' is in column 34
            + "       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n"
            + "           SELECT F ASSIGN TO XXXXP001 ORGANIZATION IS RELATIVE ) .\n"   // in a SELECT entry: column 65
            + "       DATA DIVISION.\n       PROCEDURE DIVISION.\n           STOP RUN.\n");
        (ok, lines) = Compile("ns.cob", edition: 85, nist: "NS");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("ns.cob(5,34): error COBOL2995"));
        Assert.Contains(lines, d => d.ToString().Contains("ns.cob(8,65): error COBOL2995"));

        Write("nd.cob", Head + "       PROCEDURE DIVISION.\n           DISPLAY XXXXX069 W ) .\n           STOP RUN.\n");
        (ok, lines) = Compile("nd.cob", edition: 85, nist: "ND");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("nd.cob(7,31): error COBOL2995"));   // deleted: the ')' STAYS in column 31

        // the unit is COBOL-85, so COPY names its library text by a WORD (a literal name is COBOL-2002: VCR row 7.44)
        Write("NC.CPY", "           DISPLAY XXXXX058 W ) .\n");
        Write("nk.cob", Head + "       PROCEDURE DIVISION.\n           COPY NC.\n           STOP RUN.\n");
        (ok, lines) = Compile("nk.cob", edition: 85, nist: "NK");
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("NC.CPY(1,31): error COBOL2995"));
        Assert.DoesNotContain(lines, d => d.Code == "COBOL0900");
    }

    /// <summary>Two supplementary-plane letters (Annex B extended letters, ISO §2023:8.1.3.2 GR4): four UTF-16 units, two
    /// character positions.</summary>
    private const string Wide = "\U0001000D\U0001000E";

    /// <summary>ONE column unit for every diagnostic: the CHARACTER POSITION (ISO §2023:6.1 GR1a, §2023:6.3.1).
    /// The parser counts UTF-16 units and the reference-format gates counted positions, so on a line holding a
    /// supplementary-plane character a parser diagnostic named a column two to the right of the gate's for the same place.
    /// Each producer arm of the source map is pinned: a plain fixed-form line, a line that also holds a TAB, a continuation
    /// line (the span a join appends), free form, and a copybook.</summary>
    [Theory]
    // ZZZ stands in character position 24 of the line, after two letters of two units each (positions 12-13)
    [InlineData("supplementary", "       01  Wide PIC X(2) ZZZ.\n", "supplementary.cob(6,24)", "COBOL1941")]
    // a TAB counts one column and the letters one each: the TAB, 01, two blanks, two letters, PIC X(2) and a blank precede ZZZ
    [InlineData("suptab", "\t01  Wide PIC X(2) ZZZ.\n", "suptab.cob(6,18)", "COBOL1941")]
    public void FixedForm_SupplementaryCharactersCountOnePosition(string name, string dataLine, string position, string code)
    {
        Write(name + ".cob", Head + dataLine.Replace("Wide", Wide) + "       PROCEDURE DIVISION.\n           STOP RUN.\n");
        var (ok, lines) = Compile(name + ".cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.True(lines.Any(d => d.ToString().Contains(position + ": error " + code)),
            $"expected '{position}: error {code}'; got:\n" + string.Join("\n", lines));
    }

    [Fact] // the parser's diagnostic and a reference-format gate's, on ONE line, name the columns of the same unit
    public void FixedForm_ParserAndGateOnOneLine_NameTheSameUnit()
    {
        // A reference-format error stops the compilation before the parser runs, so the line is compiled twice: as written,
        // ZZZ is the parser's error at character position 24; with an unseparated floating comment indicator after its period
        // (ZZZ. occupies positions 24-27), the gate's error is at position 28 - one unit, one line, both counted from the margin.
        Write("one.cob", Head + $"       01  {Wide} PIC X(2) ZZZ.\n       PROCEDURE DIVISION.\n           STOP RUN.\n");
        var (ok, lines) = Compile("one.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("one.cob(6,24): error COBOL1941"));
        Write("two.cob", Head + $"       01  {Wide} PIC X(2) ZZZ.*> c\n       PROCEDURE DIVISION.\n           STOP RUN.\n");
        (ok, lines) = Compile("two.cob", format: InitialReferenceFormat.Fixed, acceptance: Acceptance.Strict);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("two.cob(6,28): error COBOL2495"));
    }

    [Fact] // a continuation line's text is joined onto the latest logical line as spans of its own: the '.' is at position 20
    public void FixedFormContinuation_SupplementaryCharacters_NameTheirPosition()
    {
        Write("scont.cob", Head + $"       PROCEDURE DIVISION.\n           MOVE \"A\n      -    \"{Wide}B\" TO.\n           STOP RUN.\n");
        var (ok, lines) = Compile("scont.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("scont.cob(8,20): error COBOL5506"));
    }

    [Fact] // free form reads the whole line: the '.' is at position 18 after the two letters
    public void FreeForm_SupplementaryCharacters_NameTheirPosition()
    {
        Write("sfree.cob", $"IDENTIFICATION DIVISION.\nPROGRAM-ID. PB2983F.\nPROCEDURE DIVISION.\n    MOVE \"{Wide}B\" TO.\n    STOP RUN.\n");
        var (ok, lines) = Compile("sfree.cob", format: InitialReferenceFormat.Free);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("sfree.cob(4,18): error COBOL5506"));
    }

    [Fact] // a copybook's text is read by the same walker: ZZZ stands in position 24 of the copybook's line
    public void Copybook_SupplementaryCharacters_NameTheirPosition()
    {
        Write("sup.cpy", $"       01  {Wide} PIC X(2) ZZZ.\n");
        Write("scopy.cob", Head + "       COPY \"sup.cpy\".\n       PROCEDURE DIVISION.\n           STOP RUN.\n");
        var (ok, lines) = Compile("scopy.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("sup.cpy(1,24): error COBOL1941"));
    }

    /// <summary>A REPLACE replacement (§2023:7.2.4.4 GR2) and COPY ... REPLACING text (§2023:7.2.3.4 GR8) holding supplementary-plane letters stands
    /// whole at the word it replaces, whatever its units: the replacement ends in a second TO, which the parser rejects, and the word "X" stands at
    /// position 17 of its line.</summary>
    [Fact]
    public void ReplaceAndCopyReplacing_WrittenSupplementaryCharacters_StandAtTheReplacedWord()
    {
        Write("srep.cob", Head + $"       PROCEDURE DIVISION.\n       REPLACE ==X== BY =={Wide} TO TO==.\n           MOVE X.\n           STOP RUN.\n");
        var (ok, lines) = Compile("srep.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("srep.cob(8,17): error COBOL5506"));

        Write("srepl.cpy", "           MOVE X.\n");
        Write("srepl.cob", Head + $"       PROCEDURE DIVISION.\n       COPY \"srepl.cpy\" REPLACING ==X== BY =={Wide} TO TO==.\n           STOP RUN.\n");
        (ok, lines) = Compile("srepl.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("srepl.cpy(1,17): error COBOL5506"));
    }

    /// <summary>The indicator-column gates name column 7, and column 7 IS the physical column of the
    /// indicator on every line the gates fire on. A TAB written in positions 1-7 fills through position 8 (DOC-A.1-157), so
    /// the indicator area of such a line holds a space and the line is no continuation line (the hyphen after the tab
    /// stands in position 9, program text), and a supplementary-plane character in the sequence area is one position, so
    /// it does not move the indicator either (ISO §2023:6.3.1: "The indicator area is the 7th character position of a line").</summary>
    [Fact]
    public void FixedForm_IndicatorGates_NameColumn7_WhateverTheSequenceAreaHolds()
    {
        // six supplementary-plane characters in the sequence area; the hyphen indicator continues a NATIONAL literal (§2023:6.3.5 p5)
        string sequence = string.Concat(Enumerable.Repeat("\U0001D400", 6));
        Write("seq.cob", Head + $"       PROCEDURE DIVISION.\n           DISPLAY N\"A\n{sequence}-    \"B\".\n           STOP RUN.\n");
        var (ok, lines) = Compile("seq.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("seq.cob(8,7): error COBOL2685"));
        Assert.Contains(lines, d => d.ToString().Contains("seq.cob(8,7): warning COBOL0903"));   // the 2023 obsolescence gate, same column

        // a TAB-led hyphen is program text at position 9, not a continuation indicator: no continuation gate fires
        Write("tab.cob", Head + "       PROCEDURE DIVISION.\n           DISPLAY \"A\n\t-    \"B\".\n           STOP RUN.\n");
        (_, lines) = Compile("tab.cob", format: InitialReferenceFormat.Fixed);
        Assert.DoesNotContain(lines, d => d.Code == "COBOL0903" || d.Code == "COBOL2685" || d.Code == "COBOL2687");
    }

    [Fact] // a debugging line that is SOURCE (the unit says WITH DEBUGGING MODE) between the parts of a
    // continued literal is diagnosed where it is written, in a copybook too: the copybook is read by the same walker, and
    // the line is named by its own file and physical line, not by a resultant ordinal. The unit is COBOL-85, so COPY
    // names its library text by a WORD (a literal name is COBOL-2002: VCR row 7.44).
    public void SourceDebuggingLine_BetweenLiteralParts_InACopybook_IsDiagnosedAtItsOwnLine()
    {
        Write("DBG.CPY", "           MOVE \"" + new string('A', 55) + "\n      D    DISPLAY \"X\".\n      -    \"TAIL\" TO W.\n");
        string unit(string clause) =>
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB2490C.\n       ENVIRONMENT DIVISION.\n"
            + "       CONFIGURATION SECTION.\n       SOURCE-COMPUTER. IBM-PC" + clause + ".\n       DATA DIVISION.\n"
            + "       WORKING-STORAGE SECTION.\n       01 W PIC X(80).\n       PROCEDURE DIVISION.\n       MAIN-P.\n"
            + "           COPY DBG.\n           STOP RUN.\n";
        Write("dbgon.cob", unit(" WITH DEBUGGING MODE"));
        var (ok, lines) = Compile("dbgon.cob", edition: 85, format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("DBG.CPY(2,7): error COBOL3473"));
        Assert.DoesNotContain(lines, d => d.Code == "COBOL0900");
        // without the clause the same line is a comment (§2023:6.3.5 p7), the literal is joined and the program is accepted
        Write("dbgoff.cob", unit(""));
        (ok, lines) = Compile("dbgoff.cob", edition: 85, format: InitialReferenceFormat.Fixed);
        Assert.True(ok, string.Join("\n", lines));
        Assert.DoesNotContain(lines, d => d.Code == "COBOL3473");
    }

    [Fact] // a COPY / REPLACE / directive diagnostic names the column of what it is about, not column 1
    public void TextManipulationAndDirectiveDiagnostics_NameTheirColumn()
    {
        Write("t7.cob", Head
            + "           >>DEFINE\n"                           // line 6: the directive's indicator in column 12
            + "       PROCEDURE DIVISION.\n"
            + "           COPY \"no-such-member.cpy\".\n"       // line 8: the literal that names the text in column 17
            + "           REPLACE \"LIT\" BY ==X==.\n"          // line 9: the literal operand in column 20
            + "           STOP RUN.\n");
        var (ok, lines) = Compile("t7.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("t7.cob(6,12): error COBOL2651"));
        Assert.Contains(lines, d => d.ToString().Contains("t7.cob(8,17): error COBOL3620"));
        Assert.Contains(lines, d => d.ToString().Contains("t7.cob(9,20): error COBOL1641"));
        // >>SOURCE FORMAT is read by the reference-format stage, not the directive stage: a report about a word of the operand
        // stands at that word there too
        Write("s7.cob", Head + "           >>SOURCE FORMAT BOGUS\n       PROCEDURE DIVISION.\n           STOP RUN.\n");
        (ok, lines) = Compile("s7.cob", format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Contains(lines, d => d.ToString().Contains("s7.cob(6,28): error COBOL1911"));
    }

    [Fact] // a report about the library text of a COPY statement stands at the text-name, one about the REPLACING phrase at the phrase
    public void CopyDiagnostics_NameTheWordTheyAreAbout()
    {
        Write("PLAIN.cpy", "           CONTINUE.\n");
        Write("NESTS.cpy", "           COPY\n             PLAIN.\n");
        Write("LOOPS.cpy", "           COPY\n             LOOPS.\n");
        Write("REPLS.cpy", "           COPY PLAIN\n             REPLACING ==A== BY ==B==.\n");
        string head = Head + "       PROCEDURE DIVISION.\n       P1.\n";                 // the COPY statement begins line 8
        IEnumerable<string> Report(string statement, int edition)
        {
            Write("c.cob", head + statement + "           STOP RUN.\n");
            var (ok, lines) = Compile("c.cob", edition, format: InitialReferenceFormat.Fixed);
            Assert.False(ok);
            return [.. lines.Select(d => d.ToString())];
        }

        Assert.Contains(Report("           COPY\n             NOSUCH.\n", 2023), d => d.Contains("c.cob(9,14): error COBOL3620"));
        Assert.Contains(Report("           COPY\n             \"NOSUCH\" OF LIB.\n", 2002), d => d.Contains("c.cob(9,14): error COBOL3620"));
        Assert.Contains(Report("           COPY LOOPS.\n", 2023), d => d.Contains("LOOPS.cpy(2,14): error COBOL3621"));
        // §1985:XII.2.4 GR12: library text holds no COPY statement
        Assert.Contains(Report("           COPY\n             NESTS.\n", 85), d => d.Contains("c.cob(9,14): error COBOL0900"));
        // §2023:7.2.3.4 GR10, GR12: a REPLACING phrase and a nested COPY exclude each other
        Assert.Contains(Report("           COPY NESTS\n             REPLACING ==A== BY ==B==.\n", 2023), d => d.Contains("c.cob(9,14): error COBOL1640"));
        Assert.Contains(Report("           COPY REPLS.\n", 2023), d => d.Contains("REPLS.cpy(2,14): error COBOL1640"));
    }

    /// <summary>A text-name or library-name that is a reserved word (§1985:IV.4.2.2.1 SR1; §2002:8.3.1.1 SR1; §2023:8.3.2.4.1) is refused
    /// where the word is written, once per word: a COPY statement leaves its words out of the resultant text, so their place is the
    /// preprocessor's record of them. The statement begins on line 8.</summary>
    [Theory]
    [InlineData("           COPY MOVE.\n", "c.cob(8,17)")]
    [InlineData("           COPY\n             MOVE.\n", "c.cob(9,14)")]
    [InlineData("           COPY PLAIN OF ADD.\n", "c.cob(8,26)")]
    [InlineData("           COPY PLAIN\n             IN\n               ADD.\n", "c.cob(10,16)")]
    [InlineData("           COPY\n             MOVE. COPY MOVE.\n           COPY MOVE.\n", "c.cob(9,14)")]          // the second use of a word is not reported
    [InlineData("           COPY MOVE OF ADD.\n", "c.cob(8,17)", "c.cob(8,25)")]
    [InlineData("           COPY\n             PLAIN OF ADD. COPY MOVE.\n", "c.cob(9,23)", "c.cob(9,33)")]
    public void AReservedCopyName_IsReportedAtTheWord(string statement, params string[] places)
    {
        WriteReservedLibrary();
        Write("c.cob", Head + "       PROCEDURE DIVISION.\n       P1.\n" + statement + "           STOP RUN.\n");
        foreach (int edition in new[] { 85, 2002, 2014, 2023 })
        {
            // §1985:XII.2.3 SR1: a second library is available, so at COBOL-85 a text-name without its library is refused first
            if (edition == 85 && System.Text.RegularExpressions.Regex.IsMatch(statement, @"MOVE\.")) continue;
            AssertReservedAt("c.cob", edition, InitialReferenceFormat.Fixed, places);
        }
    }

    [Fact] // the word of a COPY statement written inside library text is a word of the library file
    public void AReservedCopyNameInsideLibraryText_NamesTheLibraryFile()
    {
        WriteReservedLibrary();
        Write("OUTER.cpy", "           CONTINUE.\n           COPY\n             MOVE.\n           COPY PLAIN OF\n             ADD.\n");
        Write("c.cob", Head + "       PROCEDURE DIVISION.\n       P1.\n           COPY OUTER.\n           STOP RUN.\n");
        AssertReservedAt("c.cob", 2023, InitialReferenceFormat.Fixed, "OUTER.cpy(3,14)", "OUTER.cpy(5,14)");
        AssertReservedAt("c.cob", 2002, InitialReferenceFormat.Fixed, "OUTER.cpy(3,14)", "OUTER.cpy(5,14)");
    }

    [Fact]
    public void AReservedCopyNameInFreeForm_IsReportedAtTheWord()
    {
        WriteReservedLibrary();
        Write("c.cob", "IDENTIFICATION DIVISION.\nPROGRAM-ID. PB9762.\nPROCEDURE DIVISION.\nP1.\n  COPY\n MOVE\n  . COPY PLAIN IN ADD.\n  STOP RUN.\n");
        AssertReservedAt("c.cob", 2023, InitialReferenceFormat.Free, "c.cob(6,2)", "c.cob(7,19)");
    }

    [Fact] // §1985:IV.4.2.2.1.1: one word is not both a text-name and a library-name; the second of the two is the one refused
    public void ATextNameThatIsTheLibraryName_IsReportedAtTheLibraryName()
    {
        Directory.CreateDirectory(Path.Combine(_dir, "PLAIN"));
        Write("PLAIN/PLAIN.cpy", "           CONTINUE.\n");
        Write("c.cob", Head + "       PROCEDURE DIVISION.\n       P1.\n           COPY PLAIN\n             OF PLAIN.\n           STOP RUN.\n");
        var (_, lines) = Compile("c.cob", 85, format: InitialReferenceFormat.Fixed);
        Assert.Contains("c.cob(9,17): error COBOL2692", Assert.Single(lines, d => d.ToString().Contains("COBOL2692")).ToString());
    }

    /// <summary>The library texts MOVE and PLAIN, and the library ADD that holds both.</summary>
    private void WriteReservedLibrary()
    {
        Directory.CreateDirectory(Path.Combine(_dir, "ADD"));
        foreach (string name in new[] { "MOVE.cpy", "PLAIN.cpy", "ADD/MOVE.cpy", "ADD/PLAIN.cpy" }) Write(name, "           CONTINUE.\n");
    }

    /// <summary>The COBOL0901 reports of <paramref name="file"/> at <paramref name="edition"/> stand at <paramref name="places"/>, and nowhere else.</summary>
    private void AssertReservedAt(string file, int edition, InitialReferenceFormat format, params string[] places)
    {
        var (ok, lines) = Compile(file, edition, format: format);
        Assert.False(ok);
        var reports = lines.Select(d => d.ToString()).Where(d => d.Contains("COBOL0901")).ToList();
        Assert.True(reports.Count == places.Length && places.All(p => reports.Any(r => r.Contains(p + ": error COBOL0901"))),
            $"at {edition} expected {string.Join(", ", places)}, got:\n{string.Join('\n', lines)}");
    }

    [Fact] // the parse-tree conformance arm: an edition gate names the construct's position
    public void EditionGate_NamesTheConstructLine()
    {
        Write("e.cob", Head + "       PROCEDURE DIVISION.\n       P1.\n           EXIT PARAGRAPH.\n           STOP RUN.\n");
        var (ok, lines) = Compile("e.cob", edition: 85);
        Assert.False(ok);
        AssertPositioned(lines, "e.cob", 8, "COBOL0900");
    }

    [Fact] // no bind-stage diagnostic lacks a position: with no construct positioned it is located at the start of the text
    public void ADiagnosticWithNoConstructPositioned_IsLocatedAtTheStartOfTheText()
    {
        var ed = new EditionContext(EditionInfo.Of(2023)) { SourceFile = "x.cob" };
        ed.Error("COBOL0000", "about the unit as a whole");
        ed.Warning("COBOL0903", "about the unit as a whole");
        Assert.All(ed.Records, r => Assert.NotNull(r.Location));
        Assert.Equal("x.cob(1,1): error COBOL0000: about the unit as a whole", ed.Diagnostics.Single());
        Assert.Equal("x.cob(1,1): warning COBOL0903: about the unit as a whole", ed.Warnings.Single());
        // ... and the refusal net reads that position as no construct's.
        Assert.ThrowsAny<Xunit.Sdk.XunitException>(() => EditionHarness.AssertEveryDiagnosticPositioned(ed.Records.Errors(), "x.cob"));
    }

    [Theory] // §2002:13.16.40.3 GR1: the PROPERTY clause makes the accessor; the source writes no SET, so no SET is reported
    [InlineData(85, true)]
    [InlineData(2002, false)]
    public void TheSetOfAnImplicitPropertyAccessor_DrawsNoGateOfASetStatement(int edition, bool classIsRefused)
    {
        Write("prop.cob", """
                   IDENTIFICATION DIVISION.
                   CLASS-ID. PROPC INHERITS FROM BASE.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS BASE.
                   IDENTIFICATION DIVISION.
                   OBJECT.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 HELD OBJECT REFERENCE BASE PROPERTY.
                   PROCEDURE DIVISION.
                   END OBJECT.
                   END CLASS PROPC.
            """);
        var (ok, lines) = Compile("prop.cob", edition, format: InitialReferenceFormat.Fixed);
        Assert.Equal(classIsRefused, !ok);
        if (classIsRefused) Assert.Contains(lines, d => d.Message.Contains("the PROPERTY data-description clause requires COBOL-2002"));
        Assert.DoesNotContain(lines, d => d.Message.Contains("SET TO object-reference"));
        EditionHarness.AssertEveryDiagnosticPositioned(lines, $"prop.cob at {edition}");
    }
}
