// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The text-manipulation stage (COPY + REPLACE, ISO §2023:7.2) over §2023:7.2.2.5 text-words: what a
/// text-word is, how two text-words compare (§2023:7.2.3.4 GR9c / §2023:7.2.4.4 GR8c) and that the COPY
/// statement is PARSED from its §2023:7.2.3.2 general format, not hand-scanned to the next '.'. Every expectation is
/// derived from the cited rule, and every case goes through the real merged driver
/// (<see cref="TextManipulationDriver.Manipulate"/>), so COPY and REPLACE are exercised on the one path
/// the compiler runs.
/// </summary>
public sealed class TextManipulationTextWordTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("WiseOwlCobol_PB1350_");

    public void Dispose() { ScratchDirectory.Remove(_dir); }

    private void Copybook(string name, string content) => File.WriteAllText(Path.Combine(_dir, name), content);

    private (string Text, DiagnosticBag Diags) Run(string mainText, int edition = 2023)
    {
        var bag = new DiagnosticBag();
        var copy = new CopyProcessor([_dir], bag, EditionInfo.Of(edition, false));
        string text = ManipulatedText.Of(mainText, copy,
            WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, diagnostics: bag, sourcePath: "t.cob", dialectLevel: edition);
        return (text, bag);
    }

    /// <summary>Source text as text manipulation reads it: after the §2023:6.5 logical conversion, which removes every comment
    /// "before the application of replacing and conditional compilation actions" (here in free form, where the floating comment
    /// indicator is the one comment). The text-word scanner reads no comment of its own.</summary>
    private static string LogicallyConverted(string freeFormText)
        => FreeFormText.Mapped(freeFormText, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob", InitialReferenceFormat.Free).Text;

    private static string Codes(DiagnosticBag bag) => string.Join(",", bag.Diagnostics.Select(d => d.Code));

    private static void Clean(DiagnosticBag bag) => Assert.False(bag.HasErrors, string.Join("\n", bag.Diagnostics));

    // ---- text-word formation (§2023:7.2.2.5, §2023:8.3.5) ----

    [Theory] // §2023:7.2.4.4 GR8 replaces the text after a REPLACE statement: a text that holds none is its own resultant text, uncopied.
    [InlineData("    DISPLAY \"REPLACE\" REPLACED.\n", true)]
    [InlineData("REPLACE OFF.\n    DISPLAY A.\n", false)]
    public void ATextWithNoReplaceStatement_IsReturnedAsItIs(string text, bool same)
    {
        var bag = new DiagnosticBag();
        var mapped = MappedText.Identity(text, "p.cob");
        Assert.Equal(same, ReferenceEquals(mapped, ReplaceStatementProcessor.ApplyReplaceStatements(mapped, EditionInfo.Of(2023), bag)));
        Clean(bag);
    }

    [Fact] // §2023:7.2.2.5 GR1: the colon is a separator, so 1:5 holds the text-words 1 : 5 and ==5== matches.
    public void Colon_SeparatesTextWords()
    {
        var (text, bag) = Run("REPLACE ==5== BY ==2==.\n    MOVE WA(1:5) TO WB.\n");
        Clean(bag);
        Assert.Contains("WA(1:2)", text);
    }

    [Fact] // §2023:8.3.5 3) / 2): a period or comma not followed by a space is no separator — ZZ.ZZ and Z,ZZ9 are ONE word.
    public void PictureStrings_AreSingleTextWords()
    {
        var (text, bag) = Run("REPLACE ==ZZ== BY ==99== ==ZZ9== BY ==999==.\n01 A PIC ZZ.ZZ.\n01 B PIC Z,ZZ9.\n01 C PIC ZZ9.\n");
        Clean(bag);
        Assert.Contains("PIC ZZ.ZZ.", text);
        Assert.Contains("PIC Z,ZZ9.", text);
        Assert.Contains("PIC 999.", text);   // the control: a whole text-word still matches
    }

    [Fact] // §2023:7.2.2.5 GR2: a literal INCLUDING its opening delimiter (X" N" per §2023:8.3.5 SR5) and its doubled quotes is one word.
    public void Literals_WithPrefixOrDoubledQuote_AreSingleTextWords()
    {
        var (text, bag) = Run("REPLACE ==\"41\"== BY ==\"42\"== ==\"PQ\"== BY ==\"RS\"== ==\"Q\"== BY ==\"Z\"==.\n"
            + "    DISPLAY X\"41\" N\"PQ\" \"P\"\"Q\" nx\"0041\".\n");
        Clean(bag);
        Assert.Contains("DISPLAY X\"41\" N\"PQ\" \"P\"\"Q\" nx\"0041\".", text);
    }

    [Fact] // §2023:7.2.3.4 GR9c.2: each concatenation operand and operator is a separate text-word — a prefixed operand too.
    public void ConcatenationOperands_AreSeparateTextWords()
    {
        var (text, bag) = Run("REPLACE ==\"CD\"== BY ==\"ZZ\"== ==X\"42\"== BY ==X\"43\"==.\n    DISPLAY \"AB\" & \"CD\" \"A\" & X\"42\".\n");
        Clean(bag);
        Assert.Contains("\"AB\" & \"ZZ\" \"A\" & X\"43\".", text);
    }

    [Theory] // §2023:7.2.1 (§2002:7.1, §2014:7.2): the literals of the initial text and their separators, before a replacing action; one
             // fault is reported once. At 85 only the statement's own literals are judged (§1985:XII.3.4 GR9).
    [InlineData("REPLACE ==TAG== BY ====.\n    DISPLAY TAG\"A\".\n", 1, 0)]
    [InlineData("REPLACE ==\"A\"== BY ==\"B\"==.\n    DISPLAY \"A\"C.\n", 1, 0)]
    [InlineData("REPLACE ==TAG== BY ====.\n    DISPLAY TAG \"A\".\n", 0, 0)]
    [InlineData("REPLACE ==TAG== BY ====.\n    DISPLAY TAG Q\"A\".\n", 0, 0)]   // still there after the action: the lexer's screen reports it
    [InlineData("REPLACE ==\"A\"C== BY ==B==.\n    DISPLAY K.\n", 1, 1)]
    [InlineData("COPY\"LIT\".\n", 1, 1)]
    [InlineData("COPY TAGGED REPLACING ==TAG== BY ====.\n", 1, 0)]
    public void LiteralSeparators_AreJudgedInTheTextBeforeReplacing(string source, int errors, int errorsAt85)
    {
        Copybook("TAGGED.cpy", "    DISPLAY TAG\"A\".\n");
        foreach (int edition in new[] { 85, 2002, 2014, 2023 })
            Assert.Equal(edition == 85 ? errorsAt85 : errors, Run(source, edition).Diags.Diagnostics.Count(d => d.Code == "COBOL2633"));
    }

    [Theory] // "The length of a text-word within pseudo-text and within library text shall be from 1 through 322 character positions"
             // (§2002:7.1.2.2 SR11; 65,535 at §2014:7.2.2.2 SR11 and §2023:7.2.3.3 SR9): a literal of pseudo-text is held to that length, not to a literal's.
    [InlineData(2002, 320)]
    [InlineData(2014, 65533)]
    [InlineData(2023, 65533)]
    public void LiteralOfPseudoText_HasATextWordsLength(int edition, int characters)
    {
        var (text, bag) = Run($"REPLACE ==\"{new string('A', characters)}\"== BY ==\"B\"==.\n    DISPLAY K.\n", edition);
        Clean(bag);
        Assert.Contains("DISPLAY K.", text);
        var (_, omitted) = Run($">>IF 1 = 2\nREPLACE ==\"{new string('A', characters)}\"== BY ==\"B\"==.\n>>END-IF\n    DISPLAY K.\n", edition);
        Clean(omitted);
    }

    [Fact] // §2023:7.2.3.4 GR9c.6: a comment is a space — whatever its text, including a programmer's "*> DEBUG: …".
    public void Comment_ReadingLikeTheDebugCarrier_IsASpace()
    {
        var (text, bag) = Run(LogicallyConverted("REPLACE ==DISPLAY KK== BY ==DISPLAY W1==.\n    DISPLAY\n*> DEBUG: note to self\n    KK.\n"));
        Clean(bag);
        Assert.Contains("DISPLAY W1", text);
        Assert.DoesNotContain("KK", text);
        Assert.DoesNotContain("note to self", text);
    }

    [Fact] // The fixed-form debugging line keeps its COBOL-85 matching rule through the noncharacter carrier.
    public void FixedFormDebuggingLine_TextWordsTakePartInMatching()
    {
        var free = FreeFormText.Mapped(
            "000100     DISPLAY\n000200D    KK.\n", new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob", InitialReferenceFormat.Fixed).Text;
        Assert.Contains(TextCarrier.DebugLine.Text + "    KK.", free);
        var (text, bag) = Run("REPLACE ==DISPLAY KK== BY ==DISPLAY W1==.\n" + free);
        Clean(bag);
        // The match spans the debugging line's text-word; the text after it keeps the indicator of the line the
        // match ends on (§1985:XII.3.4 GR11 decides only the introduced lines), so the period stays on that line.
        Assert.Contains("DISPLAY W1\n" + TextCarrier.DebugLine.Text + ".", text);
        Assert.DoesNotContain("KK", text);
    }

    [Fact] // §2023:7.2.4.4 GR8c.1: a separator comma or semicolon is a space — on either side of the comparison.
    public void SeparatorCommaAndSemicolon_AreSpaces()
    {
        var (text, bag) = Run("REPLACE ==MOVE A , B== BY ==MOVE C TO D==.\n    MOVE A; B.\n");
        Clean(bag);
        Assert.Contains("MOVE C TO D.", text);
    }

    [Theory] // §2023:8.3.5 SR1: only the COBOL space (with tab and line end) separates — a character that
             // merely looks like one is a text-word character, so P<it>Q is ONE word and never the two words P Q.
    [InlineData((char)0x00A0)]
    [InlineData((char)0x2003)]
    [InlineData((char)0x3000)]
    public void UnicodeSpaceLookalike_IsATextWordCharacter(char lookalike)
    {
        var (text, bag) = Run($" REPLACE ==P{lookalike}Q== BY ==R==.\n DISPLAY P Q P{lookalike}Q.\n");
        Clean(bag);
        Assert.Contains("DISPLAY P Q R.", text);
    }

    [Fact] // §2023:7.2.4.4 GR8b: LEADING compares against ONE text-word — each side of a colon is its own.
    public void LeadingPartialWord_AppliesOnEachSideOfAColon()
    {
        var (text, bag) = Run("REPLACE LEADING ==OLD-== BY ==NEW-==.\n    DISPLAY TBL(OLD-A:OLD-B).\n");
        Clean(bag);
        Assert.Contains("TBL(NEW-A:NEW-B)", text);
    }

    [Fact] // §2023:7.2.3.4 GR9f: a non-pseudo-text literal-4 (pre-2023) is read as ONE literal, doubled quote and all.
    public void CopyReplacing_Literal4WithDoubledQuote_Before2023()
    {
        Copybook("bk4.cpy", "    DISPLAY ZZ-TXT.\n");
        var (text, bag) = Run("COPY bk4 REPLACING ZZ-TXT BY \"A\"\"B\".\n", edition: 2014);
        Clean(bag);
        Assert.Contains("DISPLAY \"A\"\"B\".", text);
    }

    // ---- text-word comparison (§2023:7.2.3.4 GR9c 3.–4. / §2023:7.2.4.4 GR8c 3.–4.) ----

    [Fact] // c) 3.: letter case is significant in the content of "…" and N"…" — =="abc"== does not match "ABC".
    public void LiteralContent_IsCaseSensitive()
    {
        var (text, bag) = Run("REPLACE ==\"abc\"== BY ==\"ZZZ\"==.\n    DISPLAY \"ABC\" \"abc\".\n");
        Clean(bag);
        Assert.Contains("DISPLAY \"ABC\" \"ZZZ\".", text);
    }

    [Fact] // c) 3.: … but not in a hexadecimal format, nor in the prefix, nor in a character-string.
    public void HexLiteralAndWords_AreCaseInsensitive()
    {
        var (text, bag) = Run("REPLACE ==x\"4a\"== BY ==X\"4B\"== ==old-name== BY ==NEW-NAME==.\n    DISPLAY X\"4A\" OLD-NAME.\n");
        Clean(bag);
        Assert.Contains("DISPLAY X\"4B\" NEW-NAME.", text);
    }

    [Fact] // c) 4. a.: the two representations of the quotation symbol match; c) 4. b.: a doubled quote is one.
    public void QuoteRepresentations_AndDoubledQuotes_Match()
    {
        var (text, bag) = Run("REPLACE ==\"QQ\"== BY ==\"RR\"== =='p\"q'== BY ==\"OO\"==.\n    DISPLAY 'QQ' \"p\"\"q\".\n");
        Clean(bag);
        Assert.Contains("DISPLAY \"RR\" \"OO\".", text);
    }

    [Fact] // The COPY REPLACING arm shares the comparison (the same rules, §2023:7.2.3.4 GR9c).
    public void CopyReplacing_ComparesLiteralsByTheSameRules()
    {
        Copybook("lits.cpy", "01 LV PIC X(3) VALUE \"abc\".\n01 LQ PIC X(3) VALUE 'xyz'.\n01 HX PIC X VALUE X\"41\".\n");
        var (text, bag) = Run("COPY lits REPLACING ==\"ABC\"== BY ==\"MMM\"== ==\"xyz\"== BY ==\"NNN\"== ==\"41\"== BY ==\"42\"==.\n");
        Clean(bag);
        Assert.Contains("VALUE \"abc\"", text);
        Assert.Contains("VALUE \"NNN\"", text);
        Assert.Contains("VALUE X\"41\"", text);
    }

    // ---- the COPY statement parsed from its general format (§2023:7.2.3.2) ----

    [Theory] // [SUPPRESS [PRINTING]] precedes the REPLACING phrase — the phrase is applied, not lost.
    [InlineData("SUPPRESS PRINTING")]
    [InlineData("SUPPRESS")]
    public void SuppressThenReplacing_AppliesTheReplacing(string suppress)
    {
        Copybook("bk1.cpy", "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        var (text, bag) = Run($"COPY bk1 {suppress} REPLACING ==AA-X== BY ==BB-Y==.\n");
        Clean(bag);
        Assert.Contains("BB-Y", text);
        Assert.DoesNotContain("AA-X", text);
    }

    [Fact] // GR6: the statement ends at its SEPARATOR period — a period inside pseudo-text is part of the operand.
    public void PeriodInsidePseudoText_DoesNotEndTheStatement()
    {
        Copybook("bk2.cpy", "01 AV PIC X(3) VALUE \"AAA\".\n");
        var (text, bag) = Run("COPY bk2 REPLACING ==VALUE \"AAA\".== BY ==VALUE \"ZZZ\".==.\n    DISPLAY AV.\n");
        Clean(bag);
        Assert.Contains("VALUE \"ZZZ\".", text);
        Assert.Contains("DISPLAY AV.", text);
    }

    [Fact] // A pseudo-text delimiter inside a literal is literal content, not the operand's end.
    public void PseudoTextDelimiterInsideLiteral_IsContent()
    {
        Copybook("bk3.cpy", "    DISPLAY ZZ-TXT.\n");
        var (text, bag) = Run("COPY bk3 REPLACING ==ZZ-TXT== BY ==\"A==B\"==.\n");
        Clean(bag);
        Assert.Contains("DISPLAY \"A==B\".", text);
    }

    [Theory] // Each header outside the general format is COBOL2449 (and names the problem), never a silent compile.
    [InlineData("COPY bk1 GARBAGE MORE.")]
    [InlineData("COPY bk1 PRINTING.")]
    [InlineData("COPY bk1 REPLACING.")]
    [InlineData("COPY bk1 REPLACING ==AA-X== ==BB-Y==.")]
    [InlineData("COPY bk1 REPLACING ==AA-X== BY ==BB-Y==")]
    [InlineData("COPY bk1 REPLACING ==AA-X BY ==BB-Y.")]
    [InlineData("COPY.")]
    public void MalformedHeader_DrawsSyntaxError(string statement)
    {
        Copybook("bk1.cpy", "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        var (_, bag) = Run(statement + "\n");
        Assert.Contains(bag.Diagnostics, d => d.Code == "COBOL2449" && d.IsError);
    }

    [Theory] // §2023:7.2.3.3 SR4 (concatenation / figurative constant) and SR5 (alphanumeric literals only) — COBOL2450.
    [InlineData("COPY \"BK\" & \"1\".")]
    [InlineData("COPY SPACE.")]
    [InlineData("COPY ALL \"X\".")]
    [InlineData("COPY N\"bk1\".")]
    [InlineData("COPY B\"01\".")]
    [InlineData("COPY bk1 OF ZERO.")]
    public void IllegalLiteralForm_DrawsSr4OrSr5(string statement)
    {
        Copybook("bk1.cpy", "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        var (_, bag) = Run(statement + "\n");
        Assert.Contains(bag.Diagnostics, d => d.Code == "COBOL2450" && d.IsError);
    }

    [Theory] // SR5's alphanumeric literal — plain or hexadecimal — names the library text by its VALUE.
    [InlineData("COPY \"bk1\".")]
    [InlineData("COPY 'bk1'.")]
    [InlineData("COPY X\"626B31\".")]
    public void AlphanumericLiteral_NamesTheLibraryText(string statement)
    {
        Copybook("bk1.cpy", "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        var (text, bag) = Run(statement + "\n");
        Clean(bag);
        Assert.Contains("AA-X", text);
    }

    [Theory] // §2023:7.2.3.2: the literal forms of text-name-1 and library-name-1 are a COBOL-2002 introduction (constructs row
             // copy-literal-name-2002): COBOL0900 below 2002, clean from it — each literal written, so
             // both names of one statement report; a name written as a WORD is 1985's own form and draws nothing.
    [InlineData("COPY \"bk1\".", 85, 1)]
    [InlineData("COPY 'bk1'.", 85, 1)]
    [InlineData("COPY X\"626B31\".", 85, 1)]
    [InlineData("COPY bk1 OF \"lib1\".", 85, 1)]
    [InlineData("COPY \"bk1\" IN \"lib1\".", 85, 2)]
    [InlineData("COPY bk1.", 85, 0)]
    [InlineData("COPY bk1 OF lib1.", 85, 0)]
    [InlineData("COPY \"bk1\".", 2002, 0)]
    [InlineData("COPY \"bk1\" IN \"lib1\".", 2002, 0)]
    [InlineData("COPY \"bk1\".", 2014, 0)]
    public void LiteralLibraryName_IsACobol2002Introduction(string statement, int edition, int expectedGates)
    {
        Copybook("bk1.cpy", "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        Directory.CreateDirectory(Path.Combine(_dir, "lib1"));
        Copybook(Path.Combine("lib1", "bk1.cpy"), "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        var (_, bag) = Run(statement + "\n", edition);
        var gates = bag.Diagnostics.Where(d => d.Code == "COBOL0900").ToList();
        Assert.Equal(expectedGates, gates.Count);
        Assert.All(gates, g => Assert.True(g.IsError, "an introduction is an error, never a warning"));
        Assert.All(gates, g => Assert.Contains("COBOL-2002", g.Message));
    }

    [Theory] // §2023:7.2.3.2 / §2023:7.2.3.4 GR4: [SUPPRESS [PRINTING]] is a COBOL-2002 introduction (constructs row
             // copy-suppress-2002), asked once per phrase written; REPLACING after it is still applied.
    [InlineData("COPY bk1 SUPPRESS.", 85, 1)]
    [InlineData("COPY bk1 SUPPRESS PRINTING.", 85, 1)]
    [InlineData("COPY bk1 SUPPRESS PRINTING REPLACING ==AA-X== BY ==BB-Y==.", 85, 1)]
    [InlineData("COPY bk1 REPLACING ==AA-X== BY ==BB-Y==.", 85, 0)]
    [InlineData("COPY bk1 SUPPRESS PRINTING.", 2002, 0)]
    [InlineData("COPY bk1 SUPPRESS.", 2023, 0)]
    public void Suppress_IsACobol2002Introduction(string statement, int edition, int expectedGates)
    {
        Copybook("bk1.cpy", "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        var (text, bag) = Run(statement + "\n", edition);
        var gates = bag.Diagnostics.Where(d => d.Code == "COBOL0900").ToList();
        Assert.Equal(expectedGates, gates.Count);
        Assert.All(gates, g => Assert.True(g.IsError, "an introduction is an error, never a warning"));
        Assert.Contains(statement.Contains("REPLACING") ? "BB-Y" : "AA-X", text);   // the library text is spliced either way
    }

    [Theory] // SR1: a COPY statement within a COPY statement (its REPLACING operands or its header) — COBOL2451,
             // and the inner COPY is NOT spliced from the operand.
    [InlineData("COPY bk1 REPLACING ==AA-X== BY ==COPY bk2.==.")]
    [InlineData("COPY bk1 COPY bk2.")]
    public void CopyWithinCopy_DrawsSr1(string statement)
    {
        Copybook("bk1.cpy", "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        Copybook("bk2.cpy", "01 ZZ-Z PIC X(3) VALUE \"ZZZ\".\n");
        var (_, bag) = Run(statement + "\n");
        Assert.Contains(bag.Diagnostics, d => d.Code == "COBOL2451" && d.IsError);
    }

    [Theory] // SR2: "A COPY statement shall be preceded by a space" — after a parenthesis, or glued behind a period.
    [InlineData("01 Q PIC X.COPY bk1.")]
    [InlineData("    MOVE A(COPY bk1.")]
    public void CopyNotPrecededByASpace_DrawsSr2(string line)
    {
        Copybook("bk1.cpy", "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        var (_, bag) = Run(line + "\n");
        Assert.Contains(bag.Diagnostics, d => d.Code == "COBOL2451" && d.IsError);
    }

    [Fact] // The control for SR1/SR2: COPY after a level number or a data-name, and a COPY in a literal or comment.
    public void LegalCopyPlacements_StayClean()
    {
        Copybook("bk1.cpy", "01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        var (text, bag) = Run(LogicallyConverted("77 COPY bk1.\n01 LIT PIC X(9) VALUE \"COPY bk2.\". *> COPY bk2.\n"));
        Clean(bag);
        Assert.Contains("AA-X", text);
        Assert.Contains("VALUE \"COPY bk2.\"", text);
    }

    [Fact] // GR10 on the SUPPRESS path: the REPLACING phrase is specified, so a nested COPY in the library is an error.
    public void SuppressReplacingOverNestedCopy_DrawsGr10()
    {
        Copybook("inner.cpy", "01 N1 PIC X VALUE \"N\".\n");
        Copybook("outer.cpy", "COPY inner.\n01 N2 PIC X VALUE \"M\".\n");
        var (_, bag) = Run("COPY outer SUPPRESS REPLACING ==N2== BY ==N3==.\n");
        Assert.Contains(bag.Diagnostics, d => d.Code == "COBOL1640" && d.IsError);
    }

    [Fact] // The REPLACE arm of the same statement parse: a period inside pseudo-text is an operand text-word.
    public void ReplaceStatement_PeriodInsidePseudoText()
    {
        var (text, bag) = Run("REPLACE ==STOP RUN.== BY ==GOBACK.==.\n    STOP RUN.\n");
        Clean(bag);
        Assert.Contains("GOBACK.", text);
        Assert.DoesNotContain("STOP RUN", text);
    }

    [Fact] // REPLACE missing its BY is COBOL2449 (a non-pseudo-text operand stays COBOL1641, one report).
    public void ReplaceStatement_MissingBy_DrawsSyntaxError()
    {
        var (_, bag) = Run("REPLACE ==A== ==B==.\n    DISPLAY A.\n");
        Assert.Equal("COBOL2449", Codes(bag));
        var (_, bag2) = Run("REPLACE \"A\" BY \"B\".\n    DISPLAY A.\n");
        Assert.Equal("COBOL1641", Codes(bag2));
    }
}
