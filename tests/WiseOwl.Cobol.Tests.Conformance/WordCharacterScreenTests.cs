// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Xunit;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⭐ THE CHARACTER HALF OF ISO §2023:8.3.2.1 IS ASKED OF THE LEXER'S WORDS, NOT OF THE PARSE TREE.
/// <c>WordCharacterScreen</c> walks the token stream, so a word the grammar cannot place still draws the diagnostic that
/// names its character; the refused-program goldens <c>pb3845-*</c> pin the code at each edition, and this class holds
/// the facts a golden cannot: the screen does not read a comment-entry's text as words, a distinct word is reported once,
/// and <c>--permissive</c> keeps the removed-construct warning next to the parse error.
/// </summary>
public sealed class WordCharacterScreenTests
{
    private const string Euro = "€";
    private const string Katakana = "・";

    /// <summary>The tail that makes a statement fail to parse with a syntax error: a MOVE with no sending operand, whose TO
    /// stands where the operand is due (<see cref="ParseError"/>). Not <c>MOVE MOVE</c>: a reserved verb
    /// written as an operand is the named §2023:8.3.2.1 SR1 refusal (COBOL0901), after which the word is read as a
    /// user-defined word and the parse goes on. Every fixture here spells its unparseable statement with this one
    /// constant, so the tail cannot drift between them.</summary>
    private const string NoSender = "MOVE TO";

    /// <summary>The code of the syntax error <see cref="NoSender"/> draws: the reserved TO where the sending operand of the
    /// MOVE is due (ISO §2023:14.9.25.2), which names the operand where it was once the bare COBOL0001.</summary>
    private const string ParseError = "COBOL5506";

    /// <summary>A program that DISPLAYs <paramref name="uses"/>: unless <paramref name="parses"/>, followed by
    /// <see cref="NoSender"/>, so the statement does not parse and nothing reaches a bound tree.</summary>
    private static string Program(string name, string uses, bool parses = false) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB3845T.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 {name} PIC X VALUE "M".
        PROCEDURE DIVISION.
        MAIN-P.
            DISPLAY {uses}{(parses ? "" : " " + NoSender)}.
            STOP RUN.
        """;

    /// <summary>A hyphen that ends a word is refused once, whatever stands before the word: the sign of a VALUE literal, a
    /// binary operator or a unary one, each of which the tree reads as an operator and so as no character of the word. The
    /// parse dies at the token after the hyphen and leaves the report to the screen, so a word the screen missed would be a
    /// refusal that says nothing.</summary>
    [Theory]
    [InlineData("VALUE -5-", "DISPLAY S")]
    [InlineData("VALUE +5-", "DISPLAY S")]
    [InlineData("VALUE - 5-", "DISPLAY S")]
    [InlineData("VALUE 1", "MOVE -5- TO S")]
    [InlineData("VALUE 1", "COMPUTE S = -5-")]
    [InlineData("VALUE 1", "COMPUTE S = S - S-")]
    [InlineData("VALUE 1", "COMPUTE S = 5-3-")]
    [InlineData("VALUE 1", "IF S = -5- DISPLAY S")]
    [InlineData("VALUE 1", "IF S- = 5 DISPLAY S")]
    [InlineData("VALUE 1", "IF S NOT = 5 * S- DISPLAY S")]
    [InlineData("VALUE 1", "IF S > S- AND S = 1 DISPLAY S")]
    [InlineData("VALUE 1", "IF S = S- OR 2 DISPLAY S")]
    [InlineData("VALUE 1", "IF (S = S-) DISPLAY S")]
    [InlineData("VALUE 1", "IF S- NUMERIC DISPLAY S")]
    [InlineData("VALUE 1", "IF S = S- CONTINUE END-IF")]
    [InlineData("VALUE 1", "EVALUATE S- WHEN 1 DISPLAY S END-EVALUATE")]
    [InlineData("VALUE 1", "EVALUATE S WHEN S- DISPLAY S END-EVALUATE")]
    [InlineData("VALUE 1", "EVALUATE S WHEN 1 THRU S- DISPLAY S END-EVALUATE")]
    [InlineData("VALUE 1", "EVALUATE TRUE WHEN S = S- DISPLAY S END-EVALUATE")]
    [InlineData("VALUE 1", "PERFORM UNTIL S = -5- DISPLAY S END-PERFORM")]
    [InlineData("VALUE 1", "PERFORM VARYING S FROM S- BY 1 UNTIL S > 1 DISPLAY S END-PERFORM")]
    [InlineData("VALUE 1", "PERFORM S- TIMES DISPLAY S END-PERFORM")]
    [InlineData("VALUE 1", "COMPUTE S = 5 ** S-")]
    [InlineData("VALUE 1", "COMPUTE S = 5 / S-")]
    [InlineData("VALUE 1", "DISPLAY S(S-)")]
    [InlineData("VALUE 1", "DISPLAY S(1:S-)")]
    [InlineData("VALUE 1", "IF S(S + S-) = 1 DISPLAY S")]
    [InlineData("VALUE 1", "ADD S- TO S")]
    public void AWordThatEndsInAHyphen_IsRefusedOnce_AfterAnOperatorToo(string value, string statement)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB9458T.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 S PIC S9 {value}.
            PROCEDURE DIVISION.
            MAIN-P.
                {statement}.
                STOP RUN.
            """;
        foreach (int edition in new[] { 85, 2002, 2014, 2023 })
        {
            var (ok, errors, _) = EditionHarness.CompileFull(source, edition);
            Assert.False(ok);
            Assert.Equal("COBOL2773", Assert.Single(errors).Code);
        }
    }

    /// <summary>The same word as a function argument, and the hyphen that is an operator, from COBOL-2002 on (§2002:8.4.2.2, function-identifier).</summary>
    [Theory]
    [InlineData("DISPLAY FUNCTION ABS(-5-)", "COBOL2773")]
    [InlineData("DISPLAY FUNCTION MAX(S S-)", "COBOL2773")]
    [InlineData("IF FUNCTION ABS(S-) = 1 DISPLAY S", "COBOL2773")]
    // With an operand after it the hyphen is the operator, which lacks the space before it (§2023:8.7.1), in an argument and elsewhere.
    [InlineData("DISPLAY FUNCTION MAX(S- S)", "COBOL2993")]
    [InlineData("IF S = S- 5 DISPLAY S", "COBOL2993")]
    [InlineData("COMPUTE S = S- 5", "COBOL2993")]
    public void AHyphenAfterAWord_IsTheWordsLastCharacter_UnlessAnOperandFollows(string statement, string code)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB9458U.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 S PIC S9 VALUE 1.
            PROCEDURE DIVISION.
            MAIN-P.
                {statement}.
                STOP RUN.
            """;
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            var (ok, errors, _) = EditionHarness.CompileFull(source, EditionHarness.Strict(edition));
            Assert.False(ok);
            Assert.Equal(code, Assert.Single(errors).Code);
        }
    }

    /// <summary>§2023:8.3.2.1 governs a COBOL WORD; the text of a comment-entry is not one. <c>AUTHOR. JOSÉ € MY_NAME</c> is
    /// legal COBOL-85 (the paragraph itself is deleted by 2002, which the construct gate for it says).</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ACommentEntry_IsNotWords(int edition)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB3845C.
            AUTHOR. JOS{"É"} {Euro} MY_NAME{Katakana}.
            PROCEDURE DIVISION.
            MAIN-P.
                STOP RUN.
            """;
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition);
        string all = string.Join('\n', errors.Concat(warnings));
        Assert.DoesNotContain("COBOL2773", all);
        Assert.DoesNotContain("extended letter", all);
        Assert.DoesNotContain("underscore", all);
        if (edition == 85)
            Assert.True(ok, all);
    }

    /// <summary>The COBOL-85 gate for a surviving <c>*&gt;</c> reports after the lex and parse, yet its error is
    /// one the binder will not run beside, so the screen above runs for the compilation like for any prior error: the
    /// underscore of <c>W_A</c> (§2023:8.3.2.1) is named beside the floating comment's COBOL0900.</summary>
    [Fact]
    public void ASurvivingFloatingComment_DoesNotHideTheScreen()
    {
        // fixed form, stated: sequence numbers in columns 1-6
        string source = string.Join(Environment.NewLine,
            "000100 IDENTIFICATION DIVISION.", "000200 PROGRAM-ID. PB5588S.", "000300 DATA DIVISION.",
            "000400 WORKING-STORAGE SECTION.", "000500 01  W_A PIC 9 VALUE 1.", "000600 PROCEDURE DIVISION.",
            "000700 MAIN-P.", "000800     DISPLAY W_A *> floating", "000900     STOP RUN.") + Environment.NewLine;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 85, format: InitialReferenceFormat.Fixed);
        Assert.False(ok);
        Assert.Equal(2, errors.Count(e => e.Code == "COBOL0900"));
        Assert.Contains(errors, e => e.Message.Contains("underscore"));
    }

    /// <summary>One diagnostic per distinct word, however often the program spells it (the length ceiling's posture).</summary>
    [Fact]
    public void ADistinctWord_IsReportedOnce()
    {
        string word = "X" + Euro;
        var (ok, errors, _) = EditionHarness.CompileFull(Program(word, word + " " + word + " " + word.ToLowerInvariant()), 2023);
        Assert.False(ok);
        Assert.Single(errors, e => e.Code == "COBOL2773");
        Assert.Contains(errors, e => e.ToString().Contains(ParseError));
    }

    /// <summary>Annex E.2 item 4 makes U+30FB a removed construct at 2023: <c>--permissive</c> keeps the warning beside the
    /// parse error, strict reports it as an error.</summary>
    [Fact]
    public void ARemovedCharacter_IsAWarningUnderPermissive_AndAnErrorOtherwise()
    {
        string word = "ABC" + Katakana;
        var (_, strict, _) = EditionHarness.CompileFull(Program(word, word), 2023);
        Assert.Contains(strict, e => e.Code == "COBOL0902");

        var (okPermissive, errors, warnings) = EditionHarness.CompileFull(Program(word, word), 2023, permissive: true);
        Assert.False(okPermissive);
        Assert.Contains(warnings, w => w.Code == "COBOL0902");
        Assert.DoesNotContain(errors, e => e.Code == "COBOL0902");
        Assert.Contains(errors, e => e.ToString().Contains(ParseError));
    }

    /// <summary>A source that PARSES keeps its bind-time diagnostics beside the word-character one (the binder driver screens
    /// the tree's words through the compiler's channel, so the report does not stop the compile before the binder).</summary>
    [Fact]
    public void AParsedSource_KeepsItsBindErrorsBesideTheWordCharacterError()
    {
        string word = "X" + Euro;
        var (ok, errors, _) = EditionHarness.CompileFull(Program(word, word + " NOWHERE-DEFINED", parses: true), 2023);
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL2773");
        Assert.Contains(errors, e => e.Message.Contains("NOWHERE-DEFINED"));
        Assert.DoesNotContain(errors, e => e.ToString().Contains(ParseError));
    }

    /// <summary>A word that no grammar rule uses as a name (a phrase word of a statement) is still a word of the program.</summary>
    [Fact]
    public void AWordInAnyPosition_IsScreened()
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB3845P.
            PROCEDURE DIVISION.
                DISPLAY "X" UPON OUT{Euro} {NoSender}.
                STOP RUN.
            """;
        var (_, errors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.Contains(errors, e => e.Code == "COBOL2773" && e.Message.Contains("U+20AC"));
    }

    /// <summary>The comment-entry exclusion on a FAILED parse is the screen's own (the token walk, then the partial tree names
    /// the entries): <c>AUTHOR. JOSE_X.</c> is legal '85 comment text beside the parse error that stops the compile.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    public void ACommentEntry_IsNotWords_OnAFailedParse(int edition)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB3845F.
            AUTHOR. JOSE_X {Euro}.
            PROCEDURE DIVISION.
                DISPLAY "A" {NoSender}.
                STOP RUN.
            """;
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition);
        string all = string.Join('\n', errors.Concat(warnings));
        Assert.False(ok);
        Assert.Contains(ParseError, all);
        Assert.DoesNotContain("COBOL2773", all);
        Assert.DoesNotContain("COBOL0900", all);
        Assert.DoesNotContain("underscore", all);
    }

    /// <summary>A fixed-form debugging line without WITH DEBUGGING MODE is a COMMENT (the rewriter moves its tokens to the
    /// ABSENT_DEBUG_LINE channel), so its words are not the program's: with an unrelated parse error below
    /// it, the failed-parse screen names no character of the comment line, at the edition that gates the underscore and at the
    /// one that gates the euro sign.</summary>
    [Theory]
    [InlineData(85, "MY_VAR")]
    [InlineData(2023, "OUT€")]
    public void ADebuggingLineThatIsAComment_IsNotWords_OnAFailedParse(int edition, string word)
    {
        string source = string.Join('\n',
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. PB3845D.",
            "       PROCEDURE DIVISION.",
            "      D    DISPLAY " + word + ".",
            "           DISPLAY \"A\" " + NoSender + ".",
            "           STOP RUN.",
            "");
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, format: InitialReferenceFormat.Fixed);
        string all = string.Join('\n', errors.Concat(warnings));
        Assert.False(ok);
        Assert.Contains(ParseError, all);
        Assert.DoesNotContain("COBOL2773", all);
        Assert.DoesNotContain("COBOL0900", all);
    }

    /// <summary>ISO §2023:8.1.3.2 GR4 makes the extended letters Annex B's characters; a character that NO edition's Annex B holds
    /// (U+00A0, the euro sign) is no extended letter, so at COBOL-85 it is the word-character error COBOL2773 naming it, not
    /// the 2002 introduction gate COBOL0900. Both word sources run the one body, so a failed parse (the
    /// lexer's stream) and a parsed source (the tree's words) answer alike; an Annex B letter at 85 stays the gate
    /// (golden <c>pb3845-extended-letter-unparseable-85</c>).</summary>
    [Theory]
    [InlineData(" ", "U+00A0", false)]
    [InlineData(" ", "U+00A0", true)]
    [InlineData(Euro, "U+20AC", false)]
    [InlineData(Euro, "U+20AC", true)]
    public void ACharacterInNoAnnexB_IsTheWordCharacterError_NotTheExtendedLetterGate_At85(string character, string named, bool parses)
    {
        string word = "PREIS" + character;
        string source = Program(word, word, parses);
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, 85);
        string all = string.Join('\n', errors.Concat(warnings));
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL2773" && e.ToString().Contains(named));
        // The gate's own detail text; COBOL2773's message names "the extended letters of Annex B" as what the word may hold.
        Assert.DoesNotContain("COBOL0900", all);
        Assert.DoesNotContain("the extended letter in the COBOL word", all);
        Assert.Equal(!parses, all.Contains(ParseError));
    }

    /// <summary>The 2002 gate is decided per CHARACTER: <c>CAFÉ€</c> holds an extended letter (É, Annex B) AND a
    /// character no edition's Annex B holds (€). At COBOL-85 the word draws both the introduction gate COBOL0900 (for the É) and
    /// the word-character error COBOL2773 (for the €); from 2002 the gate does not apply, so only COBOL2773 remains. Both word
    /// sources (a failed parse's token stream and a parsed source's tree) answer alike.</summary>
    [Theory]
    [InlineData(85, false)]
    [InlineData(85, true)]
    [InlineData(2002, false)]
    [InlineData(2002, true)]
    [InlineData(2014, true)]
    [InlineData(2023, true)]
    public void AnExtendedLetterBesideACharacterInNoAnnexB_IsGatedAt85AndRefusedAtEveryTarget(int edition, bool parses)
    {
        string word = "CAFÉ" + Euro;
        string source = Program(word, word, parses);
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition);
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL2773" && e.Message.Contains("U+20AC"));
        string all = string.Join('\n', errors.Concat(warnings));
        Assert.Equal(edition == 85, all.Contains("COBOL0900"));
        if (edition == 85) Assert.Contains(errors, e => e.Code == "COBOL0900" && e.ToString().Contains(word));
    }

    /// <summary>A CAUSE READS BEFORE ITS EFFECT: the word the screen names is why the parser died at the NEXT
    /// token, so COBOL2773 precedes the COBOL0001 it explains although the screen needs the failed parse and reports last. Placement
    /// is by source position among the parse's own reports: a parse error that sits BEFORE the word (unrelated to it) stays before,
    /// one after it stays after, and the report order is the same at every edition.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TheWordCharacterCause_ReadsBeforeTheParseErrorItExplains(int edition)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4131A.
            PROCEDURE DIVISION.
                DISPLAY "A" {NoSender}.
                DISPLAY X{Euro} {NoSender}.
                DISPLAY "B" {NoSender}.
                STOP RUN.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, edition);
        Assert.False(ok);
        var codes = errors.Select(e => e.Code == "COBOL2773" ? "COBOL2773" : e.ToString().Contains(ParseError) ? ParseError : "other").ToList();
        Assert.Equal([ParseError, "COBOL2773", ParseError, ParseError], codes);
        Assert.Contains("(4,", errors[0].ToString());
        Assert.Contains("(5,", errors[1].ToString());
        Assert.Contains("(5,", errors[2].ToString());
        Assert.Contains("(6,", errors[3].ToString());
    }

    /// <summary>The same placement when the word is the whole line, as in golden <c>pb3845-nbsp-word-unparseable</c> (the parse
    /// dies on the NEXT line's first token): the word's line reads first.</summary>
    [Fact]
    public void TheWordCharacterCause_OnItsOwnLine_ReadsBeforeTheParseErrorOfTheNextLine()
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4131B.
            PROCEDURE DIVISION.
            {" "}
                STOP RUN.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.False(ok);
        int cause = errors.ToList().FindIndex(e => e.Code == "COBOL2773");
        int effect = errors.ToList().FindIndex(e => e.Code == "COBOL0001");
        Assert.True(cause >= 0 && effect >= 0, string.Join('\n', errors));
        Assert.True(cause < effect, string.Join('\n', errors));
    }

    /// <summary>Two diagnoses of ONE word at ONE position read in the order the screen makes them, whichever arm reports them:
    /// <c>CAFÉ€</c> at COBOL-85 draws the introduction gate for É (COBOL0900) and then the word-character
    /// error for € (COBOL2773), both at the word's position. The frontend arm (a failed parse's token stream) must not print
    /// them reversed by inserting the second cause ahead of the first; the binder arm (a parsed source's tree) reports them in order.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void TwoCausesAtOnePosition_ReadInTheOrderTheScreenMakesThem_OnBothArms(bool parses)
    {
        string word = "CAFÉ" + Euro;
        string source = Program(word, word, parses);
        var (ok, errors, _) = EditionHarness.CompileFull(source, 85);
        Assert.False(ok);
        var codes = errors
            .Select(e => e.Code == "COBOL0900" ? "COBOL0900" : e.Code == "COBOL2773" ? "COBOL2773" : e.ToString().Contains(ParseError) ? ParseError : "other")
            .ToList();
        Assert.Equal(parses ? ["COBOL0900", "COBOL2773"] : ["COBOL0900", "COBOL2773", ParseError], codes);
    }

    /// <summary>The cross-file arm of the placement: a parse error INSIDE a COPY member is never compared with
    /// the cause, whose position is in the program file, even when the member's line number would sort after the cause's. The
    /// cause reads before the next effect of ITS OWN file and after the member's error. The member's error is at line 9, the
    /// cause at line 6, so comparing across files would have put the cause before the member's error.</summary>
    [Fact]
    public void TheCause_IsNotComparedWithAnEffectInACopyMember()
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4200C.
            PROCEDURE DIVISION.
                DISPLAY "A" {NoSender}.
                COPY BADMEMBER.
                DISPLAY X{Euro} {NoSender}.
                STOP RUN.
            """;
        string member = "\n\n\n\n\n\n\n\n    DISPLAY \"C\" " + NoSender + ".\n";
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023,
            copybooks: new Dictionary<string, string> { ["BADMEMBER.cpy"] = member });
        Assert.False(ok);
        Assert.Equal(4, errors.Count);
        Assert.Contains("prog.cob(4,", errors[0].ToString());
        Assert.Contains(ParseError, errors[0].ToString());
        Assert.Contains("BADMEMBER.cpy(9,", errors[1].ToString());
        Assert.Contains(ParseError, errors[1].ToString());
        Assert.Contains("prog.cob(6,", errors[2].ToString());
        Assert.Equal("COBOL2773", errors[2].Code);
        Assert.Contains("prog.cob(6,", errors[3].ToString());
        Assert.Contains(ParseError, errors[3].ToString());
    }

    /// <summary>A cause with no effect of its own file after it is appended, behind an effect of another file that the
    /// diagnostics of its own file never order against.</summary>
    [Fact]
    public void ACauseWithNoLaterEffectInItsFile_IsAppendedAfterAnEffectInACopyMember()
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4200D.
            PROCEDURE DIVISION.
                DISPLAY "A" {NoSender}.
                DISPLAY X{Euro}.
                COPY BADMEMBER.
                STOP RUN.
            """;
        string member = "    DISPLAY \"C\" " + NoSender + ".\n";
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023,
            copybooks: new Dictionary<string, string> { ["BADMEMBER.cpy"] = member });
        Assert.False(ok);
        Assert.Equal(3, errors.Count);
        Assert.Contains("prog.cob(4,", errors[0].ToString());
        Assert.Contains("BADMEMBER.cpy(1,", errors[1].ToString());
        Assert.Contains("prog.cob(5,", errors[2].ToString());
        Assert.Equal("COBOL2773", errors[2].Code);
    }

    /// <summary>The binder driver screens only a compilation whose frontend reported nothing, so a source that PARSES beside
    /// another frontend error (here the §2023:8.3.5 separator rule: a semicolon must be followed by a space) is screened by the
    /// frontend too: the underscore gate of '85 is not lost until the separator is fixed.</summary>
    [Fact]
    public void AParsedSourceWithAnotherFrontendError_IsStillScreened()
    {
        string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB3845S.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 MY_NAME PIC X VALUE "A".
            PROCEDURE DIVISION.
                MOVE "A" TO MY_NAME;DISPLAY MY_NAME.
                STOP RUN.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, EditionHarness.Strict(85));
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL2631");
        Assert.Contains(errors, e => e.Code == "COBOL0900" && e.Message.Contains("MY_NAME"));
    }

    /// <summary>⛔ A WORD THAT STARTS OR ENDS ON AN UNDERSCORE IS A WORD, ILL-FORMED. ISO §2023:8.3.2.1: "The hyphen
    /// or underscore shall not appear as the first or last character in such words." The lexer does not split <c>_NAME</c> and
    /// <c>NAME_</c> at the underscore (the user would read "unexpected '_'" and the rule would never be named): the word is one
    /// IDENTIFIER and the screen names it, in either position, at every edition, from both word sources (the lexer's stream when
    /// the parse fails; the tree when it parses), beside the COBOL-85 underscore gate that applies to it too.</summary>
    [Theory]
    [InlineData(85, "_NAME", "first", false)]
    [InlineData(85, "NAME_", "last", false)]
    [InlineData(85, "NAME_", "last", true)]
    [InlineData(2002, "_NAME", "first", true)]
    [InlineData(2014, "NAME_", "last", false)]
    [InlineData(2023, "_NAME", "first", false)]
    [InlineData(2023, "NAME_", "last", true)]
    [InlineData(2023, "__", "first", true)]
    [InlineData(2023, "_1", "first", true)]
    [InlineData(2023, "1_", "last", true)]
    [InlineData(2023, "NAME-X_", "last", true)]
    public void AnUnderscoreAtAWordEdge_IsNamedByTheSection8321Rule_AtEveryEdition(int edition, string word, string position, bool parses)
    {
        string source = Program(word, word, parses);
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition);
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL2773" && e.Message.Contains($"'{word}'") && e.Message.Contains($"as its {position} character")
                                     && e.ToString().Contains(edition switch { < 2002 => "§1985:IV.4.2.2.1", < 2014 => "§2002:8.3.1.1", < 2023 => "§2014:8.3.1.1", _ => "§2023:8.3.2.1" }));
        Assert.DoesNotContain(errors, e => e.Code == "COBOL0902");
        string all = string.Join('\n', errors.Concat(warnings));
        Assert.Equal(edition == 85, all.Contains("COBOL0900"));
        Assert.Equal(!parses, all.Contains(ParseError));
        Assert.DoesNotContain("unexpected '_'", all);
    }

    /// <summary>The edge underscore is no 2023 REMOVAL: the 2014 rule is violated too, so <c>--permissive</c>, which keeps the
    /// removed-construct warning for U+30FB, keeps the ERROR here (<c>CobolWordRule.RemovedAt2023</c> asks the whole character rule).</summary>
    [Fact]
    public void AnUnderscoreAtAWordEdge_IsAnErrorUnderPermissive()
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program("NAME_", "NAME_", parses: true), 2023, permissive: true);
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL2773" && e.Message.Contains("'NAME_'"));
    }

    /// <summary>The directive stages scan their own words (a directive is removed before the lexer runs) and ask the same
    /// §2023:8.3.2.1 position rule: a <c>&gt;&gt;DEFINE</c> name and a <c>&gt;&gt;COBOL-WORDS</c> fresh word that
    /// start or end on an underscore are refused AND the refusal names the rule, not only "not a COBOL word".</summary>
    [Fact]
    public void AnEdgeUnderscore_InADirectiveWord_NamesTheRule()
    {
        string source = string.Join('\n',
            ">>SOURCE FORMAT FREE",
            ">>DEFINE FLAG_ AS 1",
            ">>DEFINE _FLAG AS 1",
            ">>COBOL-WORDS EQUATE \"ADD\" WITH \"ADD_\"",
            "IDENTIFICATION DIVISION.",
            "PROGRAM-ID. PB4234D.",
            "PROCEDURE DIVISION.",
            "    STOP RUN.",
            "");
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.False(ok);
        Assert.Contains(errors, e => e.Message.Contains("'FLAG_'") && e.Message.Contains("as its last character") && e.Message.Contains("compilation-variable-name-1"));
        Assert.Contains(errors, e => e.Message.Contains("'_FLAG'") && e.Message.Contains("as its first character") && e.Message.Contains("compilation-variable-name-1"));
        Assert.Contains(errors, e => e.Message.Contains("'ADD_'") && e.Message.Contains("as its last character"));
    }

    /// <summary>The same word as a statement operand, a paragraph-name and a comment-entry: the first two are words of the program,
    /// the comment-entry is not (<c>AUTHOR. _JOSE_</c> is legal COBOL-85 comment text).</summary>
    [Fact]
    public void AnEdgeUnderscore_IsAWordInEveryPosition_AndNoWordInACommentEntry()
    {
        string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4234W.
            AUTHOR. _JOSE_.
            PROCEDURE DIVISION.
            _PARA.
                MOVE 1 TO _CNT.
                STOP RUN.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 85);
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL2773" && e.Message.Contains("'_PARA'"));
        Assert.Contains(errors, e => e.Code == "COBOL2773" && e.Message.Contains("'_CNT'"));
        Assert.DoesNotContain(errors, e => e.Message.Contains("'_JOSE_'"));
    }

    /// <summary>⛔ A HYPHEN AT A WORD'S EDGE IS THAT WORD'S EDGE. ISO §2023:8.3.1: "A character-string is delimited by
    /// separators", and the hyphen is none, so <c>NAME-</c> and <c>-NAME</c> are each one COBOL word that §2023:8.3.2.1 forbids ("The
    /// hyphen or underscore shall not appear as the first or last character in such words"). The lexer splits it (the hyphen is
    /// also the minus), so the user read only the parse error the split causes (COBOL1941 / COBOL5506) and the rule was never
    /// named; the screen joins the adjacent tokens back into the word and names it, at every edition, before the parse error,
    /// with a reserved word (<c>END-IF-</c>), an integer (<c>1-</c>) and a word that holds an underscore too.</summary>
    [Theory]
    [InlineData(85, "NAME-", "last")]
    [InlineData(2002, "-NAME", "first")]
    [InlineData(2014, "NAME--", "last")]
    [InlineData(2023, "-NAME-X", "first")]
    [InlineData(2023, "END-IF-", "last")]
    [InlineData(2023, "1-", "last")]
    [InlineData(2023, "MY_NAME-", "last")]
    [InlineData(2023, "-1A", "first")]
    public void AHyphenAtAWordEdge_IsNamedByTheSection8321Rule_AtEveryEdition(int edition, string word, string position)
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(Program("NAME", word), edition);
        Assert.False(ok);
        var named = errors.Where(e => e.Code == "COBOL2773" && e.Message.Contains($"'{word}'")).ToList();
        var only = Assert.Single(named);
        Assert.Contains("has the hyphen as its " + position + " character", only.Message);
        Assert.Contains(edition switch { < 2002 => "§1985:IV.4.2.2.1", < 2014 => "§2002:8.3.1.1", < 2023 => "§2014:8.3.1.1", _ => "§2023:8.3.2.1" }, only.ToString());   // the edition's own rule (kb/Work PB4950)
        // A word token inside the joined word is judged only as part of it, so MY_NAME is never reported alone.
        Assert.DoesNotContain(errors.Concat(warnings), e => e.Code == "COBOL2773" && !e.Message.Contains($"'{word}'"));
    }

    /// <summary>The joined word is the word the report names, at the word's FIRST character, and the parse's death at the token
    /// after the hyphen the lexer split off is that fault's consequence, never a second report: <c>01 A- PIC X.</c>
    /// draws COBOL2773 at the <c>A</c> and no COBOL1941 at <c>PIC</c>, and <c>OBJECT-COMPUTER. A-.</c> draws no COBOL5506 at its
    /// period. The parse still FAILED: the unit is refused.</summary>
    [Fact]
    public void AHyphenAtAWordEdge_IsReportedOnceAtTheWordsFirstCharacter_WithoutTheParseErrorItCauses()
    {
        string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4278C.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 A- PIC X.
            PROCEDURE DIVISION.
                STOP RUN.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.False(ok);
        var only = Assert.Single(errors);
        Assert.Equal("COBOL2773", only.Code);
        Assert.Contains("'A-'", only.Message);
        Assert.Contains("(5,4)", only.ToString());
    }

    /// <summary>The same at a computer-name: <c>OBJECT-COMPUTER. A-.</c> is refused once, as a word, with no
    /// COBOL5506 "unexpected '.'" at the period after the hyphen the lexer cut off.</summary>
    [Fact]
    public void AHyphenEndedComputerName_IsReportedOnce()
    {
        string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB6714H.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            OBJECT-COMPUTER. A-.
            PROCEDURE DIVISION.
                STOP RUN.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 85);
        Assert.False(ok);
        var only = Assert.Single(errors);
        Assert.Equal("COBOL2773", only.Code);
    }

    /// <summary>A hyphen the TREE made an arithmetic operator is §2023:8.7.1's boundary ("shall be preceded by a space and followed by
    /// a space"), reported by the separator rule as COBOL2993 and never also as a word; a sign touching its digits is a
    /// numeric literal's leftmost character (§2023:8.3.3.3.2 SR2), and a list region's <c>A -1</c> is two arguments: none of them
    /// is a word's edge. COBOL2993 is a FRONTEND error, so the binder never runs and this is the LEXER-STREAM word source
    /// (<see cref="WiseOwl.Cobol.Frontend.Parsing.WordCharacterScreen.RunOnTokens"/>, its operators named by the partial tree's facts): the undefined
    /// <c>QQQ</c> draws no binder diagnostic, which proves it. A parse that also fails elsewhere reads the same stream.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void AnOperatorOrASign_IsNoWordEdge_OnTheLexerStream(bool parseFails)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4278O.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 A PIC S9(3) VALUE -1.
            01 B PIC S9(3) VALUE 2.
            01 C PIC S9(3) VALUE -B.
            PROCEDURE DIVISION.
                COMPUTE A = A- B.
                COMPUTE A = A -B.
                COMPUTE A = -B.
                MOVE -1 TO A.
                COMPUTE A = FUNCTION MAX(A -1).
                MOVE QQQ TO A.
                {(parseFails ? "DISPLAY \"X\" MOVE MOVE." : "")}
                STOP RUN.
            """;
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, EditionHarness.Strict(2023));
        string all = string.Join('\n', errors.Concat(warnings));
        Assert.False(ok);
        Assert.Equal(3, errors.Count(e => e.Code == "COBOL2993" && e.Message.Contains("§2023:8.7.1")));
        Assert.DoesNotContain("COBOL1639", all);   // the binder did not run: the screen read the lexer's stream
        Assert.DoesNotContain("COBOL2773", all);
    }

    /// <summary>The PARSED word source (<see cref="WiseOwl.Cobol.Frontend.Parsing.WordCharacterScreen.RunOnTree"/>) asks the same operator question of the
    /// tree's own terminals. Every operator that touches a word draws COBOL2993, a frontend error that stops the compile before
    /// the binder, so the one hyphen the tree makes an <c>addOp</c> while the binder still runs is a VALUE literal slot's sign:
    /// <c>VALUE -A</c> parses as a unary expression, which §2023:8.7.1 does not judge in a literal slot, and the VALUE rule refuses
    /// it as no literal (COBOL1902, §2023:13.18.63.2). That is its one report, never a COBOL2773 word <c>-A</c> beside it; the
    /// undefined <c>QQQ</c> (COBOL1639) proves the binder ran. A literal's sign (<c>-1</c>, <c>VALUE -1</c>), a list region's
    /// <c>A -1</c> and a spaced minus are no word's edge on this source either.</summary>
    [Fact]
    public void AnOperatorOrASign_IsNoWordEdge_OnTheParsedSource()
    {
        string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4278P.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 A PIC S9(3) VALUE -1.
            01 B PIC S9(3) VALUE -A.
            PROCEDURE DIVISION.
                COMPUTE A = -1.
                COMPUTE A = A - B.
                MOVE -1 TO A.
                COMPUTE A = FUNCTION MAX(A -1).
                MOVE QQQ TO A.
                STOP RUN.
            """;
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, 2023);
        string all = string.Join('\n', errors.Concat(warnings));
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL1639" && e.Message.Contains("'QQQ'"));   // the binder ran: the tree's source
        Assert.Contains(errors, e => e.Code == "COBOL1902" && e.Message.Contains("'-A'"));
        Assert.DoesNotContain("COBOL2993", all);
        Assert.DoesNotContain("COBOL2773", all);
    }

    /// <summary>The PARSED word source joins too: a screen item's <c>LINE -X</c> parses (the format's MINUS arm, the facility
    /// refused by name at bind), and <c>-X</c> is one character-string, so the tree's screen names it beside the binder's
    /// diagnostics.</summary>
    [Fact]
    public void AHyphenAtAWordEdge_InAParsedSource_IsNamedOnTheBinderChannel()
    {
        string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4278T.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 X PIC 9 VALUE 1.
            SCREEN SECTION.
            01 S1.
               05 LINE -X COLUMN 1 VALUE "A".
            PROCEDURE DIVISION.
                STOP RUN.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL2773" && e.Message.Contains("'-X'") && e.Message.Contains("as its first character"));
    }

    /// <summary>Only a run of WORD-CHARACTER tokens joins: a hyphen touching a literal's opening delimiter (<c>-X"41"</c>) is
    /// §2023:8.3.5 SR5's business (COBOL2633), never a word <c>-X</c>; a comment-entry's hyphens are comment text; and a debugging
    /// line that is a comment holds no words of the program.</summary>
    [Fact]
    public void ALiteralACommentEntryAndACommentDebuggingLine_HoldNoHyphenEdgeWord()
    {
        string source = string.Join('\n',
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. PB4278N.",
            "       AUTHOR. JOHN- -SMITH.",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       01 T PIC X VALUE -X\"41\".",
            "       PROCEDURE DIVISION.",
            "      D    DISPLAY T- .",
            "           STOP RUN.",
            "");
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, 85, format: InitialReferenceFormat.Fixed);
        string all = string.Join('\n', errors.Concat(warnings));
        Assert.False(ok);
        Assert.Contains("COBOL2633", all);
        Assert.DoesNotContain("COBOL2773", all);
    }
}
