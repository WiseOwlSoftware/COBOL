// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The COPY and REPLACE statements as the text-manipulation stage reads
/// them: the §2023:7.2.4.4 GR4–GR7 REPLACE state machine (ALSO pushes, LAST pops, OFF cancels), a REPLACE statement
/// recognized wherever REPLACE is a text-word (§2023:7.2.4.3 SR1), the operand content rules shared word for word by
/// §2023:7.2.3.3 and §2023:7.2.4.3 (one screen), the §2023:8.3.5 SR6 pseudo-text delimiter separation, and the rules on the text a
/// replacing action produces (§2023:7.2.3.4 GR12 / GR13, §2023:7.2.4.4 GR9). Every case runs the real merged driver.
/// </summary>
public sealed class TextManipulationStatementTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("WiseOwlCobol_PB1357_");

    public void Dispose() { ScratchDirectory.Remove(_dir); }

    private void Copybook(string name, string content) => File.WriteAllText(Path.Combine(_dir, name), content);

    private (string Text, DiagnosticBag Diags) Run(string mainText, int edition = 2023)
    {
        var bag = new DiagnosticBag();
        var copy = new CopyProcessor([_dir], bag, dialectLevel: edition, permissive: false);
        string text = ConditionalCompilationProcessor.ProcessWithCopy(mainText, copy,
            WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, diagnostics: bag, sourcePath: "t.cob", dialectLevel: edition);
        return (text, bag);
    }

    private static void Clean(DiagnosticBag bag) => Assert.False(bag.HasErrors, string.Join("\n", bag.Diagnostics));

    private static void Rejects(DiagnosticBag bag, string code, string fragment)
        => Assert.True(bag.Diagnostics.Any(d => d.Code == code && d.Message.Contains(fragment, StringComparison.Ordinal)),
            $"expected {code} mentioning '{fragment}'; got:\n{string.Join("\n", bag.Diagnostics)}");

    /// <summary>The words of the resultant text that stand where <c>SHOW</c> markers were: the argument of each.</summary>
    private static string[] Shown(string text)
        => text.Split('\n').Select(l => l.Trim()).Where(l => l.StartsWith("SHOW ", StringComparison.Ordinal))
            .Select(l => l[5..].Trim()).ToArray();

    // ── §2023:7.2.4.4 GR4–GR7 ─────────────────────────────────────────────────────────────────────────────────

    [Fact] // GR7 a) ALSO: current operands first, then the pushed statement's; GR7 c) LAST OFF pops it back.
    public void AlsoStacks_CurrentFirst_AndLastOffPops()
    {
        var (text, bag) = Run(" REPLACE ==X1== BY ==A1==.\n SHOW X1 X2\n REPLACE ALSO ==X2== BY ==B2==.\n SHOW X1 X2\n"
            + " REPLACE ALSO ==X1== BY ==C1==.\n SHOW X1 X2\n REPLACE LAST OFF.\n SHOW X1 X2\n REPLACE LAST OFF.\n"
            + " SHOW X1 X2\n REPLACE LAST OFF.\n SHOW X1 X2\n");
        Clean(bag);
        Assert.Equal(["A1 X2", "A1 B2", "C1 B2", "A1 B2", "A1 X2", "X1 X2"], Shown(text));
    }

    [Fact] // GR6 a) ALSO with none active has no effect; GR6 b) a format 2 statement with none active has no effect.
    public void WithNoneActive_AlsoAndLastOffHaveNoEffect()
    {
        var (text, bag) = Run(" REPLACE LAST OFF.\n SHOW X1\n REPLACE ALSO ==X1== BY ==A1==.\n SHOW X1\n REPLACE OFF.\n"
            + " REPLACE OFF.\n SHOW X1\n");
        Clean(bag);
        Assert.Equal(["X1", "A1", "X1"], Shown(text));
    }

    [Fact] // GR7 b) a format 1 statement without ALSO cancels the active one AND the queue; GR7 d) OFF cancels all.
    public void WithoutAlso_TheQueueIsCanceled_AndOffCancelsAll()
    {
        var (text, bag) = Run(" REPLACE ==X1== BY ==A1==.\n REPLACE ALSO ==X2== BY ==B2==.\n REPLACE ==X3== BY ==C3==.\n"
            + " SHOW X1 X2 X3\n REPLACE LAST OFF.\n SHOW X1 X2 X3\n REPLACE ==X1== BY ==A1==.\n"
            + " REPLACE ALSO ==X2== BY ==B2==.\n REPLACE OFF.\n REPLACE LAST OFF.\n SHOW X1 X2 X3\n");
        Clean(bag);
        Assert.Equal(["X1 X2 C3", "X1 X2 X3", "X1 X2 X3"], Shown(text));
    }

    [Theory] // constructs row replace-also-last-2002: both phrases are COBOL0900 below 2002, silent from 2002.
    [InlineData(85, true)]
    [InlineData(2002, false)]
    [InlineData(2014, false)]
    [InlineData(2023, false)]
    public void AlsoAndLast_AreGatedBelow2002(int edition, bool rejected)
    {
        var (_, bag) = Run(" REPLACE ALSO ==X1== BY ==A1==.\n REPLACE LAST OFF.\n", edition);
        Assert.Equal(rejected ? 2 : 0, bag.Diagnostics.Count(d => d.Code == "COBOL0900"));
    }

    [Theory] // constructs row replacing-partial-word-2002: ONE gate for COPY and REPLACE, once per statement.
    [InlineData(85, 2)]
    [InlineData(2002, 0)]
    [InlineData(2014, 0)]
    [InlineData(2023, 0)]
    public void PartialWordPhrases_AreGatedBelow2002_OncePerStatement(int edition, int expected)
    {
        Copybook("bkpw.cpy", " 01 PFX-A PIC X.\n");
        var (_, bag) = Run(" COPY bkpw REPLACING LEADING ==PFX-== BY ==C1-== TRAILING ==-A== BY ==-B==.\n"
            + " REPLACE LEADING ==X1== BY ==Y1== TRAILING ==X2== BY ==Y2==.\n", edition);
        Assert.Equal(expected, bag.Diagnostics.Count(d => d.Code == "COBOL0900"));
    }

    [Fact] // the whole-pseudo-text operands of both statements are 1985 forms: no gate at any edition
    public void WholePseudoTextOperands_AreNotGated()
    {
        Copybook("bkpw.cpy", " 01 PFX-A PIC X.\n");
        var (_, bag) = Run(" COPY bkpw REPLACING ==PFX-A== BY ==C1-A==.\n REPLACE ==X1== BY ==Y1==.\n", 85);
        Assert.DoesNotContain(bag.Diagnostics, d => d.Code == "COBOL0900");
    }

    [Fact] // §2023:7.2.4.2 format 2: LAST is followed by OFF.
    public void LastWithoutOff_IsASyntaxError()
    {
        var (_, bag) = Run(" REPLACE LAST ==X1== BY ==A1==.\n");
        Rejects(bag, "COBOL2449", "REPLACE LAST is followed by OFF");
    }

    // ── §2023:7.2.4.3 SR1 / SR2 ───────────────────────────────────────────────────────────────────────────────

    [Fact] // SR1: a REPLACE statement after another statement on the same line, and inside a statement.
    public void Replace_IsRecognizedMidLine()
    {
        var (text, bag) = Run(" DISPLAY \"START\". REPLACE ==X1== BY ==A1==.\n SHOW X1\n DISPLAY \"B\" REPLACE ==X2== BY ==B2==. X2\n");
        Clean(bag);
        Assert.Equal(["A1"], Shown(text));
        Assert.Contains("DISPLAY \"B\"", text);
        Assert.Contains("B2", text);
        Assert.DoesNotContain("REPLACE", text);
    }

    [Fact] // A word that merely contains REPLACE, or REPLACE inside a literal, is no REPLACE statement.
    public void ReplaceInsideAWordOrLiteral_IsNotAStatement()
    {
        var (text, bag) = Run(" 01 REPLACE-FLAG PIC X(9) VALUE \"REPLACE ==\".\n SHOW REPLACE-FLAG\n");
        Clean(bag);
        Assert.Equal(["REPLACE-FLAG"], Shown(text));
    }

    [Fact] // SR2: a REPLACE not preceded by a space.
    public void ReplaceAfterAParenthesis_IsNotPrecededByASpace()
    {
        var (_, bag) = Run(" MOVE (REPLACE ==X1== BY ==A1==.\n");
        Rejects(bag, "COBOL2449", "§2023:7.2.4.3 SR2");
    }

    [Fact] // SR2: REPLACE glued behind a period forms no statement, and says so.
    public void ReplaceGluedBehindAPeriod_IsDiagnosed()
    {
        var (_, bag) = Run(" DISPLAY X.REPLACE ==X1== BY ==A1==.\n");
        Rejects(bag, "COBOL2449", "REPLACE is glued");
    }

    // ── the operand content rules (§2023:7.2.3.3 / §2023:7.2.4.3 — one screen) and §2023:8.3.5 SR6 ──────────────────────

    [Theory]
    [InlineData(" REPLACE ==,== BY ==AAA==.\n", "§2023:7.2.4.3 SR3")]
    [InlineData(" REPLACE ==== BY ==AAA==.\n", "§2023:7.2.4.3 SR3")]
    [InlineData(" REPLACE LEADING ==OLD- XYZ== BY ==NEW-==.\n", "§2023:7.2.4.3 SR5")]
    [InlineData(" REPLACE LEADING ==== BY ==NEW-==.\n", "§2023:7.2.4.3 SR5")]
    [InlineData(" REPLACE LEADING ==OLD-== BY ==NEW- X==.\n", "§2023:7.2.4.3 SR6")]
    [InlineData(" REPLACE LEADING ==\"AB\"== BY ==XY==.\n", "§2023:7.2.4.3 SR7")]
    [InlineData(" REPLACE TRAILING ==AB== BY ==\"XY\"==.\n", "§2023:7.2.4.3 SR7")]
    [InlineData(" REPLACE ==XX1\n >>TURN EC-ALL CHECKING OFF\n== BY ==AAA==.\n", "§2023:7.2.4.3 SR10")]
    public void ReplaceOperandContent_IsScreened(string source, string rule)
    {
        var (_, bag) = Run(source);
        Rejects(bag, "COBOL2572", rule);
    }

    [Theory]
    [InlineData("COPY bk1 REPLACING ==,== BY ==BB==.", "§2023:7.2.3.3 SR6")]
    [InlineData("COPY bk1 REPLACING LEADING ==AA -X== BY ==CC==.", "§2023:7.2.3.3 SR11")]
    [InlineData("COPY bk1 REPLACING LEADING ==AA== BY ==CC DD==.", "§2023:7.2.3.3 SR12")]
    [InlineData("COPY bk1 REPLACING LEADING ==\"HE\"== BY ==XY==.", "§2023:7.2.3.3 SR13")]
    public void CopyOperandContent_IsScreened(string statement, string rule)
    {
        Copybook("bk1.cpy", " 01 AA-X PIC X(5) VALUE \"HELLO\".\n");
        var (_, bag) = Run(" " + statement + "\n");
        Rejects(bag, "COBOL2572", rule);
    }

    /// <summary>A literal its line ends inside (§2023:6.3.5 SR1), §2023:6.4.2: open at a line's end only where a
    /// continuation line continues it), consumed by a COPY or REPLACE statement, is named as not closed (COBOL5563) and is
    /// the statement's ONE diagnostic: not "not an alphanumeric literal" (COBOL2450), and nothing for the next line's
    /// words, which the open literal swallowed.</summary>
    [Theory]
    [InlineData(" COPY \"ABC\n STOP RUN.\n", "\"ABC")]                         // text-name-1's literal
    [InlineData(" COPY bk1 OF \"LIB\n STOP RUN.\n", "\"LIB")]                   // literal-2
    [InlineData(" COPY X\"41\n STOP RUN.\n", "X\"41")]                          // the hexadecimal format
    [InlineData(" COPY \"ABC", "\"ABC")]                                         // and at the end of the text
    [InlineData(" REPLACE ==A \"B== BY ==C==.\n STOP RUN.\n", "\"B== BY ==C==.")] // inside pseudo-text
    public void AnOpenLiteral_InACopyOrReplaceStatement_IsNamedAsNotClosed(string source, string literal)
    {
        Copybook("bk1.cpy", " 01 AA-X PIC X.\n");
        var (_, bag) = Run(source);
        var d = Assert.Single(bag.Diagnostics);
        Assert.Equal(WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.LiteralUnterminated.Code, d.Code);
        Assert.Contains($"the literal {literal} is not closed", d.Message, StringComparison.Ordinal);
    }

    [Fact] // SR9: a text-word longer than 65,535 characters, in pseudo-text and (COPY) in library text.
    public void OverlongTextWord_IsScreened_InPseudoTextAndLibraryText()
    {
        string word = new('Q', 70_000);
        var (_, bag) = Run(" REPLACE ==" + word + "== BY ==A==.\n");
        Rejects(bag, "COBOL2572", "§2023:7.2.4.3 SR9");
        Copybook("bklong.cpy", " 01 " + word + " PIC X.\n");
        var (_, bag2) = Run(" COPY bklong.\n");
        Rejects(bag2, "COBOL2572", "§2023:7.2.3.3 SR9");
    }

    /// <summary>The longest text-word is the edition's: 322 character positions at 2002 (§2002:7.1.2.2 SR11,
    /// §2002:7.1.3.2 SR9), 65,535 from 2014; COBOL-85 only "must allow" 322 (§1985:XII.2.3 SR8) and takes the larger limit.</summary>
    [Theory]
    [InlineData(2002, 322, false)]
    [InlineData(2002, 323, true)]
    [InlineData(85, 323, false)]
    [InlineData(2014, 323, false)]
    [InlineData(2023, 323, false)]
    [InlineData(2014, 65_536, true)]
    public void TextWordLength_FollowsTheEdition_InPseudoTextAndLibraryText(int edition, int length, bool refused)
    {
        string word = new('Q', length);
        var (_, replace) = Run(" REPLACE ==" + word + "== BY ==A==.\n", edition);
        Copybook("bklen.cpy", " 01 " + word + " PIC X.\n");
        var (_, copy) = Run(" COPY bklen.\n", edition);
        var (_, copyPseudo) = Run(" COPY bklen REPLACING ==" + word + "== BY ==A==.\n", edition);
        if (!refused)
        {
            Clean(replace);
            // A library-text line this long is also over free form's 255 positions (COBOL2653, §2023:6.1 SR3a), which the
            // copybook's conversion reports under the processor's edition: only the text-word rule is this test's.
            Assert.DoesNotContain(copy.Diagnostics, d => d.Code == "COBOL2572");
            Assert.DoesNotContain(copyPseudo.Diagnostics, d => d.Code == "COBOL2572");
            return;
        }
        string limit = edition == 2002 ? "322" : "65,535";
        Rejects(replace, "COBOL2572", $"the limit is {limit}");
        Rejects(copy, "COBOL2572", $"the limit is {limit}");
        Rejects(copyPseudo, "COBOL2572", $"the limit is {limit}");
        if (edition == 2002)
        {
            Rejects(replace, "COBOL2572", "§2002:7.1.3.2 SR9");
            Rejects(copy, "COBOL2572", "§2002:7.1.2.2 SR11");
        }
    }

    /// <summary>A text-1 / text-2 identifier's subscript is a single literal or identifier or an identifier plus or
    /// minus an integer (§2002:7.1.2.2 SR9; §2014:7.2.2.2 SR9): an arithmetic expression is refused, at 2002 and at 2014; a
    /// function-identifier's argument list (at any depth, FUNCTION written or omitted) and a reference modifier hold expressions and are
    /// no subscripts.</summary>
    [Theory]
    [InlineData(2002, "T((I * 2))", "§2002:7.1.2.2 SR9")]
    [InlineData(2014, "T(FUNCTION MOD(T(I * 2) 3))", "§2014:7.2.2.2 SR9")]
    [InlineData(2014, "MIN OF G(I * 2)", "§2014:7.2.2.2 SR9")]
    [InlineData(2002, "T(FUNCTION MOD(I * 2 3))", null)]
    [InlineData(2014, "T(FUNCTION MOD((I + 1) * 2 3))", null)]
    [InlineData(2014, "T(MOD(I * 2 3))", null)]
    [InlineData(2002, "T(I * 2)", "§2002:7.1.2.2 SR9")]
    [InlineData(2014, "T(I * 2)", "§2014:7.2.2.2 SR9")]
    [InlineData(2002, "T(I + J)", "§2002:7.1.2.2 SR9")]
    [InlineData(2002, "T(1 + 2)", "§2002:7.1.2.2 SR9")]
    [InlineData(2002, "T(I + 1 + 2)", "§2002:7.1.2.2 SR9")]
    [InlineData(2002, "T(I + J) (1:1)", "§2002:7.1.2.2 SR9")]
    [InlineData(2002, "FUNCTION MAX (T(I * 2))", "§2002:7.1.2.2 SR9")]
    [InlineData(2002, "T(I) OF TT", null)]
    [InlineData(2002, "T(I + 1)", null)]
    [InlineData(2002, "T(I - 1)", null)]
    [InlineData(2002, "T(I -1)", null)]
    [InlineData(2002, "T( 2 )", null)]
    [InlineData(2002, "T(I J)", null)]
    [InlineData(2002, "T(ALL)", null)]
    [InlineData(2002, "T(I OF G + 1)", null)]
    [InlineData(2002, "T(1:I)", null)]
    [InlineData(2002, "T(I)(1:2 * 2)", null)]
    [InlineData(2002, "FUNCTION MAX (I * 2 J)", null)]
    [InlineData(2014, "T(I + 1)", null)]
    public void CopyReplacingIdentifier_Subscripts_AreSingleLiteralIdentifierOrOffset(int edition, string operand, string? citation)
    {
        Copybook("bksub.cpy", " DISPLAY T(I).\n");
        var (_, bag) = Run(" COPY bksub REPLACING " + operand + " BY T(3).\n", edition);
        if (citation is null) Assert.DoesNotContain(bag.Diagnostics, d => d.Code == "COBOL2572");
        else Rejects(bag, "COBOL2572", citation);
    }

    /// <summary>§2002:7.1.2.2 SR9 and §2014:7.2.2.2 SR9: text-1, text-2 and every identifier inside them are of one of five formats, and
    /// their function references are intrinsic, by the edition's own list of names (§8.11). What the words show is refused; what only a
    /// declaration could show, one word (word-1 and word-2 are SR10's) and ==pseudo-text== are not.</summary>
    [Theory]
    [InlineData(2002, "FUNCTION MYUF (G)", "Function identifiers in text-1 or text-2 shall be intrinsic function references only")]
    [InlineData(2014, "T(FUNCTION MYUF (1))", "Function identifiers in text-1 or text-2 shall be intrinsic function references only")]
    [InlineData(2002, "FUNCTION TRIM (G)", "Function identifiers in text-1 or text-2 shall be intrinsic function references only")]
    [InlineData(2014, "FUNCTION TRIM (G)", null)]
    [InlineData(2014, "FUNCTION CONCAT (G G)", "Function identifiers in text-1 or text-2 shall be intrinsic function references only")]
    [InlineData(2014, "ADDRESS OF G", "Text-1 and text-2 shall be one of the following formats of identifiers")]
    [InlineData(2002, "FUNCTION LENGTH (ADDRESS OF G)", "The format of any identifier specified in subscripts")]
    [InlineData(2002, "S(LENGTH (NULL): 1)", "The format of any identifier specified in subscripts")]
    [InlineData(2014, "FUNCTION LENGTH (SELF)", "The format of any identifier specified in subscripts")]
    [InlineData(2014, "FUNCTION LENGTH (O AS C)", "The format of any identifier specified in subscripts")]
    [InlineData(2014, "FUNCTION LENGTH (O :: \"M\")", "The format of any identifier specified in subscripts")]
    [InlineData(2014, "MYUF (G)", null)]
    [InlineData(2014, "P OF X", null)]
    [InlineData(2014, "NULL", null)]
    [InlineData(2014, "S(1:2)", null)]
    [InlineData(2014, "==ADDRESS OF G==", null)]
    [InlineData(2023, "==FUNCTION MYUF (G)==", null)]
    public void CopyReplacingIdentifier_FormatsAndFunctions_AreThoseOfSr9(int edition, string operand, string? quoted)
    {
        Copybook("bkfmt.cpy", " DISPLAY G.\n");
        string citation = edition == 2002 ? "§2002:7.1.2.2 SR9" : "§2014:7.2.2.2 SR9";
        foreach (string pair in new[] { operand + " BY ==G==", "==G== BY " + operand })
        {
            var (_, bag) = Run(" COPY bkfmt REPLACING " + pair + ".\n", edition);
            if (quoted is null) Assert.DoesNotContain(bag.Diagnostics, d => d.Code == "COBOL2572");
            else Rejects(bag, "COBOL2572", citation + ": \"" + quoted);
        }
    }

    /// <summary>Below COBOL-2014 a text-word is a sequence of contiguous COBOL characters (§1985:III.2;
    /// §2002:7.1.1.4), so a character outside the repertoire is in no text-word an operand may hold; an extended letter of the 2002
    /// repertoire is one. From 2014 a text-word is a sequence from the compile-time coded character set (§2014:7.2.1.4).</summary>
    [Theory]
    [InlineData(85, "Y¤Z", true)]
    [InlineData(2002, "Y¤Z", true)]
    [InlineData(2002, "Y😀Z", true)]
    [InlineData(2002, "Yé", false)]
    [InlineData(85, "Yé", true)]
    [InlineData(2014, "Y¤Z", false)]
    [InlineData(2023, "Y¤Z", false)]
    public void TextWordCharacters_BelowCobol2014_AreCobolCharacters(int edition, string word, bool refused)
    {
        var (_, bag) = Run(" REPLACE ==" + word + "== BY ==W==.\n", edition);
        if (refused) Rejects(bag, "COBOL2572", "no character of the COBOL character repertoire");
        else Clean(bag);
    }

    [Fact] // The legal forms stay legal: a comma beside a word, an empty pseudo-text-2, '==' inside a literal.
    public void LegalOperands_AreNotScreened()
    {
        var (text, bag) = Run(" REPLACE ==X1 , X2== BY ==A1== ==X3== BY ==== ==X4== BY ==\"A==B\"==\n"
            + " LEADING ==P-== BY ====.\n SHOW X1 , X2 X3 X4 P-Q\n");
        Clean(bag);
        Assert.Equal("A1 \"A==B\" Q", string.Join(' ', Shown(text).Single().Split(' ', StringSplitOptions.RemoveEmptyEntries)));
    }

    [Theory] // §2023:8.3.5 SR6: an opening == is preceded by a space; a closing == is followed by a space, ',' ';' or '.'.
    [InlineData(" REPLACE ==XX==BY ==DISPLAY==.\n", "closing ==")]
    [InlineData(" REPLACE ==XX== BY==DISPLAY==.\n", "opening ==")]
    public void PseudoTextDelimiters_AreSeparated(string source, string which)
    {
        var (_, bag) = Run(source);
        Rejects(bag, "COBOL2573", which);
    }

    // ── the text a replacing action produces ─────────────────────────────────────────────────────────────

    [Fact] // §2023:7.2.4.4 GR9: REPLACE shall not produce a REPLACE statement or (via a partial-word) a COPY statement.
    public void ReplaceResult_ShallNotHoldCopyOrReplace()
    {
        var (_, bag) = Run(" REPLACE ==YY== BY ==REPLACE==.\n YY\n");
        Rejects(bag, "COBOL2574", "a REPLACE statement");
        var (_, bag2) = Run(" REPLACE LEADING ==ZZ== BY ==CO==.\n ZZPY CPB.\n");
        Rejects(bag2, "COBOL2574", "a COPY statement");
    }

    [Fact] // §2023:7.2.4.4 GR9 "shall not contain … a comment": a partial-word result that SPELLS a comment indicator — the
           // text-word scanner skips a comment, so this is asked of the produced TEXT, never of a word; a *> inside a
           // produced literal is literal content, not a comment.
    public void ReplaceResult_ShallNotHoldAComment_ButALiteralMayHoldItsCharacters()
    {
        var (_, bag) = Run(" REPLACE LEADING ==Q== BY ==*==.\n SHOW Q>1 \"B\".\n");
        Rejects(bag, "COBOL2574", "a comment");
        var (_, bag2) = Run(" REPLACE LEADING ==Q== BY ==X*==.\n SHOW Q>1\n");
        Rejects(bag2, "COBOL2574", "a comment");
        var (text, bag3) = Run(" REPLACE ==YY== BY ==\"*>\"==.\n SHOW YY\n");
        Clean(bag3);
        Assert.Equal(["\"*>\""], Shown(text));
    }

    [Fact] // §2023:7.2.3.4 GR13 "shall not introduce … a comment" — the COPY twin of the REPLACE rule, through the one screen.
    public void CopyResult_ShallNotHoldAComment()
    {
        Copybook("bkcm.cpy", " SHOW Q>1 \"B\".\n");
        var (_, bag) = Run(" COPY bkcm REPLACING LEADING ==Q== BY ==*==.\n");
        Rejects(bag, "COBOL2574", "§2023:7.2.3.4 GR13");
    }

    [Fact] // DOC-A.1-40: only a period in the FILE NAME is an extension; a period in a directory part ("../lib/BOOK",
           // "lib.v2/BOOK") still lets the name take the copybook suffixes.
    public void LibraryText_APeriodInADirectoryPart_IsNotAnExtension()
    {
        Directory.CreateDirectory(Path.Combine(_dir, "lib.v2"));
        File.WriteAllText(Path.Combine(_dir, "lib.v2", "bookd.cpy"), " SHOW FOUND-D\n");
        string up = "../" + Path.GetFileName(_dir) + "/lib.v2/bookd";
        foreach (var name in new[] { "lib.v2/bookd", "./lib.v2/bookd", up })
        {
            var (text, bag) = Run($" COPY \"{name}\".\n");
            Clean(bag);
            Assert.Equal(["FOUND-D"], Shown(text));
        }
        File.WriteAllText(Path.Combine(_dir, "lib.v2", "bookd.v1.cpy"), " SHOW NOT-THIS\n");
        var (_, missing) = Run(" COPY \"lib.v2/bookd.v1\".\n");   // the file name has a period: tried only as spelled
        Assert.Contains(missing.Diagnostics, d => d.Code == "COBOL3620");
    }

    [Theory] // the note the compiler writes for a COPY that brought in no text is its own comment, a line no
             // reader of the text takes for the program's: at COBOL-85 the floating-comment gate (SurvivingFloatingComments) read
             // the plain `*>` it was once spelled with as the 2002 indicator, a second error beside the COBOL3620.
    [InlineData(85)]
    [InlineData(2023)]
    public void CopyNotFound_LeavesANoteThatIsNoProgramText(int edition)
    {
        var (text, bag) = Run(" COPY NOSUCH.\n MOVE 1 TO X.\n", edition);
        Assert.Contains(bag.Diagnostics, d => d.Code == "COBOL3620");
        Assert.Contains(TextCarrier.CopyNote.Text, text, StringComparison.Ordinal);
        Assert.DoesNotContain(TextWordScanner.Scan(text, directiveLines: true), w => w.HoldsCommentIndicator);
        Assert.Equal(["MOVE", "1", "TO", "X", "."], TextWordScanner.MatchWords(text, directiveLines: true).Select(w => w.Value));
    }

    [Fact] // §2023:6.5 GR2: a blank line written inside pseudo-text-2 was logically discarded before text manipulation, so the
           // replacement produces no blank line (the NIST SM208A shape); an operand that never matches produces nothing.
    public void ReplaceResult_ABlankLineInPseudoText2_IsDiscarded_AndAnUnmatchedOperandProducesNothing()
    {
        var (text, bag) = Run(" REPLACE ==YY== BY ==AA\n\n BB==.\n YY\n");
        Clean(bag);
        Assert.Contains("AA", text);
        Assert.Contains("BB", text);
        var (_, bag2) = Run(" REPLACE LEADING ==ZZ== BY ==CO==.\n NEVER-MATCHED\n");
        Clean(bag2);
    }

    [Fact] // §2023:7.2.3.4 GR13: the COPY replacing action shall not introduce a COPY statement (here via LEADING); a
           // REPLACE statement it produces is legal (§2023:7.2.1: REPLACE is read after COPY's replacing action).
    public void CopyResult_ShallNotHoldCopy_ButMayHoldReplace()
    {
        Copybook("bkr.cpy", " ZZPY bkx.\n");
        var (_, bag) = Run(" COPY bkr REPLACING LEADING ==ZZ== BY ==CO==.\n");
        Rejects(bag, "COBOL2574", "§2023:7.2.3.4 GR13");
        Copybook("bkrep.cpy", " YY ==X1== BY ==A1==.\n SHOW X1\n");
        var (text, bag2) = Run(" COPY bkrep REPLACING ==YY== BY ==REPLACE==.\n");
        Clean(bag2);
        Assert.Equal(["A1"], Shown(text));
    }

    // The rule is about the text the action gives, so a statement the replacement only COMPLETES with the text beside it is
    // introduced as one pseudo-text-2 writes whole is (kb/Work PB9840). The statement is left out through its period: its library
    // text is not copied and nothing after it is lost.
    [Theory]
    [InlineData(85, "§1985:XII.2.4 GR12")]
    [InlineData(2002, "§2002:7.1.2.3 GR15")]
    [InlineData(2014, "§2014:7.2.2.3 GR14")]
    [InlineData(2023, "§2023:7.2.3.4 GR13")]
    public void CopyResult_ACopyStatementJoinedFromTheTextBesideTheMatch_IsIntroduced(int edition, string clause)
    {
        Copybook("bkin.cpy", " SHOW INNER\n");
        Copybook("bkjoin.cpy", " SHOW OUTER\n CO(4)PY bkin.\n SHOW AFTER\n");
        var (text, bag) = Run(" COPY bkjoin REPLACING ==(4)== BY ====.\n SHOW LAST\n", edition);
        Rejects(bag, "COBOL2574", clause);
        Assert.Single(bag.Diagnostics);
        Assert.Equal(["OUTER", "AFTER", "LAST"], Shown(text));
    }

    [Theory] // The same for REPLACE, whose rule names the REPLACE statement too, at every edition.
    [InlineData(85, "CO(4)PY bkin.", "a COPY statement", "§1985:XII.3.4 GR5")]
    [InlineData(2002, "CO(4)PY bkin.", "a COPY statement", "§2002:7.1.3.3 GR9")]
    [InlineData(2014, "CO(4)PY bkin.", "a COPY statement", "§2014:7.2.3.3 GR9")]
    [InlineData(2023, "CO(4)PY bkin.", "a COPY statement", "§2023:7.2.4.4 GR9")]
    [InlineData(85, "REPL(4)ACE OFF.", "a REPLACE statement", "§1985:XII.3.4 GR5")]
    [InlineData(2002, "REPL(4)ACE OFF.", "a REPLACE statement", "§2002:7.1.3.3 GR9")]
    [InlineData(2014, "REPL(4)ACE OFF.", "a REPLACE statement", "§2014:7.2.3.3 GR9")]
    [InlineData(2023, "REPL(4)ACE OFF.", "a REPLACE statement", "§2023:7.2.4.4 GR9")]
    // A period inside the pseudo-text of the statement it makes does not end that statement.
    [InlineData(2023, "REPL(4)ACE ==A. B== BY ==C. D==.", "a REPLACE statement", "§2023:7.2.4.4 GR9")]
    public void ReplaceResult_AStatementJoinedFromTheTextBesideTheMatch_IsIntroduced(int edition, string line, string what, string clause)
    {
        var (text, bag) = Run($" REPLACE ==(4)== BY ====.\n SHOW BEFORE\n {line}\n SHOW AFTER\n", edition);
        Rejects(bag, "COBOL2574", what);
        Rejects(bag, "COBOL2574", clause);
        Assert.Single(bag.Diagnostics);
        Assert.Equal(["BEFORE", "AFTER"], Shown(text));
    }

    [Fact] // A partial-word result joins too: the text-word "(" loses its one character and CO stands beside PY.
    public void ReplacingResult_APartialWordDeletedBetweenTwoWords_JoinsThem()
    {
        Copybook("bkin.cpy", " SHOW INNER\n");
        Copybook("bkpart.cpy", " CO(PY bkin.\n");
        var (_, copy) = Run(" COPY bkpart REPLACING LEADING ==(== BY ====.\n");
        Rejects(copy, "COBOL2574", "a COPY statement");
        var (_, replace) = Run(" REPLACE TRAILING ==(== BY ====.\n REPL(ACE OFF.\n");
        Rejects(replace, "COBOL2574", "a REPLACE statement");
    }

    [Theory] // The 2002 rule's other two results, joined; COBOL-85's rule names neither, and *> there is text.
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ReplacingResult_AJoinedCommentOrSourceFormatDirective_IsIntroduced(int edition)
    {
        Copybook("bkcm.cpy", " SHOW *(4)> \"B\"\n");
        Rejects(Run(" COPY bkcm REPLACING ==(4)== BY ====.\n", edition).Diags, "COBOL2574", "a comment");
        Rejects(Run(" REPLACE ==(4)== BY ====.\n SHOW *(4)> \"B\"\n", edition).Diags, "COBOL2574", "a comment");
        Copybook("bksf.cpy", " >(4)>SOURCE FORMAT IS FREE\n");
        Rejects(Run(" COPY bksf REPLACING ==(4)== BY ====.\n", edition).Diags, "COBOL2574", "a SOURCE FORMAT directive");
        Rejects(Run(" REPLACE ==(4)== BY ====.\n >(4)>SOURCE FORMAT IS FREE\n", edition).Diags, "COBOL2574", "a SOURCE FORMAT directive");
        Assert.DoesNotContain(Run(" REPLACE ==(4)== BY ====.\n SHOW *(4)> \"B\"\n", 85).Diags.Diagnostics, d => d.Code == "COBOL2574");
    }

    [Fact] // The letters of COPY and REPLACE that form no statement in the resultant text break nothing: part of a longer word, the
           // content of a literal, and for a COPY statement's action the REPLACE statement it may write.
    public void ReplacingResult_TheLettersThatFormNoStatement_AreLegal()
    {
        var (longer, bag) = Run(" REPLACE ==(4)== BY ==REPLACE==.\n SHOW X(4)Y\n");
        Clean(bag);
        Assert.Equal(["XREPLACEY"], Shown(longer));
        var (literal, bag2) = Run(" REPLACE ==(4)== BY ==\"COPY X. REPLACE OFF.\"==.\n SHOW (4)\n");
        Clean(bag2);
        Assert.Equal(["\"COPY X. REPLACE OFF.\""], Shown(literal));
        Copybook("bkrj.cpy", " REPL(4)ACE ==X1== BY ==A1==.\n SHOW X1\n");
        var (replace, bag3) = Run(" COPY bkrj REPLACING ==(4)== BY ====.\n");
        Clean(bag3);
        Assert.Equal(["A1"], Shown(replace));
    }

    [Fact] // §1985:XII.2.4 GR12 judges the text the COPY statement gives, both ways: the word COPY the action joins to a longer word
           // leaves no COPY statement, and one that only loses what bounded it (COPY. is a text-word before the parenthesis) is made.
    public void CopyResultAt85_IsJudgedInTheProducedText()
    {
        Copybook("bkaway.cpy", " SHOW COPY(4)-X\n");
        var (text, bag) = Run(" COPY bkaway REPLACING ==(4)== BY ====.\n", 85);
        Clean(bag);
        Assert.Equal(["COPY-X"], Shown(text));
        Copybook("bkdot.cpy", " COPY.(4) bkin.\n");
        Rejects(Run(" COPY bkdot REPLACING ==(4)== BY ====.\n", 85).Diags, "COBOL2574", "a COPY statement");
        Copybook("bkin.cpy", " SHOW INNER\n");
        Copybook("bkkept.cpy", " COPY bkin.\n SHOW X(4)\n");
        var (_, kept) = Run(" COPY bkkept REPLACING ==(4)== BY ====.\n", 85);
        Rejects(kept, "COBOL0900", "§1985:XII.2.4 GR12");
        Assert.DoesNotContain(kept.Diagnostics, d => d.Code == "COBOL2574");
    }

    [Fact] // §1985:XII.2.3 SR10: the word COPY in a comment-entry is part of the comment-entry, joined or not.
    public void CopyResultAt85_ACopyWordJoinedInACommentEntry_IsPartOfIt()
    {
        Copybook("bkauth.cpy", "       AUTHOR. CO(4)PY bkin.\n       DATA DIVISION.\n");
        var (_, bag) = Run(" IDENTIFICATION DIVISION.\n PROGRAM-ID. P.\n COPY bkauth REPLACING ==(4)== BY ====.\n", 85);
        Clean(bag);
    }

    [Fact] // §2023:7.2.3.4 GR12: a COPY inside library text shall not have a REPLACING phrase.
    public void NestedCopyWithReplacing_IsRejected()
    {
        Copybook("p6in.cpy", " 01 IN-A PIC X(2) VALUE \"IN\".\n");
        Copybook("p6out.cpy", " COPY p6in REPLACING ==IN-A== BY ==IN-B==.\n");
        var (_, bag) = Run(" COPY p6out.\n");
        Rejects(bag, "COBOL1640", "GR12");
        Copybook("p6ok.cpy", " COPY p6in.\n");
        var (text, bag2) = Run(" COPY p6ok.\n");
        Clean(bag2);
        Assert.Contains("IN-A", text);
    }
}
