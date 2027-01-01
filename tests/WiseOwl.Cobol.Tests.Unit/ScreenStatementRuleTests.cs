// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The syntax rules of the screen statements and of the SPECIAL-NAMES clauses CURSOR and CRT STATUS
/// (docs/rearchitecture/DESIGN-screen-facility.md sections 2.7 to 2.12): each rule's refusal at 2002, 2014 and 2023 cites that
/// edition's own rule, and the legal form beside it binds to the node the lowering reads.
/// </summary>
public sealed class ScreenStatementRuleTests
{
    private const string Items = """
        01 WS-CURSOR PIC 9(6).
        01 WS-CRT PIC X(4).
        01 WS-NAME PIC X(10).
        01 WS-LINE PIC 9(3) VALUE 2.
        01 WS-COL PIC 9(3) VALUE 5.
        01 WS-SIGNED PIC S9(3) VALUE 2.
        01 WS-FRACTION PIC 9V9 VALUE 2.
        01 WS-TEXT PIC X(3) VALUE "002".
        """;

    private const string Screens = """
        01 S-MAIN.
           05 S-LABEL LINE 1 COLUMN 1 VALUE "Name:".
           05 S-NAME LINE 1 COLUMN 7 PIC X(10) USING WS-NAME.
        01 S-OUT.
           05 S-TITLE LINE 1 COLUMN 1 VALUE "Title".
           05 S-SHOWN LINE 2 COLUMN 1 PIC X(10) FROM WS-NAME.
        """;

    private static string Program(string procedure, string specialNames = "", string items = Items, string screens = Screens, string contained = "") => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCRT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            {specialNames}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        {items}
        SCREEN SECTION.
        {screens}
        PROCEDURE DIVISION.
        P1.
            {procedure}
            STOP RUN.
        {contained}
        END PROGRAM SCRT.
        """;

    public static TheoryData<int> Editions => [2002, 2014, 2023];

    /// <summary>Both clauses in the order the edition's general format prints them: CURSOR first in §2002:12.2.6.1, CRT STATUS
    /// first in §2014:12.3.6.1 and §2023:12.3.7.2.</summary>
    private static string BothClauses(int edition) =>
        edition == 2002 ? "CURSOR IS WS-CURSOR CRT STATUS IS WS-CRT" : "CRT STATUS IS WS-CRT CURSOR IS WS-CURSOR";

    private static string Clause(int edition, string y2002, string y2014, string y2023) => edition switch { 2002 => y2002, 2014 => y2014, _ => y2023 };

    // ── ACCEPT format 3 ──────────────────────────────────────────────────────────────────────────────────────

    [Theory, MemberData(nameof(Editions))]
    public void Accept_BindsToTheScreenNode_WithItsPositionPhrasesAndSpecialNames(int edition)
    {
        var (diagnostics, statements) = Bind(Program("""
            ACCEPT S-MAIN AT LINE WS-LINE COLUMN 5
                ON EXCEPTION DISPLAY "E"
                NOT ON EXCEPTION DISPLAY "N"
            END-ACCEPT
            """, BothClauses(edition)), edition);
        Assert.True(diagnostics.Count == 0, string.Join("\n", diagnostics));
        var accept = Assert.Single(statements.OfType<BoundAcceptScreen>());
        Assert.Equal("S-MAIN", accept.Item.Name);
        Assert.Same(accept.Record, accept.Item.Record);
        Assert.Equal("WS-LINE", Assert.IsType<BoundFieldOperand>(accept.Line).Place.Item.CobolName);
        Assert.Equal("5", Assert.IsType<BoundNumericLiteral>(accept.Column).Text);
        Assert.Single(accept.OnException!);
        Assert.Single(accept.NotOnException!);
        Assert.Equal("WS-CRT", accept.SpecialNames.CrtStatus!.Item.CobolName);
        Assert.Equal("WS-CURSOR", accept.SpecialNames.Cursor!.Item.CobolName);
    }

    [Theory, MemberData(nameof(Editions))]
    public void Accept_WithoutClausesOrPhrases_HoldsNone(int edition)
    {
        var (diagnostics, statements) = Bind(Program("ACCEPT S-NAME"), edition);
        Assert.Empty(diagnostics);
        var accept = Assert.Single(statements.OfType<BoundAcceptScreen>());
        Assert.Equal("S-NAME", accept.Item.Name);
        Assert.Null(accept.Line);
        Assert.Null(accept.Column);
        Assert.Null(accept.OnException);
        Assert.Null(accept.NotOnException);
        Assert.Null(accept.SpecialNames.CrtStatus);
        Assert.Null(accept.SpecialNames.Cursor);
    }

    /// <summary>"Screen-name-1 may reference a group item containing screen items with FROM or VALUE clauses only if the group also
    /// contains screen items with TO or USING clauses" (§2023:14.9.1.3 SR4).</summary>
    [Theory, MemberData(nameof(Editions))]
    public void Accept_OfAGroupWithOutputItemsOnly_IsRefused(int edition) =>
        AssertOne(Program("ACCEPT S-OUT"), edition, "COBOL9811",
            Clause(edition, "§2002:14.8.1.2 SR4", "§2014:14.9.1.2 SR4", "§2023:14.9.1.3 SR4"));

    /// <summary>"Identifier-3 and identifier-4 shall be unsigned integer data items" (§2023:14.9.1.3 SR5).</summary>
    [Theory]
    [InlineData(2002, "LINE WS-SIGNED")]
    [InlineData(2014, "LINE WS-SIGNED")]
    [InlineData(2023, "LINE WS-SIGNED")]
    [InlineData(2002, "COLUMN WS-FRACTION")]
    [InlineData(2014, "COLUMN WS-FRACTION")]
    [InlineData(2023, "COLUMN WS-FRACTION")]
    [InlineData(2002, "LINE 1 COL WS-TEXT")]
    [InlineData(2014, "LINE 1 COL WS-TEXT")]
    [InlineData(2023, "LINE 1 COL WS-TEXT")]
    public void Accept_PositionIdentifierThatIsNoUnsignedInteger_IsRefused(int edition, string phrase) =>
        AssertOne(Program($"ACCEPT S-MAIN AT {phrase}"), edition, "COBOL9812",
            Clause(edition, "§2002:14.8.1.2 SR5", "§2014:14.9.1.2 SR5", "§2023:14.9.1.3 SR5"));

    /// <summary>An integer of a general format is "unsigned and nonzero unless otherwise specified" (§2023:5.5 SR1): the rule of
    /// every integer-n, with its diagnostic, for the integer written and for the constant-name that stands for it
    /// (§2023:13.10.4 GR1).</summary>
    [Theory]
    [InlineData("ACCEPT S-MAIN AT LINE 0")]
    [InlineData("DISPLAY S-MAIN AT COLUMN 0")]
    [InlineData("ACCEPT S-MAIN AT LINE ZERO-K")]
    [InlineData("DISPLAY S-MAIN AT COLUMN ZERO-K")]
    public void PositionIntegerZero_IsRefused(string statement)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            AssertOne(Program(statement, items: Items + "\n01 ZERO-K CONSTANT AS 0."), edition, "COBOL2386",
                Clause(edition, "§2002:5.4", "§2014:5.5", "§2023:5.5"));
    }

    /// <summary>"constant-name-1 may be used anywhere that a format specifies a literal" (§2023:13.10.3 SR2): the integers of
    /// the AT phrase.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void APositionInteger_MayBeAConstantName(int edition)
    {
        string source = Program("ACCEPT S-MAIN AT LINE ROW-K COLUMN COL-K\n    DISPLAY S-OUT AT COLUMN COL-K LINE ROW-K",
            items: Items + "\n01 ROW-K CONSTANT AS 3.\n01 COL-K CONSTANT AS 12.");
        var (diagnostics, statements) = Bind(source, edition);
        Assert.True(diagnostics.Count == 0, string.Join("\n", diagnostics));
        var accept = Assert.Single(statements.OfType<BoundAcceptScreen>());
        Assert.Equal("3", Assert.IsType<BoundNumericLiteral>(accept.Line).Text);
        Assert.Equal("12", Assert.IsType<BoundNumericLiteral>(accept.Column).Text);
    }

    /// <summary>The identifier of a position phrase has any format of an identifier (§2023:8.4.3.1.3 SR1), and the item it references is an
    /// unsigned integer (§2023:14.9.1.3 SR5, §2023:14.9.11.3 SR3). Of the functions the integer form of ABS alone may stand there: a
    /// numeric function is no integer operand and no other integer function an unsigned one (§2023:8.4.3.2.3 SR11 and SR12). The
    /// result of a function of another type, a pointer and a reference-modified item, which is alphanumeric (§2023:8.4.3.3.4 GR6), are
    /// no integer items. <paramref name="cited"/> names the function's own rule in the three editions, or is empty.</summary>
    [Theory]
    [InlineData("FUNCTION ABS (WS-SIGNED)", true, "")]
    [InlineData("FUNCTION ABS (-3)", true, "")]
    [InlineData("WS-ROW (2)", true, "")]
    [InlineData("LINAGE-COUNTER", true, "")]
    [InlineData("FUNCTION ABS (WS-FRACTION)", false, "§2002:8.4.2.2.2 SR9|§2014:8.4.2.2.2 SR11|§2023:8.4.3.2.3 SR11")]
    [InlineData("FUNCTION SQRT (4)", false, "§2002:8.4.2.2.2 SR9|§2014:8.4.2.2.2 SR11|§2023:8.4.3.2.3 SR11")]
    [InlineData("FUNCTION INTEGER (3)", false, "§2002:8.4.2.2.2 SR10|§2014:8.4.2.2.2 SR12|§2023:8.4.3.2.3 SR12")]
    [InlineData("FUNCTION LENGTH (WS-NAME)", false, "§2002:8.4.2.2.2 SR10|§2014:8.4.2.2.2 SR12|§2023:8.4.3.2.3 SR12")]
    [InlineData("FUNCTION UPPER-CASE (WS-TEXT)", false, "")]
    [InlineData("ADDRESS OF WS-LINE", false, "")]
    [InlineData("WS-LINE (3:1)", false, "")]
    [InlineData("WS-ROWS", false, "")]
    public void APositionIdentifier_HasAnyFormat_AndReferencesAnUnsignedInteger(string identifier, bool legal, string cited)
    {
        foreach (int edition in Editions)
            foreach (string phrase in (string[])["LINE", "LINE NUMBER", "COLUMN", "COL NUMBER"])
                foreach (var (verb, code) in (ReadOnlySpan<(string, string)>)[("ACCEPT", "COBOL9812"), ("DISPLAY", "COBOL9813")])
                {
                    string source = Program($"{verb} S-MAIN AT {phrase} {identifier}", items: Items + "\n01 WS-ROWS. 05 WS-ROW PIC 9 OCCURS 3 TIMES.")
                        .Replace("DATA DIVISION.", "INPUT-OUTPUT SECTION.\nFILE-CONTROL. SELECT PRT ASSIGN TO \"P\".\nDATA DIVISION.\n"
                            + "FILE SECTION.\nFD PRT LINAGE IS 10 LINES.\n01 PRT-REC PIC X.", StringComparison.Ordinal);
                    if (!legal) AssertOne(source, edition, code, cited.Length == 0 ? "" : cited.Split('|')[edition switch { 2002 => 0, 2014 => 1, _ => 2 }]);
                    else Assert.Empty(Bind(source, edition).Diagnostics);
                }
    }

    /// <summary>The formats print no IS in the AT phrase (§2023:14.9.1.2 Format 3, §2023:14.9.11.2 Format 2).</summary>
    [Theory]
    [InlineData("ACCEPT S-MAIN AT LINE NUMBER IS 2")]
    [InlineData("ACCEPT S-MAIN COLUMN IS WS-COL")]
    [InlineData("DISPLAY S-MAIN AT LINE IS WS-LINE")]
    [InlineData("DISPLAY S-MAIN AT COL NUMBER IS 2")]
    public void APositionPhraseWithTheWordIs_IsRefused(string statement)
    {
        foreach (int edition in Editions)
        {
            string path = Path.Combine(Path.GetTempPath(), $"scrstmt_{Guid.NewGuid():N}.cob");
            File.WriteAllText(path, Program(statement));
            try
            {
                var diags = new DiagnosticBag();
                new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(edition) }).Parse(path, diags);
                Assert.Contains("COBOL5506: unexpected 'IS'", Assert.Single(diags.Diagnostics).ToString(), StringComparison.Ordinal);
            }
            finally { FileHarness.TryDelete(path); }
        }
    }

    [Theory, MemberData(nameof(Editions))]
    public void Accept_OfADataItemWithAPositionPhrase_IsTheVendorsStatement(int edition)
    {
        var (diagnostics, statements) = Bind(Program("ACCEPT WS-NAME AT LINE 1 COLUMN 1"), edition);
        Assert.Empty(diagnostics);
        var accept = Assert.Single(statements.OfType<BoundPositionedAccept>());
        Assert.Equal("WS-NAME", accept.Target.Item.CobolName);
        Assert.Equal("1", Assert.IsType<BoundNumericLiteral>(accept.Placing.Line).Text);
        Assert.Empty(statements.OfType<BoundAcceptScreen>());
    }

    [Theory, MemberData(nameof(Editions))]
    public void Accept_LinePhraseWrittenTwice_IsRefused(int edition) =>
        AssertOne(Program("ACCEPT S-MAIN AT LINE 1 LINE 2"), edition, "COBOL2269", Clause(edition, "§2002:5.1.5.3", "§2014:5.2.5.3", "§2023:5.2.6.4"));

    // ── DISPLAY format 2 ─────────────────────────────────────────────────────────────────────────────────────

    [Theory, MemberData(nameof(Editions))]
    public void Display_BindsToTheScreenNode(int edition)
    {
        var (diagnostics, statements) = Bind(Program("""
            DISPLAY S-OUT COLUMN WS-COL LINE 3
                ON EXCEPTION CONTINUE
            END-DISPLAY
            DISPLAY S-TITLE
            """), edition);
        Assert.Empty(diagnostics);
        var displays = statements.OfType<BoundDisplayScreen>().ToList();
        Assert.Equal(2, displays.Count);
        Assert.Equal("S-OUT", displays[0].Item.Name);
        Assert.Equal("3", Assert.IsType<BoundNumericLiteral>(displays[0].Line).Text);
        Assert.Equal("WS-COL", Assert.IsType<BoundFieldOperand>(displays[0].Column).Place.Item.CobolName);
        Assert.Single(displays[0].OnException!);
        Assert.Null(displays[0].NotOnException);
        Assert.Equal("S-TITLE", displays[1].Item.Name);
        Assert.Null(displays[1].Line);
    }

    /// <summary>"Identifier-2 and identifier-3 shall be unsigned integer data items" (§2023:14.9.11.3 SR3).</summary>
    [Theory]
    [InlineData(2002, "LINE WS-SIGNED")]
    [InlineData(2014, "LINE WS-SIGNED")]
    [InlineData(2023, "LINE WS-SIGNED")]
    [InlineData(2002, "COLUMN WS-FRACTION")]
    [InlineData(2014, "COLUMN WS-FRACTION")]
    [InlineData(2023, "COLUMN WS-FRACTION")]
    [InlineData(2002, "LINE 1 COL WS-TEXT")]
    [InlineData(2014, "LINE 1 COL WS-TEXT")]
    [InlineData(2023, "LINE 1 COL WS-TEXT")]
    public void Display_PositionIdentifierThatIsNoUnsignedInteger_IsRefused(int edition, string phrase) =>
        AssertOne(Program($"DISPLAY S-MAIN AT {phrase}"), edition, "COBOL9813",
            Clause(edition, "§2002:14.8.10.2 SR3", "§2014:14.9.10.2 SR3", "§2023:14.9.11.3 SR3"));

    [Theory, MemberData(nameof(Editions))]
    public void Display_OfADataItemWithAPositionPhrase_IsTheVendorsStatement(int edition)
    {
        var (diagnostics, statements) = Bind(Program("DISPLAY WS-NAME AT LINE 1 COLUMN 1"), edition);
        Assert.Empty(diagnostics);
        var operand = Assert.Single(Assert.Single(statements.OfType<BoundPositionedDisplay>()).Operands);
        Assert.Equal("WS-NAME", Assert.IsType<BoundFieldOperand>(operand.Operand).Place.Item.CobolName);
        Assert.Equal("1", Assert.IsType<BoundNumericLiteral>(operand.Placing.Column).Text);
        Assert.Empty(statements.OfType<BoundDisplayScreen>());
    }

    [Theory, MemberData(nameof(Editions))]
    public void Display_OfAScreenNameAndAnotherOperand_IsRefused(int edition) =>
        AssertOne(Program("DISPLAY S-MAIN WS-NAME"), edition, "COBOL2269",
            Clause(edition, "§2002:14.8.10.1 Format 2", "§2014:14.9.10.1 Format 2", "§2023:14.9.11.2 Format 2"));

    // ── SET format 6 ─────────────────────────────────────────────────────────────────────────────────────────

    [Theory, MemberData(nameof(Editions))]
    public void SetAttribute_HoldsEachAttributeWithItsSetting_InWrittenOrder(int edition)
    {
        var (diagnostics, statements) = Bind(Program("SET S-NAME ATTRIBUTE HIGHLIGHT UNDERLINE ON BLINK OFF"), edition);
        Assert.Empty(diagnostics);
        var set = Assert.Single(statements.OfType<BoundSetScreenAttribute>());
        Assert.Equal("S-NAME", set.Item.Name);
        Assert.Equal(
            [new(ScreenAttributes.Highlight, true), new(ScreenAttributes.Underline, true), new ScreenAttributeChange(ScreenAttributes.Blink, false)],
            set.Changes);
    }

    /// <summary>"Any particular screen-attribute shall not be specified more than once in a SET statement" (§2023:14.9.39.3 SR15).</summary>
    [Theory]
    [InlineData(2002, "BELL ON BELL OFF")]
    [InlineData(2014, "BELL ON BELL OFF")]
    [InlineData(2023, "BELL ON BELL OFF")]
    [InlineData(2002, "BLINK REVERSE-VIDEO BLINK ON")]
    [InlineData(2014, "BLINK REVERSE-VIDEO BLINK ON")]
    [InlineData(2023, "BLINK REVERSE-VIDEO BLINK ON")]
    public void SetAttribute_AttributeWrittenTwice_IsRefused(int edition, string attributes) =>
        AssertOne(Program($"SET S-NAME ATTRIBUTE {attributes}"), edition, "COBOL9814",
            Clause(edition, "§2002:14.8.35.2 SR15", "§2014:14.9.35.2 SR15", "§2023:14.9.39.3 SR15"));

    /// <summary>"HIGHLIGHT and LOWLIGHT shall not both be specified in the same SET statement" (§2023:14.9.39.3 SR16): in one phrase or
    /// in two, turned on or off, in either order, and once whatever else the statement names.</summary>
    [Theory]
    [InlineData(2002, "HIGHLIGHT LOWLIGHT ON")]
    [InlineData(2014, "HIGHLIGHT LOWLIGHT ON")]
    [InlineData(2023, "HIGHLIGHT LOWLIGHT ON")]
    [InlineData(2002, "LOWLIGHT ON HIGHLIGHT OFF")]
    [InlineData(2014, "LOWLIGHT ON HIGHLIGHT OFF")]
    [InlineData(2023, "LOWLIGHT ON HIGHLIGHT OFF")]
    [InlineData(2002, "HIGHLIGHT OFF BLINK ON LOWLIGHT OFF UNDERLINE ON")]
    [InlineData(2014, "HIGHLIGHT OFF BLINK ON LOWLIGHT OFF UNDERLINE ON")]
    [InlineData(2023, "HIGHLIGHT OFF BLINK ON LOWLIGHT OFF UNDERLINE ON")]
    public void SetAttribute_HighlightAndLowlightInOneStatement_IsRefused(int edition, string attributes) =>
        AssertOne(Program($"SET S-NAME ATTRIBUTE {attributes}"), edition, "COBOL9819",
            Clause(edition, "§2002:14.8.35.2 SR16", "§2014:14.9.35.2 SR16", "§2023:14.9.39.3 SR16"));

    /// <summary>The rule is of one statement: each of the two attributes may be named with any other, and by two statements.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void SetAttribute_HighlightAndLowlightInTwoStatements_IsAccepted(int edition)
    {
        var (diagnostics, statements) = Bind(Program("SET S-NAME ATTRIBUTE HIGHLIGHT BLINK ON\n    SET S-NAME ATTRIBUTE BLINK OFF LOWLIGHT ON"), edition);
        Assert.Empty(diagnostics);
        Assert.Equal(2, statements.OfType<BoundSetScreenAttribute>().Count());
    }

    [Theory, MemberData(nameof(Editions))]
    public void SetAttribute_OfADataItem_IsRefused(int edition) =>
        AssertOne(Program("SET WS-NAME ATTRIBUTE BELL ON"), edition, "COBOL9815",
            Clause(edition, "§2002:14.8.35.1 Format 6", "§2014:14.9.35.1 Format 6", "§2023:14.9.39.2 Format 6"));

    // ── SPECIAL-NAMES CURSOR and CRT STATUS ──────────────────────────────────────────────────────────────────

    /// <summary>Data-name-1 is "either an elementary unsigned integer of 6 digits described implicitly or explicitly as usage
    /// display, or an alphanumeric group item consisting of two elementary unsigned integers of 3 digits" (§2023:12.3.7.3 SR29).</summary>
    [Theory, MemberData(nameof(Editions))]
    public void Cursor_AGroupOfTwoThreeDigitIntegers_IsTheLocator(int edition)
    {
        var (diagnostics, statements) = Bind(Program("ACCEPT S-MAIN", "CURSOR IS WS-POSITION",
            Items + "\n01 WS-POSITION.\n   05 WS-POS-LINE PIC 9(3).\n   05 WS-POS-COLUMN PIC 999."), edition);
        Assert.Empty(diagnostics);
        Assert.Equal("WS-POSITION", Assert.Single(statements.OfType<BoundAcceptScreen>()).SpecialNames.Cursor!.Item.CobolName);
    }

    [Theory]
    [InlineData("01 WS-BAD PIC 9(5).")]
    [InlineData("01 WS-BAD PIC S9(6).")]
    [InlineData("01 WS-BAD PIC 9(6) USAGE BINARY.")]
    [InlineData("01 WS-BAD PIC X(6).")]
    [InlineData("01 WS-BAD.\n   05 WS-B1 PIC 9(3).\n   05 WS-B2 PIC 9(2).")]
    [InlineData("01 WS-BAD.\n   05 WS-B1 PIC 9(3).\n   05 WS-B2 PIC 9(3).\n   05 WS-B3 PIC 9(3).")]
    public void Cursor_ItemOfAnotherDescription_IsRefused(string description)
    {
        foreach (int edition in Editions)
            AssertOne(Program("CONTINUE", "CURSOR IS WS-BAD", Items + "\n" + description), edition, "COBOL9816",
                Clause(edition, "§2002:12.2.6.2 SR25", "§2014:12.3.6.2 SR29", "§2023:12.3.7.3 SR29"));
    }

    /// <summary>Data-name-2 is "an alphanumeric data item 4 characters in length" (§2023:12.3.7.3 SR30).</summary>
    [Theory]
    [InlineData("01 WS-BAD PIC X(3).")]
    [InlineData("01 WS-BAD PIC X(5).")]
    [InlineData("01 WS-BAD PIC 9(4).")]
    public void CrtStatus_ItemOfAnotherDescription_IsRefused(string description)
    {
        foreach (int edition in Editions)
            AssertOne(Program("CONTINUE", "CRT STATUS IS WS-BAD", Items + "\n" + description), edition, "COBOL9817",
                Clause(edition, "§2002:12.2.6.2 SR26", "§2014:12.3.6.2 SR30", "§2023:12.3.7.3 SR30"));
    }

    private const string Contained = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCRI.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 WS-INNER PIC X(4).
        SCREEN SECTION.
        01 S-INNER.
           05 S-INNER-FIELD LINE 1 COLUMN 1 PIC X(4) TO WS-INNER.
        PROCEDURE DIVISION.
            ACCEPT S-INNER.
        END PROGRAM SCRI.
        """;

    /// <summary>"In a program definition, data-name-1 and data-name-2 shall be described with the GLOBAL clause if the program
    /// definition contains one or more program definitions" (§2023:12.3.7.3 SR4).</summary>
    [Theory]
    [InlineData("CURSOR IS WS-CURSOR")]
    [InlineData("CRT STATUS IS WS-CRT")]
    public void SpecialNamesItem_NotGlobalInAProgramThatContainsAProgram_IsRefused(string clause)
    {
        foreach (int edition in Editions)
            AssertOne(Program("CONTINUE", clause, contained: "IDENTIFICATION DIVISION.\nPROGRAM-ID. SCRI.\nPROCEDURE DIVISION.\n    CONTINUE.\nEND PROGRAM SCRI."),
                edition, "COBOL9818", Clause(edition, "§2002:12.2.6.2 SR4", "§2014:12.3.6.2 SR4", "§2023:12.3.7.3 SR4"));
    }

    /// <summary>The clauses apply to a contained program (§2023:12.3.4 GR1), whose ACCEPT stores into the container's items.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void ContainedProgram_StoresThroughItsContainersItems(int edition)
    {
        string items = Items.Replace("01 WS-CURSOR PIC 9(6).", "01 WS-CURSOR PIC 9(6) GLOBAL.").Replace("01 WS-CRT PIC X(4).", "01 WS-CRT PIC X(4) GLOBAL.");
        var (diagnostics, statements) = Bind(Program("CONTINUE", BothClauses(edition), items, contained: Contained), edition);
        Assert.True(diagnostics.Count == 0, string.Join("\n", diagnostics.Select(d => d[..Math.Min(d.Length, 300)])));
        var accept = Assert.Single(statements.OfType<BoundAcceptScreen>());
        Assert.Equal("WS-CRT", accept.SpecialNames.CrtStatus!.Item.CobolName);
        Assert.Equal("WS-CURSOR", accept.SpecialNames.Cursor!.Item.CobolName);
    }

    private static string Class(string outerClause, string factoryClause, string factoryItem = "01 F-CRT PIC X(4).") => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. SCRC.
        {(outerClause.Length == 0 ? "" : $"ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nSPECIAL-NAMES.\n    {outerClause}.")}
        FACTORY.
        {(factoryClause.Length == 0 ? "" : $"ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nSPECIAL-NAMES.\n    {factoryClause}.")}
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        {factoryItem}
        01 WS-NAME PIC X(10).
        SCREEN SECTION.
        01 S-M.
           05 S-F LINE 1 COLUMN 1 PIC X(10) USING WS-NAME.
        PROCEDURE DIVISION.
        METHOD-ID. M1.
        PROCEDURE DIVISION.
            ACCEPT S-M.
        END METHOD M1.
        END FACTORY.
        END CLASS SCRC.
        """;

    /// <summary>"At the outer level of a source unit that defines a class, the CURSOR and CRT STATUS clauses shall not be
    /// specified" (§2023:12.3.7.3 SR1).</summary>
    [Theory]
    [InlineData("CURSOR IS F-CRT")]
    [InlineData("CRT STATUS IS F-CRT")]
    public void SpecialNamesClause_AtTheOuterLevelOfAClass_IsRefused(string clause)
    {
        foreach (int edition in Editions)
            AssertOne(Class(clause, ""), edition, "COBOL2644", Clause(edition, "§2002:12.2.6.2 SR1", "§2014:12.3.6.2 SR1", "§2023:12.3.7.3 SR1"));
    }

    /// <summary>"In a factory definition or instance definition, the only clauses that may be specified are the CURSOR and CRT
    /// STATUS clauses" (§2023:12.3.7.3 SR2): the clause names an item of the factory, and the rule of the item holds there.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void SpecialNamesClause_InAFactoryDefinition_NamesAnItemOfTheFactory(int edition)
    {
        var (diagnostics, statements) = Bind(Class("", "CRT STATUS IS F-CRT"), edition);
        Assert.Empty(diagnostics.Select(d => d[..Math.Min(d.Length, 300)]));
        var accept = Assert.Single(statements.OfType<BoundAcceptScreen>());   // the method's, of the factory's record
        Assert.Equal("F-CRT", accept.SpecialNames.CrtStatus!.Item.CobolName);
        Assert.Null(accept.SpecialNames.Cursor);
        AssertOne(Class("", "CRT STATUS IS F-CRT", "01 F-CRT PIC X(5)."), edition, "COBOL9817",
            Clause(edition, "§2002:12.2.6.2 SR26", "§2014:12.3.6.2 SR30", "§2023:12.3.7.3 SR30"));
    }

    /// <summary>An instance definition writes the clauses as a factory definition does (§2023:12.3.7.3 SR2), and the two
    /// definitions of one class name separate items.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void SpecialNamesClause_InAnInstanceDefinition_NamesAnItemOfTheInstance(int edition)
    {
        string source = Class("", "CRT STATUS IS F-CRT").Replace("END FACTORY.", """
            END FACTORY.
            OBJECT.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SPECIAL-NAMES.
                CURSOR IS O-CURSOR.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O-CURSOR PIC 9(6).
            01 O-NAME PIC X(10).
            SCREEN SECTION.
            01 S-O.
               05 S-OF LINE 1 COLUMN 1 PIC X(10) USING O-NAME.
            PROCEDURE DIVISION.
            METHOD-ID. M2.
            PROCEDURE DIVISION.
                ACCEPT S-O.
            END METHOD M2.
            END OBJECT.
            """);
        var (diagnostics, statements) = Bind(source, edition);
        Assert.Empty(diagnostics.Select(d => d[..Math.Min(d.Length, 300)]));
        var accepts = statements.OfType<BoundAcceptScreen>().ToList();
        var ofInstance = Assert.Single(accepts, a => a.Item.Name == "S-O");
        Assert.Equal("O-CURSOR", ofInstance.SpecialNames.Cursor!.Item.CobolName);
        Assert.Null(ofInstance.SpecialNames.CrtStatus);
        var ofFactory = Assert.Single(accepts, a => a.Item.Name == "S-M");
        Assert.Equal("F-CRT", ofFactory.SpecialNames.CrtStatus!.Item.CobolName);
        Assert.Null(ofFactory.SpecialNames.Cursor);
    }

    /// <summary>The exception-names of EC-SCREEN in a USE statement, a RAISING phrase and, in 2023, the WHEN phrase of an
    /// exception-checking PERFORM.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void EcScreenNames_ResolveInUseRaisingAndPerformWhen(int edition)
    {
        string perform = edition < 2023 ? "DISPLAY S-MAIN" : """
            PERFORM
                DISPLAY S-MAIN
            WHEN EC-SCREEN-FIELD-OVERLAP
                CONTINUE
            END-PERFORM
            """;
        string source = Program($"{perform}\n    GOBACK RAISING EXCEPTION EC-SCREEN-ITEM-TRUNCATED.")
            .Replace("PROCEDURE DIVISION.\nP1.", "PROCEDURE DIVISION.\nDECLARATIVES.\nD1 SECTION.\n    USE AFTER EXCEPTION CONDITION EC-SCREEN.\nD1-P.\n    CONTINUE.\nEND DECLARATIVES.\nM1 SECTION.\nP1.")
            .Replace("    STOP RUN.\n", "");
        Assert.Empty(Bind(source, edition).Diagnostics.Select(d => d[..Math.Min(d.Length, 300)]));
    }

    // ── EC-SCREEN names and OPTIONS INITIALIZE SCREEN ────────────────────────────────────────────────────────

    [Theory, MemberData(nameof(Editions))]
    public void EcScreenNames_ResolveInRaiseAndTurn(int edition)
    {
        string source = ">>TURN EC-SCREEN CHECKING ON\n" + Program("""
            DISPLAY S-MAIN
            RAISE EXCEPTION EC-SCREEN-LINE-NUMBER
            """);
        Assert.Empty(Bind(source, edition).Diagnostics);
    }

    [Fact]
    public void OptionsInitializeScreen_IsAcceptedAt2023()
    {
        string source = Program("DISPLAY S-MAIN").Replace("ENVIRONMENT DIVISION.", "OPTIONS.\n    INITIALIZE SCREEN SECTION TO SPACES.\nENVIRONMENT DIVISION.");
        Assert.Empty(Bind(source, 2023).Diagnostics);
    }

    // ── COBOL-85 has no screen statement: the gate of each format is its one report ─────────────────────────

    [Theory]
    [InlineData("ACCEPT S-MAIN AT LINE 1", "the screen format of ACCEPT")]
    [InlineData("DISPLAY S-MAIN", "the screen format of DISPLAY")]
    [InlineData("SET S-NAME ATTRIBUTE BELL ON", "SET screen-name ATTRIBUTE")]
    [InlineData("ACCEPT S-OUT", "the screen format of ACCEPT")]
    [InlineData("SET S-NAME ATTRIBUTE BELL ON BELL OFF", "SET screen-name ATTRIBUTE")]
    public void At85_TheStatementIsRefusedByTheGateOfItsFormat(string statement, string construct)
    {
        var (diagnostics, statements) = Bind(Program(statement), 85);
        Assert.Contains(diagnostics, d => d.Contains("COBOL0900", StringComparison.Ordinal) && d.Contains(construct, StringComparison.Ordinal));
        Assert.DoesNotContain(diagnostics, d => d.Contains("COBOL98", StringComparison.Ordinal));
        Assert.DoesNotContain(statements, s => s is BoundAcceptScreen or BoundDisplayScreen or BoundSetScreenAttribute);
    }

    /// <summary>ANSI X3.23-1985 has no screen format of ACCEPT, DISPLAY or SET: the switch changes nothing there.</summary>
    [Theory]
    [InlineData("ACCEPT S-MAIN AT LINE 1")]
    [InlineData("DISPLAY S-MAIN")]
    [InlineData("SET S-NAME ATTRIBUTE BELL ON")]
    public void At1985_TheStatementIsRefused_WithTheSwitchOnAsWithItOff(string statement)
    {
        var on = Bind(Program(statement), 85);
        var off = Bind(Program(statement), 85);
        Assert.NotEmpty(off.Diagnostics);
        Assert.True(off.Diagnostics.SequenceEqual(on.Diagnostics), "on:\n" + string.Join("\n", on.Diagnostics.Select(d => d[..Math.Min(d.Length, 200)]))
            + "\noff:\n" + string.Join("\n", off.Diagnostics.Select(d => d[..Math.Min(d.Length, 200)])));
    }

    /// <summary>The suite's refusals of these rules (conformance-suite, <c>scr-sr-*</c>), with the switch on: one diagnostic, the
    /// rule's own, at each edition the case is refused at.</summary>
    [Theory]
    [InlineData("scr-sr-accept-group-of-value-items", "COBOL9811")]
    [InlineData("scr-sr-accept-at-column-signed", "COBOL9812")]
    [InlineData("scr-sr-display-at-column-signed", "COBOL9813")]
    [InlineData("scr-sr-integer-function-as-a-line-number", "COBOL9813")]
    [InlineData("scr-sr-numeric-function-as-a-column-number", "COBOL9813")]
    [InlineData("scr-sr-signed-method-result-as-a-line-number", "COBOL9813")]
    [InlineData("2002-SR-14_8_35_2-16-2", "COBOL9819")]
    [InlineData("scr-sr-cursor-of-7-digits", "COBOL9816")]
    [InlineData("scr-sr-cursor-usage-binary", "COBOL9816")]
    [InlineData("scr-sr-cursor-group-of-2-and-4-digits", "COBOL9816")]
    [InlineData("scr-sr-cursor-group-of-three-integers", "COBOL9816")]
    [InlineData("scr-sr-cursor-group-with-a-signed-integer", "COBOL9816")]
    [InlineData("scr-sr-cursor-in-the-linkage-section", "COBOL9816")]
    [InlineData("scr-sr-crt-status-of-5-characters", "COBOL9817")]
    [InlineData("scr-sr-crt-status-in-the-linkage-section", "COBOL9817")]
    public void SuiteRefusal_GetsTheRulesOneDiagnostic(string id, string code)
    {
        string text = File.ReadAllText(TestRepo.SuiteCase(id));
        foreach (int edition in Editions)
        {
            var diagnostics = Bind(text, edition, format: TestSourceFormat.OfSuiteCase(text)).Diagnostics;
            Assert.True(diagnostics.Count == 1 && diagnostics[0].Contains($" {code}:", StringComparison.Ordinal),
                $"{id} at {edition}:\n{string.Join("\n", diagnostics.Select(d => d[..Math.Min(d.Length, 260)]))}");
        }
    }

    // ── helpers ──────────────────────────────────────────────────────────────────────────────────────────────

    private static void AssertOne(string source, int edition, string code, string cited)
    {
        var (diagnostics, _) = Bind(source, edition);
        Assert.True(diagnostics.Count == 1, $"expected one diagnostic at {edition}, got:\n{string.Join("\n", diagnostics.Select(d => d[..Math.Min(d.Length, 300)]))}");
        Assert.Contains($" {code}:", diagnostics[0], StringComparison.Ordinal);
        Assert.Contains(cited, diagnostics[0], StringComparison.Ordinal);
    }

    private static (IReadOnlyList<string> Diagnostics, IReadOnlyList<BoundStatement> Statements) Bind(string source, int edition,
        InitialReferenceFormat format = TestSourceFormat.Inline)
    {
        string path = Path.Combine(Path.GetTempPath(), $"scrstmt_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var parsed = new FrontendDriver(new FrontendOptions { InitialFormat = format, Edition = EditionInfo.Of(edition) }).Parse(path, diags);
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var context = new EditionContext(EditionInfo.Of(edition));
            var bound = new CompilationGroupBinder().Bind(parsed.Tree!, context, parsed.Directives);
            List<BoundStatement> statements = [];
            var programs = bound.Units.Select(u => u.Bound).Concat(bound.ClassUnits.SelectMany(c => new[] { c.Bound, c.FactoryBound }));
            foreach (var statement in programs.SelectMany(p => p.Paragraphs).SelectMany(p => p.Statements)) Flatten(statement, statements);
            return ([.. context.Diagnostics.Select(d => d.ToString())], statements);
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static void Flatten(BoundStatement statement, List<BoundStatement> into)
    {
        into.Add(statement);
        foreach (var child in statement.StatementChildren()) Flatten(child, into);
    }
}
