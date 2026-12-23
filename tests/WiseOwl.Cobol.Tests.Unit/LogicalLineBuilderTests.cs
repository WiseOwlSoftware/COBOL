// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// THE §2023:6.5 LOGICAL-LINE BUILDER, one rule at a time, THE SAME CASE THROUGH BOTH REFERENCE FORMATS.
/// Fixed and free form each supply only a per-line classifier to ONE builder, so a continuation
/// rule is written once; a case that gives a different logical line in the two formats is a defect, which is why
/// each theory row below builds the fixed-form source and the free-form source from the same text lines and asserts
/// ONE expected result for both.
/// </summary>
public sealed class LogicalLineBuilderTests
{
    private static (MappedText Text, DiagnosticBag Bag) Normalize(string source, InitialReferenceFormat format, int std = 2023,
        bool permissive = false, bool ccvs = false, string file = "t.cob")
    {
        var bag = new DiagnosticBag();
        var gates = new ReferenceFormatDiagnostics(std, permissive, bag);
        return (LogicalLineConverter.NormalizeToFreeFormMapped(source, gates, file, format.InitialFixed(), out _, ccvs), bag);
    }

    /// <summary>The same program-text lines as a fixed-form source (sequence area, a space indicator, the text at
    /// column 8) or a free-form source (the text as written).</summary>
    private static string Lines(bool fixedForm, params string[] text)
        => string.Concat(text.Select((t, i) => (fixedForm ? $"{(i + 1) * 100:D6} " + t : t) + "\n"));

    private static InitialReferenceFormat Format(bool fixedForm) => fixedForm ? InitialReferenceFormat.Fixed : InitialReferenceFormat.Free;

    private static string[] Codes(DiagnosticBag bag) => bag.Diagnostics.Select(d => d.Code).ToArray();

    [Theory] // §2023:6.5 GR4 + 8): the floating indicator ends the line's program text before it; the continuation line's
             // content after its initial quotation symbol is appended to the latest logical line.
    [InlineData(true)]
    [InlineData(false)]
    public void FloatingContinuation_JoinsTheLiteral(bool fixedForm)
    {
        var (m, bag) = Normalize(Lines(fixedForm, "01 X PIC X(20) VALUE \"ABC\"-", "    \"DEF\"."), Format(fixedForm), std: 2002);
        Assert.Equal("01 X PIC X(20) VALUE \"ABCDEF\".", m.Text.Split('\n')[0]);
        Assert.Equal(1, m.Lines[0].Origin.Line);
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
    }

    [Theory] // §2023:6.5 GR4: trailing spaces BEFORE the indicator are literal content; "The continuation indicator may
             // optionally be followed by one or more spaces" (§2023:6.4.2).
    [InlineData(true)]
    [InlineData(false)]
    public void FloatingContinuation_KeepsSpacesBeforeTheIndicator_AndIgnoresSpacesAfterIt(bool fixedForm)
    {
        var (m, bag) = Normalize(Lines(fixedForm, "DISPLAY \"AB  \"-   ", "    \"CD\"."), Format(fixedForm), std: 2002);
        Assert.Equal("DISPLAY \"AB  CD\".", m.Text.Split('\n')[0]);
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
    }

    [Theory] // §2023:6.3.5 / §2023:6.4.2: comment lines and blank lines may be interspersed; their slots are kept, and the
             // continuation line still occupies no resultant line of its own.
    [InlineData(true)]
    [InlineData(false)]
    public void FloatingContinuation_SkipsCommentAndBlankLines(bool fixedForm)
    {
        string src = fixedForm
            ? "000100 DISPLAY \"AB\"-\n000200* a comment\n000300\n000400     \"CD\"-\n000500     \"EF\".\n000600     STOP RUN.\n"
            : "DISPLAY \"AB\"-\n*> a comment\n\n    \"CD\"-\n    \"EF\".\nSTOP RUN.\n";
        var (m, bag) = Normalize(src, Format(fixedForm), std: 2002);
        string[] lines = m.Text.Split('\n');
        Assert.Equal("DISPLAY \"ABCDEF\".", lines[0].Trim());
        Assert.Equal("", lines[1]);                     // the comment line's slot
        Assert.Equal("", lines[2]);                     // the blank line's slot
        Assert.Equal("STOP RUN.", lines[3].Trim());
        Assert.Equal(6, m.Lines[3].Origin.Line);               // the two continuation lines took no slot, the numbering is physical
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
    }

    [Theory] // §2023:6.2.3.1: the indicator's quotation symbol is the one that opened the literal; the other symbol is content.
    [InlineData("MOVE 'IT\"S'-", "    'OK' TO X.", "MOVE 'IT\"SOK' TO X.")]
    [InlineData("MOVE \"IT'S\"-", "    \"OK\" TO X.", "MOVE \"IT'SOK\" TO X.")]
    [InlineData("MOVE X\"4142\"-", "    \"43\" TO X.", "MOVE X\"414243\" TO X.")]
    [InlineData("MOVE B\"0101\"-", "    \"1111\" TO X.", "MOVE B\"01011111\" TO X.")]
    [InlineData("MOVE N\"AB\"-", "    \"CD\" TO X.", "MOVE N\"ABCD\" TO X.")]
    [InlineData("MOVE NX\"0041\"-", "    \"0042\" TO X.", "MOVE NX\"00410042\" TO X.")]
    public void FloatingContinuation_EveryLiteralKind_BothQuotationSymbols(string first, string second, string joined)
    {
        foreach (bool fixedForm in new[] { true, false })
        {
            var (m, bag) = Normalize(Lines(fixedForm, first, second), Format(fixedForm), std: 2002);
            Assert.Equal(joined, m.Text.Split('\n')[0]);
            Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
        }
    }

    [Theory] // A literal is a quotation symbol followed by a hyphen at the END of the line only: a hyphen with anything but
             // spaces after it is a closed literal (and a separator error of its own, COBOL2633, from a later stage).
    [InlineData(true)]
    [InlineData(false)]
    public void ClosedLiteralFollowedByHyphenAndText_IsNotAContinuationIndicator(bool fixedForm)
    {
        var (m, bag) = Normalize(Lines(fixedForm, "DISPLAY \"A\"- B."), Format(fixedForm), std: 2002);
        Assert.Equal("DISPLAY \"A\"- B.", m.Text.Split('\n')[0]);
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
    }

    /// <summary>One negative per rule: the source lines, and the diagnostic they must draw in BOTH formats (the fixed-form
    /// indicator column cases are separate, below).</summary>
    public static TheoryData<string, string, string, string> BothFormatsNegatives => new()
    {
        // §2023:6.2.3.2 SR6 / §2023:6.4.2 / §2023:6.5 GR8: the first nonblank character of the continuation line is not the opening quote.
        { "DISPLAY \"AB\"-", "    CD\".", "COBOL2684", "no quotation symbol" },
        { "DISPLAY \"AB\"-", "    'CD'.", "COBOL2684", "the other quotation symbol" },
        // §2023:6.3.7.3 / §2023:6.4.4.3: an inline comment on a line that holds a floating literal continuation indicator.
        { "DISPLAY \"AB\"- *> comment", "    \"CD\".", "COBOL2689", "comment after the indicator" },
    };

    [Theory]
    [MemberData(nameof(BothFormatsNegatives))]
    public void RuleViolations_AreDiagnosedByName_InBothFormats(string first, string second, string code, string why)
    {
        foreach (bool fixedForm in new[] { true, false })
        {
            var (m, bag) = Normalize(Lines(fixedForm, first, second), Format(fixedForm), std: 2002);
            Assert.True(Codes(bag).Contains(code), $"{code} ({why}), {(fixedForm ? "fixed" : "free")}: {string.Join(",", Codes(bag))}");
            Assert.StartsWith("DISPLAY \"ABCD", m.Text.Split('\n')[0]);   // still read as ONE logical line
        }
    }

    [Fact] // §2023:6.4.2: "At least one … of the literal content shall be specified on the continued line and on each continuation
           // line" — a free-form rule.
    public void FreeForm_ContinuationLineWithNoContent_IsDiagnosed()
    {
        Assert.Contains("COBOL2690", Codes(Normalize("DISPLAY \"AB\"-\n    \"\".\n", InitialReferenceFormat.Free, 2002).Bag));
        Assert.Contains("COBOL2690", Codes(Normalize("DISPLAY \"\"-\n    \"AB\".\n", InitialReferenceFormat.Free, 2002).Bag));
        Assert.DoesNotContain("COBOL2690", Codes(Normalize("DISPLAY \"AB\"-\n    \"\"\"\".\n", InitialReferenceFormat.Free, 2002).Bag));
    }

    [Fact] // §2023:6.2.3.2 SR5: a floating indicator on a line that holds the fixed continuation indicator.
    public void FloatingIndicator_OnAFixedContinuationLine_IsDiagnosed()
    {
        string open = "000100 DISPLAY \"" + new string('A', 56);
        Assert.Equal(72, open.Length);
        var (_, bag) = Normalize(open + "\n000200-    \"CD\"-\n000300     \"EF\".\n", InitialReferenceFormat.Fixed, 2002);
        Assert.Contains("COBOL2686", Codes(bag));
    }

    /// <summary>§2023:6.2.3.2 SR5 bars the floating indicator with "a fixed LITERAL continuation indicator" (kb/Work PB7780). A hyphen that
    /// continues a COBOL word, a separator, or the text after a literal that closed at margin R continues no literal
    /// (§2023:6.5 GR6b "otherwise"), so a literal written on its line may end in the floating indicator.</summary>
    [Theory]
    [InlineData("           DIS", "      -    PLAY \"CD\"-", "           DISPLAY \"CDEF\"")]
    [InlineData("           DISPLAY (", "      -    \"CD\"-", "           DISPLAY (\"CDEF\"")]
    [InlineData("           DISPLAY \"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA\"", "      -    & \"CD\"-", "           DISPLAY \"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA\"& \"CDEF\"")]
    public void FloatingIndicator_WhereTheHyphenContinuesNoLiteral_IsAccepted(string first, string second, string joined)
    {
        foreach (int std in new[] { 2002, 2014 })
        {
            var (m, bag) = Normalize(first + "\n" + second + "\n           \"EF\"\n", InitialReferenceFormat.Fixed, std);
            Assert.DoesNotContain("COBOL2686", Codes(bag));
            Assert.Equal(joined.Trim(), m.Text.Split('\n')[0].Trim());
        }
    }

    [Fact] // §2023:6.2.3.2 SR4: one form of continuation per literal — either order.
    public void LiteralContinuedWithBothForms_IsDiagnosed()
    {
        string open = "000100 DISPLAY \"" + new string('A', 56);
        var (_, floatingThenFixed) = Normalize("000100 DISPLAY \"AB\"-\n000200-    \"CD\".\n", InitialReferenceFormat.Fixed, 2002);
        Assert.Contains("COBOL2687", Codes(floatingThenFixed));
        // floating on line 1, a continuation line that ends open at margin R, then a hyphen line: the literal was
        // continued by the floating form, and now by the fixed one.
        string middle = "000200 \"" + new string('B', 64);
        Assert.Equal(72, middle.Length);
        var (_, viaMargin) = Normalize("000100 DISPLAY \"AB\"-\n" + middle + "\n000300-    \"CD\".\n", InitialReferenceFormat.Fixed, 2002);
        Assert.Contains("COBOL2687", Codes(viaMargin));
        Assert.DoesNotContain("COBOL2687", Codes(Normalize(open + "\n000200-    \"CD\".\n", InitialReferenceFormat.Fixed, 2002).Bag));
    }

    [Theory] // §2023:6.3.5 SR2: "National literals may be continued only with a floating literal continuation indicator."
    [InlineData("N\"", true)]
    [InlineData("NX\"", true)]
    [InlineData("\"", false)]
    [InlineData("B\"", false)]
    [InlineData("X\"", false)]
    public void NationalLiteral_FixedContinuation_IsDiagnosed(string opening, bool diagnosed)
    {
        string head = "000100 01 X PIC N(80) VALUE " + opening + new string('A', 72 - 28 - opening.Length);
        Assert.Equal(72, head.Length);
        var (_, bag) = Normalize(head + "\n000200-    \"CD\".\n", InitialReferenceFormat.Fixed, 2002);
        Assert.Equal(diagnosed, Codes(bag).Contains("COBOL2685"));
    }

    [Theory] // §2023:6.3.5 SR2: the join must not SPELL a multiple-character separator, invocation operator or indicator.
    [InlineData("000100     REPLACE =\n000200-    =A== BY ==B==.\n", "COBOL2688")]
    [InlineData("000100     INVOKE X :\n000200-    :M.\n", "COBOL2688")]
    [InlineData("000100     MOVE A TO X *\n000200-    > c\n", "COBOL2496")]
    public void MultipleCharacterToken_SplitAcrossTheJoin_IsDiagnosed(string src, string code)
        => Assert.Contains(code, Codes(Normalize(src, InitialReferenceFormat.Fixed, 2002).Bag));

    [Theory] // What a hyphen continuation breaks (kb/Work PB7946). §2002:6.2.4: "A COBOL word, literal, or picture character-string may be
             // broken", a word archaic (§2002:G.1 item 1); §2023:6.3.5 has no such sentence. An opening delimiter, never.
    [InlineData("MOVE X", "\"41\" TO A.", "COBOL2688", "COBOL2688")]   // an opening delimiter: §2023:8.3.5 SR5
    [InlineData("MOVE BX", "'41' TO A.", "COBOL2688", "COBOL2688")]
    [InlineData("MOVE n", "x\"0041\" TO A.", "COBOL2688", "COBOL2688")]
    [InlineData("MOVE BO", "X TO A.", "COBOL0903", "COBOL0902")]   // a COBOL word
    [InlineData("COMPUTE A = 3 *", "* 2.", "COBOL0903", "COBOL0902")]
    [InlineData("IF A <", "> B STOP RUN.", "COBOL0903", "COBOL0902")]
    [InlineData("MOVE 12", ".5 TO A.", null, "COBOL0902")]   // a numeric literal
    [InlineData("MOVE 1", "2 TO A.", null, "COBOL0902")]
    [InlineData("MOVE 1.5E", "+3 TO A.", null, "COBOL0902")]
    [InlineData("01 A PIC S9 VALUE -", "7.", null, "COBOL0902")]
    [InlineData("01 A PIC X", "(4).", null, "COBOL0902")]   // a PICTURE character-string
    [InlineData("01 A PICTURE IS Z,", "ZZ9.", null, "COBOL0902")]
    [InlineData("01 A PIC +", "9(3).", null, "COBOL0902")]
    [InlineData("MOVE E", "(2) TO A.", null, null)]   // nothing is broken
    [InlineData("COMPUTE A = (", "B + C).", null, null)]
    [InlineData("DISPLAY \"PIC X\"", "(1).", null, null)]
    [InlineData("MOVE A TO B.", "STOP RUN.", null, null)]
    [InlineData("SPECIAL-NAMES. CURRENCY SIGN IS \"E\" WITH PICTURE SYMBOL", "\"$\".", null, null)]
    public void HyphenContinuation_IsJudgedByTheElementItBreaks(string line, string continuation, string? at2002, string? at2023)
    {
        foreach (var (std, expected) in new[] { (2002, at2002), (2023, at2023) })
        {
            var (_, bag) = Normalize($"000100     {line}\n000200-    {continuation}\n", InitialReferenceFormat.Fixed, std);
            // The fixed continuation indicator is itself obsolete at 2023 (Annex F.2 item 4), a COBOL0903 of its own.
            string[] codes = [.. bag.Diagnostics.Where(d => !d.Message.Contains("the fixed continuation indicator", StringComparison.Ordinal)).Select(d => d.Code)];
            Assert.Equal(expected is null ? [] : [expected], codes);
        }
    }

    [Fact] // The words that make a PICTURE character-string may stand on earlier lines, past comment lines and blank lines.
    public void PictureStringBrokenAfterEarlierLines_IsReadAsOne()
        => Assert.Contains(Normalize("000100 01 A PIC\n000200* c\n000300        IS\n000400\n000500     9\n000600-    (3).\n", InitialReferenceFormat.Fixed).Bag.Diagnostics,
            d => d.Code == "COBOL0902" && d.Message.Contains("PICTURE character-string 9(3)", StringComparison.Ordinal));

    [Theory] // The letters are a word's, not a delimiter's: the join spells a word and a literal without its separator, which is
             // the separator rule's to report. COBOL-85 has no such delimiter, and Z" is one in no edition.
    [InlineData(2023, "COLUMN", "\"ab\"")]
    [InlineData(2023, "W-N", "\"ab\"")]
    [InlineData(2023, "ABX", "\"41\"")]
    [InlineData(2023, "Z", "\"ab\"")]
    [InlineData(2023, "5X", "\"41\"")]
    [InlineData(85, "N", "\"ab\"")]
    [InlineData(85, "X", "\"41\"")]
    [InlineData(2023, "N", "+ 1")]
    public void WordBeforeALiteral_IsNoSplitDelimiter(int std, string head, string next)
        => Assert.DoesNotContain("COBOL2688", Codes(Normalize($"000100     DISPLAY {head}\n000200-    {next}.\n", InitialReferenceFormat.Fixed, std).Bag));

    [Theory] // §2023:8.7.4: the invocation operator is "immediately preceded and followed by a separator space", and is a 2002 introduction;
             // two colons with text on both sides are two separators, the tags of a COPY REPLACING operand.
    [InlineData(2002, "X :", ": M", true)]
    [InlineData(2023, "X:", ": M", true)]
    [InlineData(2023, "X :", ":M", true)]
    [InlineData(2023, "==:A:", ":B:==", false)]
    [InlineData(85, "==:A:", ":B:==", false)]
    [InlineData(85, "X :", ": M", false)]
    public void TwoColons_AreASplitOperator_WhereAnOperatorCanStand(int std, string head, string next, bool diagnosed)
        => Assert.Equal(diagnosed, Codes(Normalize($"000100     {head}\n000200-    {next}\n", InitialReferenceFormat.Fixed, std).Bag).Contains("COBOL2688"));

    [Theory] // §2023:7.3.3 SR1: "A compiler directive shall be specified on one line"; COBOL-85 has no compiler directive.
    [InlineData(2002, ">>", "IF 1 = 1", true)]
    [InlineData(2023, ">>I", "F 1 = 1", true)]
    [InlineData(2002, ">", "> IF 1 = 1", false)]   // the indicator itself is split: COBOL2496, and no second message
    [InlineData(85, ">>", "IF 1 = 1", false)]
    public void Directive_SplitAcrossTheJoin_IsDiagnosedOnce(int std, string head, string next, bool diagnosed)
    {
        var (_, bag) = Normalize($"000100 {head}\n000200-    {next}\n", InitialReferenceFormat.Fixed, std);
        Assert.Equal(diagnosed ? 1 : 0, bag.Diagnostics.Count(d => d.Code == "COBOL2696"));
        if (diagnosed) Assert.Equal(1, bag.Diagnostics.Count(d => d.IsError));
    }

    [Theory] // "A blank line is one that contains only space characters between margin C and margin R" (§2023:6.3.6; §1985:IV.7.2.3 "blank from
             // margin C to margin R, inclusive"): the hyphen makes the line the continuation line of the literal, which has no quotation symbol.
    [InlineData(85), InlineData(2002), InlineData(2014), InlineData(2023)]
    public void HyphenOnlyLine_InALiteral_IsAContinuationLineWithoutItsQuotationSymbol(int std)
    {
        string open = "000100 DISPLAY \"" + new string('A', 72 - 16);
        Assert.Equal(72, open.Length);
        var (m, bag) = Normalize(open + "\n000200-\n000300-    \"CD\".\n", InitialReferenceFormat.Fixed, std);
        var error = Assert.Single(bag.Diagnostics, d => d.IsError);
        Assert.Equal(("COBOL2684", 2), (error.Code, error.Location?.Line + 1));
        Assert.Equal(open[7..] + "CD\".", m.Text.Split('\n')[0]);
        // the control: a blank line there is passed over
        Assert.DoesNotContain(Normalize(open + "\n000200\n000300-    \"CD\".\n", InitialReferenceFormat.Fixed, std).Bag.Diagnostics, d => d.IsError);
    }

    [Theory]
    [InlineData(2002), InlineData(2014), InlineData(2023)]
    public void HyphenOnlyLine_AfterAFloatingIndicator_IsAContinuationLineWithoutItsQuotationSymbol(int std)
    {
        var (_, bag) = Normalize("000100 DISPLAY \"AB\"-\n000200-\n000300      \"CD\".\n", InitialReferenceFormat.Fixed, std);
        var error = Assert.Single(bag.Diagnostics, d => d.IsError);
        Assert.Equal(("COBOL2684", 2), (error.Code, error.Location?.Line + 1));
        Assert.DoesNotContain(Normalize("000100 DISPLAY \"AB\"-\n000200\n000300      \"CD\".\n", InitialReferenceFormat.Fixed, std).Bag.Diagnostics, d => d.IsError);
    }

    [Theory] // no literal is open: the line's text, which is none, is appended, and the next continuation line continues the same logical line
    [InlineData("    DIS", "    PLAY A.", "    DISPLAY A.")]
    [InlineData("    MOVE 12", "    34 TO N.", "    MOVE 1234 TO N.")]
    [InlineData("    DISPLAY A", "    .", "    DISPLAY A.")]
    public void HyphenOnlyLine_OutsideALiteral_AddsNothing(string head, string next, string joined)
    {
        foreach (int std in new[] { 85, 2002, 2014 })
        {
            var (m, bag) = Normalize($"000100 {head}\n000200-\n000300-{next}\n", InitialReferenceFormat.Fixed, std);
            Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
            Assert.Equal(joined, m.Text.Split('\n')[0]);
        }
    }

    [Fact] // the continued line ended on its literal's quotation symbol: nothing on the hyphen-only line doubles it, so it closed the literal
    public void HyphenOnlyLine_AfterALiteralClosedAtMarginR_LeavesItClosed()
    {
        string closed = "000100 DISPLAY \"" + new string('A', 72 - 17) + "\"";
        Assert.Equal(72, closed.Length);
        var (m, bag) = Normalize(closed + "\n000200-\n000300-    .\n", InitialReferenceFormat.Fixed, 2002);
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
        Assert.Equal(closed[7..] + ".", m.Text.Split('\n')[0]);
    }

    [Theory] // The 2002 introduction gate (floating-literal-continuation-2002): fixed form only, once per compilation.
    [InlineData(true, 85, 1)]
    [InlineData(true, 2002, 0)]
    [InlineData(false, 85, 0)]   // free form is itself a 2002 introduction, reached below 2002 only through the extension
    public void FloatingContinuation_IntroductionGate(bool fixedForm, int std, int expected)
    {
        var (_, bag) = Normalize(Lines(fixedForm, "DISPLAY \"A\"-", "    \"B\".", "DISPLAY \"C\"-", "    \"D\"."), Format(fixedForm), std);
        Assert.Equal(expected, Codes(bag).Count(c => c == "COBOL0900"));
    }

    [Theory] // kb/Work R61 and PB7315, row debugging-line-removed-2014: the D indicator is the Nucleus's debugging line at 85, not
             // obsolete there (§1985:VI.7.1 p1; the obsolete list's item 18 names the Debug module alone), obsolete from 2002
             // (§2002:G.2 item 2; the warning COBOL0903), removed at 2014 (§2014:E.2 item 19; COBOL0902, an error strict, a
             // warning permissive) — once per compilation; the NIST S / Y debugging letters are the CCVS dialect and never gated.
    [InlineData(85, false, "D", false, null, false)]
    [InlineData(2002, false, "D", false, "COBOL0903", false)]
    [InlineData(2014, false, "D", false, "COBOL0902", true)]
    [InlineData(2023, false, "D", false, "COBOL0902", true)]
    [InlineData(2023, true, "D", false, "COBOL0902", false)]
    [InlineData(2023, false, "S", true, null, false)]
    [InlineData(2023, false, "Y", true, null, false)]
    public void DebuggingLine_EditionWindow(int std, bool permissive, string indicator, bool ccvs, string? code, bool isError)
    {
        var (m, bag) = Normalize("000100" + indicator + "    DISPLAY \"A\".\n000200" + indicator + "    DISPLAY \"B\".\n", InitialReferenceFormat.Fixed,
            std, permissive, ccvs);
        var found = bag.Diagnostics.Where(d => d.Code is "COBOL0902" or "COBOL0903").ToList();
        Assert.Equal(code is null ? 0 : 1, found.Count);                       // once per compilation
        if (code is not null)
        {
            Assert.Equal(code, found[0].Code);
            Assert.Equal(isError, found[0].IsError);
        }
        // A D line is CARRIED (DebuggingLineRewriter keeps it or hides it per source unit); the NIST S / Y
        // letters are excluded alternates: an empty line, whatever the SOURCE-COMPUTER paragraph says.
        if (indicator is "D") Assert.StartsWith(TextCarrier.DebugLine.Text, m.Text.Split('\n')[0]);
        else Assert.Equal("", m.Text.Split('\n')[0]);
    }

    [Theory] // ISO/IEC 1989:2002 6.1.2 (">>D debugging indicator - a debugging line when followed by at least
             // one space character"), 6.3.4, 6.1.2.1 SR7: the FLOATING debugging indicator heads a debugging line in BOTH
             // reference formats, preceded on its line only by spaces, and is carried exactly as the fixed D line is, the
             // indicator written as three spaces so that every later character keeps its column.
    [InlineData(true, 4, ">>D", 8)]
    [InlineData(true, 4, ">>d", 8)]
    [InlineData(false, 0, ">>D", 4)]
    [InlineData(false, 3, ">>D", 7)]
    public void FloatingDebuggingIndicator_IsADebuggingLine_InBothFormats(bool fixedForm, int indent, string indicator, int keptSpaces)
    {
        string line = new string(' ', indent) + indicator + " DISPLAY \"A\".";
        var (m, bag) = Normalize(Lines(fixedForm, "DISPLAY \"B\".", line, "STOP RUN."), Format(fixedForm), std: 2002);
        Assert.Equal(Carrier + new string(' ', keptSpaces) + "DISPLAY \"A\".", m.Text.Split('\n')[1]);
        Assert.Equal(2, m.Lines[1].Origin.Line);
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
    }

    [Fact] // a fixed-form program-text area is space-filled to margin R (DOC-A.1-157), so a bare >>D is followed by spaces there,
           // and a debugging line of spaces is a blank line (6.5 2)) whose slot holds the bare carrier
    public void FloatingDebuggingIndicator_AloneOnAFixedFormLine_IsABlankDebuggingLine()
    {
        var (m, bag) = Normalize("000100     >>D\n000200     STOP RUN.\n", InitialReferenceFormat.Fixed, 2002);
        Assert.Equal(Carrier, m.Text.Split('\n')[0]);
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
    }

    [Theory] // not an indicator: no space after it (>>DISPLAY is the 2023 directive), it ends a free-form line (no space follows),
             // or it is not the first character-string of the line (SR7)
    [InlineData(false, ">>D")]
    [InlineData(false, ">>DISPLAY \"A\"")]
    [InlineData(false, "DISPLAY >>D \"A\".")]
    [InlineData(false, ">> D DISPLAY \"A\".")]
    [InlineData(true, "    >>DISPLAY \"A\"")]
    [InlineData(true, "    DISPLAY >>D \"A\".")]
    public void FloatingDebuggingIndicator_OtherSpellings_AreNotDebuggingLines(bool fixedForm, string line)
    {
        var (m, _) = Normalize(Lines(fixedForm, line), Format(fixedForm), std: 2002);
        Assert.DoesNotContain(Carrier, m.Text);
    }

    [Theory] // the facility's window (kb/Work R61) with the floating indicators' introduction: >>D is rejected below 2002
             // (COBOL0900, an error on both axes), obsolete at 2002 (COBOL0903), removed at 2014 (COBOL0902), once per compilation
    [InlineData(85, false, "COBOL0900", true)]
    [InlineData(85, true, "COBOL0900", true)]
    [InlineData(2002, false, "COBOL0903", false)]
    [InlineData(2014, false, "COBOL0902", true)]
    [InlineData(2014, true, "COBOL0902", false)]
    [InlineData(2023, false, "COBOL0902", true)]
    public void FloatingDebuggingIndicator_EditionWindow(int std, bool permissive, string code, bool isError)
    {
        var (m, bag) = Normalize("DISPLAY \"A\".\n>>D DISPLAY \"B\".\n  >>D DISPLAY \"C\".\n", InitialReferenceFormat.Free, std, permissive);
        var found = bag.Diagnostics.Where(d => d.Code is "COBOL0900" or "COBOL0902" or "COBOL0903").ToList();
        Assert.Single(found);
        Assert.Equal(code, found[0].Code);
        Assert.Equal(isError, found[0].IsError);
        Assert.Equal((1, 0), (found[0].Location!.Value.Line, found[0].Location!.Value.Column));   // 0-based: the first indicator, line 2, column 1
        Assert.StartsWith(Carrier, m.Text.Split('\n')[1]);                          // carried at every edition: the gate reports, it never drops
    }

    [Theory] // 2002 6.1.2.1 SR8: "A floating debugging indicator shall not be specified on a line that contains a fixed debugging
             // indicator or a fixed continuation indicator" - COBOL5770, at the indicator; the line is then read as its fixed
             // indicator says
    [InlineData("D")]
    [InlineData("-")]
    public void FloatingDebuggingIndicator_OnAFixedIndicatorLine_IsRefused(string fixedIndicator)
    {
        var (_, bag) = Normalize("000100     DISPLAY \"A\".\n000200" + fixedIndicator + "    >>D DISPLAY \"B\".\n", InitialReferenceFormat.Fixed, 2002);
        var d = Assert.Single(bag.Diagnostics, x => x.Code == "COBOL5770");
        Assert.Equal((1, 11), (d.Location!.Value.Line, d.Location!.Value.Column));
        Assert.True(d.IsError);
    }

    [Theory] // SR8 is a 2002 rule: COBOL-85 has no floating debugging indicator, so a D line (a comment line) or a
             // continuation line whose text begins >>D is legal there and draws no COBOL5770
    [InlineData("D")]
    [InlineData("-")]
    public void FloatingDebuggingIndicator_OnAFixedIndicatorLine_AtCobol85_IsNotRefused(string fixedIndicator)
    {
        var (_, bag) = Normalize("000100     DISPLAY \"A\".\n000200" + fixedIndicator + "    >>D DISPLAY \"B\".\n", InitialReferenceFormat.Fixed, 85);
        Assert.DoesNotContain(bag.Diagnostics, x => x.Code == "COBOL5770");
    }

    [Theory] // 2002 7.2.2 SR8 d): a compiler directive shall not be specified on a debugging line - COBOL8092, at the directive
             // indicator (0-based column), for the fixed D line and the floating >>D spelling in either format; a 2002 rule only
    [InlineData("000200D>>DEFINE VV AS 1\n", InitialReferenceFormat.Fixed, 2002, 7, true)]
    [InlineData("000200D  >>DEFINE VV AS 1\n", InitialReferenceFormat.Fixed, 2002, 9, true)]
    [InlineData("000200 >>D >>DEFINE VV AS 1\n", InitialReferenceFormat.Fixed, 2002, 11, true)]
    [InlineData(">>D >>DEFINE VV AS 1\n", InitialReferenceFormat.Free, 2002, 4, true)]
    [InlineData("000200D>>DEFINE VV AS 1\n", InitialReferenceFormat.Fixed, 2014, 7, false)]
    [InlineData("000200D>>DEFINE VV AS 1\n", InitialReferenceFormat.Fixed, 85, 7, false)]
    [InlineData("000200D    DISPLAY \"B\".\n", InitialReferenceFormat.Fixed, 2002, 7, false)]
    public void DirectiveOnADebuggingLine_IsRefusedAt2002(string line, InitialReferenceFormat format, int std, int column, bool refused)
    {
        var (_, bag) = Normalize((format == InitialReferenceFormat.Fixed ? "000100     DISPLAY \"A\".\n" : "DISPLAY \"A\".\n") + line, format, std);
        if (!refused)
        {
            Assert.DoesNotContain(bag.Diagnostics, x => x.Code == "COBOL8092");
            return;
        }
        var d = Assert.Single(bag.Diagnostics, x => x.Code == "COBOL8092");
        Assert.Equal((1, column), (d.Location!.Value.Line, d.Location!.Value.Column));
        Assert.True(d.IsError);
    }

    [Fact] // a fixed-form line with the space indicator is the legal home of >>D: no COBOL5770
    public void FloatingDebuggingIndicator_OnASpaceIndicatorLine_IsNotRefused()
    {
        var (_, bag) = Normalize("000100     >>D DISPLAY \"A\".\n", InitialReferenceFormat.Fixed, 2002);
        Assert.DoesNotContain(bag.Diagnostics, x => x.Code == "COBOL5770");
    }

    [Fact] // the floating spelling between the parts of a continued literal is refused (COBOL3473) by the conversion itself, with or
           // without WITH DEBUGGING MODE (§2002:6.4 p1, §2002:6.3.4 p3), at the INDICATOR's column - column 1 here, not the fixed
           // indicator column 7 - and the literal is read past it, so the one fault is one error
    public void FloatingDebuggingIndicator_BetweenLiteralParts_IsDiagnosedAtItsOwnColumn()
    {
        var bag = new DiagnosticBag();
        var gates = new ReferenceFormatDiagnostics(2002, permissive: false, bag);
        var m = LogicalLineConverter.NormalizeToFreeFormMapped("MOVE \"AB\"-\n>>D DISPLAY \"X\".\n    \"CD\" TO V.\n", gates, "t.cob", false, out _, false);
        Assert.Equal("MOVE \"ABCD\" TO V.", m.Text.Split('\n')[0]);
        gates.OnSourceDebuggingLines([m.Lines[1].Origin]);                          // the mode adds no second report
        var d = Assert.Single(bag.Diagnostics, x => x.IsError);
        Assert.Equal("COBOL3473", d.Code);
        Assert.Equal((1, 0), (d.Location!.Value.Line, d.Location!.Value.Column));
    }

    [Theory] // the comment-entry paragraph HEADER stays program text (with its terminating period
             // written explicitly) and only the comment-entry is discarded — at every edition, so the one removal gate sees
             // a fixed-form paragraph as it sees a free-form one.
    [InlineData("AUTHOR")]
    [InlineData("INSTALLATION")]
    [InlineData("DATE-WRITTEN")]
    [InlineData("DATE-COMPILED")]
    [InlineData("SECURITY")]
    [InlineData("REMARKS")]
    public void CommentEntryParagraph_KeepsItsHeader(string word)
    {
        string src = "000100 IDENTIFICATION DIVISION.\n000200 PROGRAM-ID. P.\n000300 " + word + ". FIRST \"LINE,\n"
                   + "000400     SECOND LINE. WITH A PERIOD\n000500     AND A THIRD LINE\n000600 PROCEDURE DIVISION.\n";
        var (m, bag) = Normalize(src, InitialReferenceFormat.Fixed, 85);
        string[] lines = m.Text.Split('\n');
        Assert.Equal(word + ". .", lines[2]);
        Assert.Equal(["", ""], lines[3..5]);
        Assert.Equal("PROCEDURE DIVISION.", lines[5].Trim());
        Assert.Empty(bag.Diagnostics);
    }

    [Theory] // §1985:VI.3.2.1.2 SR1: "The continuation of the comment-entry by the use of the hyphen in the
             // indicator area is not permitted" — COBOL7165 at the hyphen line (column 7), the entry still discarded.
    [InlineData("AUTHOR")]
    [InlineData("DATE-COMPILED")]
    [InlineData("SECURITY")]
    public void CommentEntryContinuedByAHyphen_IsRefused(string word)
    {
        string src = "000100 IDENTIFICATION DIVISION.\n000200 PROGRAM-ID. P.\n000300 " + word + ". A NAME BROKEN IN THE MIDDLE OF A WO\n"
                   + "000400-    RD.\n000500 PROCEDURE DIVISION.\n";
        var (m, bag) = Normalize(src, InitialReferenceFormat.Fixed, 85);
        var error = Assert.Single(bag.Diagnostics);
        Assert.Equal("COBOL7165", error.Code);
        Assert.Equal((3, 6), (error.Location!.Value.Line, error.Location!.Value.Column));   // 0-based: line 4, the indicator column 7
        Assert.Equal("", m.Text.Split('\n')[3]);                              // the entry is still discarded
    }

    [Fact] // The hyphen of a free-form line is no indicator: a free-form comment-entry has none to continue (D-CE1).
    public void CommentEntry_InFreeForm_HasNoHyphenIndicator()
    {
        var (_, bag) = Normalize("IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\nAUTHOR. A NAME.\n- AND SO ON\nPROCEDURE DIVISION.\n",
            InitialReferenceFormat.Free, 85);
        Assert.DoesNotContain("COBOL7165", bag.Diagnostics.Select(d => d.Code));
    }

    [Theory] // §1985:III "A reserved word, followed by the separator period" and §1985:IV.2.1.6: a fixed-form
             // comment-entry paragraph header with no separator period is COBOL7166 at its word; a period after spaces, or a header
             // alone on its line, is a header; a period glued to the entry's first word is no separator period.
    [InlineData("AUTHOR JOHN SMITH.", true)]
    [InlineData("AUTHOR", true)]
    [InlineData("AUTHOR.JOHN SMITH.", true)]
    [InlineData("AUTHOR. JOHN SMITH.", false)]
    [InlineData("AUTHOR .", false)]
    [InlineData("AUTHOR.", false)]
    public void FixedFormCommentEntryHeader_NeedsItsSeparatorPeriod(string header, bool refused)
    {
        string src = "000100 IDENTIFICATION DIVISION.\n000200 PROGRAM-ID. P.\n000300 " + header + "\n000400 PROCEDURE DIVISION.\n";
        var (m, bag) = Normalize(src, InitialReferenceFormat.Fixed, 85);
        Assert.Equal(refused ? ["COBOL7166"] : [], bag.Diagnostics.Select(d => d.Code).ToArray());
        Assert.Equal("AUTHOR. .", m.Text.Split('\n')[2].Trim());   // the paragraph is written whole either way: the parse recovers
    }

    [Fact] // D-CE1: in free form (GnuCOBOL 3.2's -free reading, WiseOwl's extension at 85) the header's period is optional.
    public void FreeFormCommentEntryHeader_PeriodIsOptional()
    {
        var (_, bag) = Normalize("IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\nAUTHOR Pat O'Brien.\nPROCEDURE DIVISION.\n",
            InitialReferenceFormat.Free, 85);
        Assert.Empty(bag.Diagnostics);
    }

    [Theory] // library text is converted in the division its COPY statement stands in — in a PROCEDURE
             // DIVISION a paragraph named REMARKS is program text (§2023:6.5 GR5), in an IDENTIFICATION DIVISION it is the
             // comment-entry paragraph.
    [InlineData(true, "REMARKS. .", "")]
    [InlineData(false, "REMARKS.", "DISPLAY \"X\".")]
    public void LibraryText_IsConvertedInTheDivisionItsCopyStatementStandsIn(bool inIdentification, string header, string body)
    {
        var m = LogicalLineConverter.NormalizeToFreeFormMapped("000100 REMARKS.\n000200     DISPLAY \"X\".\n", new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "b.cpy",
            initialFixed: true, out _, startsInIdentificationDivision: inIdentification);
        string[] lines = m.Text.Split('\n');
        Assert.Equal(header, lines[0]);
        Assert.Equal(body, lines[1].Trim());
    }

    [Theory] // §2023:7.3.3 SR1: a compiler directive is specified on ONE line, so a continuation line after a
             // directive line — fixed hyphen, or the line after a floating literal indicator — is diagnosed (COBOL2696),
             // NOT joined: the directive keeps what its own line says and the line takes a discarded slot.
    [InlineData(true, ">>DEFINE XX AS \"AB\"-", "    \"CD\"")]
    [InlineData(false, ">>DEFINE XX AS \"AB\"-", "    \"CD\"")]
    [InlineData(true, ">>DISPLAY \"AB\"-", "    \"CD\"")]
    [InlineData(false, ">>IF XX = \"AB\"-", "    \"CD\"")]
    [InlineData(false, ">>EVALUATE \"AB\"-", "    \"CD\"")]
    public void FloatingContinuation_AfterADirectiveLine_IsDiagnosedAndNotJoined(bool fixedForm, string directive, string next)
    {
        var (m, bag) = Normalize(Lines(fixedForm, directive, next, "DISPLAY X."), Format(fixedForm), std: 2023);
        string[] lines = m.Text.Split('\n');
        Assert.Equal(directive[..^2], lines[0].Trim());   // §2023:6.5 GR4: the program text ends before the indicator ("-)
        Assert.Equal("", lines[1]);                       // the continuation line took a discarded slot
        Assert.Equal("DISPLAY X.", lines[2].Trim());
        Assert.Single(bag.Diagnostics, d => d.Code == "COBOL2696" && d.Location!.Value.Line == 1);
    }

    [Theory] // the fixed-form hyphen in column 7, with an interspersed comment line (never a join target), and a
             // directive that is not the latest logical line any more (a hyphen after PROGRAM TEXT is still joined).
    [InlineData(">>DEFINE XX AS \"AB\"", "      -    \"CD\"", true)]
    [InlineData(">>DISPLAY \"A\"", "      -    ZZZ QQQ", true)]
    [InlineData("DISPLAY \"AB", "      -    \"CD\".", false)]
    public void FixedContinuation_AfterADirectiveLine_IsDiagnosedAndNotJoined(string head, string continuation, bool directive)
    {
        string src = "000100 " + head + "\n000200* between\n" + continuation + "\n000400     STOP RUN.\n";
        var (m, bag) = Normalize(src, InitialReferenceFormat.Fixed, std: 2023);
        string[] lines = m.Text.Split('\n');
        Assert.Equal(directive, bag.Diagnostics.Any(d => d.Code == "COBOL2696"));
        if (directive) Assert.Equal(head, lines[0].Trim());   // not extended
        else
        {
            Assert.StartsWith("DISPLAY \"AB", lines[0].Trim());   // §2023:6.5 GR6a: joined, the continued line space-filled to margin R
            Assert.EndsWith("CD\".", lines[0].Trim());
        }
    }

    [Fact] // the division state crosses a SOURCE FORMAT segment boundary: a fixed segment that follows a free one is read
           // in the division the text had reached, not reset to the identification division
    public void DivisionState_IsCarriedAcrossFixedSegments()
    {
        string src = "000100 PROCEDURE DIVISION.\n       >>SOURCE FORMAT FREE\nDISPLAY \"A\".\n>>SOURCE FORMAT FIXED\n000200 REMARKS.\n"
                   + "000300     DISPLAY \"B\".\n";
        var m = LogicalLineConverter.NormalizeToFreeFormMapped(src, new ReferenceFormatDiagnostics(2023, false, new DiagnosticBag()), "t.cob", InitialReferenceFormat.Fixed);
        string[] lines = m.Text.Split('\n');
        Assert.Equal("REMARKS.", lines[4]);              // a procedure paragraph: kept as written, with its body
        Assert.Equal("DISPLAY \"B\".", lines[5].Trim());
    }

    [Fact] // ONE ReferenceFormatDiagnostics serves the main source and its library text, sited at each
           // file — a once-per-compilation gate fires once, a syntax rule is reported at the copybook's own file and line.
    public void OneGatesInstance_ServesEveryFile_SitedAtTheFileThatBrokeTheRule()
    {
        var bag = new DiagnosticBag();
        var gates = new ReferenceFormatDiagnostics(2023, false, bag);
        string hyphen = "000100     MOVE 1 TO X\n000200-    .\n";
        LogicalLineConverter.NormalizeToFreeFormMapped(hyphen, gates, "main.cob", InitialReferenceFormat.Fixed);
        LogicalLineConverter.NormalizeToFreeFormMapped(hyphen + "000300     MOVE A TO X*> c\n", gates, "book.cpy",
            InitialReferenceFormat.Fixed);
        Assert.Single(bag.Diagnostics, d => d.Code == "COBOL0903");           // the first use, in the main source
        var unseparated = Assert.Single(bag.Diagnostics, d => d.Code == "COBOL2495");
        Assert.Equal("book.cpy", unseparated.Location!.Value.FileName);
        Assert.Equal(2, unseparated.Location!.Value.Line);                              // 0-based: physical line 3 of the copybook
    }

    // ── a fixed-form debugging line (indicator D) and the continuation of a literal ──────────────
    // The line is CARRIED (DebuggingLineRewriter keeps or hides it per source unit, after this walk), so the walk reads it
    // so that both readings agree on every other line: docs/CONFORMANCE.md D-DEBUG.

    private static readonly string Carrier = TextCarrier.DebugLine.Text;

    /// <summary>A fixed-form line whose program text <paramref name="prefix"/> ends inside an open literal that runs to
    /// margin R (position 72), filled with <paramref name="fill"/> — the shape that REQUIRES a continuation line.</summary>
    private static string ToMarginR(string sequence, string indicator, string prefix, char fill)
        => sequence + indicator + prefix + new string(fill, 65 - prefix.Length);

    [Fact] // §2023:6.3.5 SR2 "Comment lines and blank lines may be interspersed among lines containing the parts of a literal": a
           // debugging line is a comment line unless the program says WITH DEBUGGING MODE, so the continuation line after it
           // continues the literal the line BEFORE it left open (GnuCOBOL: the same, without -fdebugging-line).
    public void DebuggingLine_BetweenTheParts_OfAContinuedLiteral_LeavesTheContinuationToTheLiteral()
    {
        const string prefix = "    MOVE \"";
        string src = ToMarginR("000100", " ", prefix, 'A') + "\n000200D    DISPLAY \"X\".\n000300-    \"TAIL\" TO V.\n000400     STOP RUN.\n";
        var (m, bag) = Normalize(src, InitialReferenceFormat.Fixed, 85);
        string[] lines = m.Text.Split('\n');
        Assert.Equal(prefix + new string('A', 65 - prefix.Length) + "TAIL\" TO V.", lines[0]);   // the literal, whole
        Assert.Equal(Carrier + "    DISPLAY \"X\".", lines[1]);    // the debugging line keeps a line of its own, after the one it interrupted
        Assert.Equal("    STOP RUN.", lines[2]);
        Assert.Equal([1, 2, 4], m.Lines.Select(o => o.Origin.Line).Take(3).ToArray());
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
    }

    [Theory] // the line after a floating literal continuation indicator that is no comment or blank line is the continuation line
             // (§2002:6.2.4 p5), and a debugging line is neither when the parts are joined (§2002:6.4 p1): the errors stand at the debugging line
             // (physical line 2), and the line after it, when it does not begin with the quotation symbol, is a new logical line
    [InlineData("    DISPLAY \"X\".", "    \"CD\".", "    DISPLAY \"ABCD\".", null, "COBOL3473")]
    [InlineData("    \"CD\"", "    STOP RUN.", "    DISPLAY \"ABCD\"", "    STOP RUN.", "COBOL3473")]
    [InlineData("    DISPLAY \"X\".", "    STOP RUN.", "    DISPLAY \"AB", "    STOP RUN.", "COBOL3473 COBOL2684")]
    public void DebuggingLine_AfterAFloatingContinuationIndicator_IsRefusedAtItsOwnLine(string debugging, string next, string literalLine,
        string? nextLine, string codes)
    {
        string src = $"000100     DISPLAY \"AB\"-\n000200D{debugging}\n000300 {next}\n";
        var (m, bag) = Normalize(src, InitialReferenceFormat.Fixed, 2002);
        string[] lines = m.Text.Split('\n');
        Assert.Equal(literalLine, lines[0]);
        Assert.Equal(Carrier, lines[1]);
        if (nextLine is not null) Assert.Equal(nextLine, lines[2]);
        var errors = bag.Diagnostics.Where(d => d.IsError).ToList();
        Assert.Equal(codes.Split(' '), errors.Select(d => d.Code));
        Assert.All(errors, d => Assert.Equal(1, d.Location!.Value.Line));   // 0-based: line 2
    }

    [Theory] // a literal left open for the fixed continuation indicator: the debugging line is refused when the literal goes on past it,
             // and is a line of its own when nothing continues the literal (which the lexer then reports as not closed)
    [InlineData("-    \"TAIL\" TO V.", true)]
    [InlineData("     STOP RUN.", false)]
    public void DebuggingLine_AfterAnOpenLiteral_IsRefusedWhenAContinuationLineFollows(string next, bool refused)
    {
        string src = ToMarginR("000100", " ", "    MOVE \"", 'A') + "\n000200D    DISPLAY \"X\".\n000300" + next + "\n";
        var (m, bag) = Normalize(src, InitialReferenceFormat.Fixed, 2002);
        Assert.Equal(refused ? Carrier : Carrier + "    DISPLAY \"X\".", m.Text.Split('\n')[1]);
        Assert.Equal(refused ? ["COBOL3473"] : [], bag.Diagnostics.Where(d => d.IsError).Select(d => d.Code));
    }

    [Theory] // the literal of a DEBUGGING line that a floating indicator continues is continued by the next debugging line, so the line
             // after them is a new logical line; both lines are comment without WITH DEBUGGING MODE and refused with it (§2002:6.4 GR5)
    [InlineData(false)]
    [InlineData(true)]
    public void DebuggingLine_ContinuesTheLiteralOfADebuggingLine(bool isSource)
    {
        var bag = new DiagnosticBag();
        var gates = new ReferenceFormatDiagnostics(2002, permissive: false, bag);
        var m = LogicalLineConverter.NormalizeToFreeFormMapped(
            "000100D    DISPLAY \"AB\"-\n000200D    \"CD\".\n000300     STOP RUN.\n", gates, "t.cob", true, out _, false);
        Assert.Equal([Carrier + "    DISPLAY \"ABCD\".", Carrier, "    STOP RUN."], m.Text.Split('\n').Take(3));
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
        gates.OnSourceDebuggingLines(isSource ? m.Lines.Take(2).Select(l => l.Origin) : []);
        Assert.Equal(isSource ? ["COBOL3473"] : [], bag.Diagnostics.Where(d => d.IsError).Select(d => d.Code));
    }

    [Fact] // a literal left open BY the debugging line itself is that line's: its continuation line continues it ("continuation
           // of debugging lines is permitted"), and the open literal is tracked like any source line's
    public void DebuggingLine_ContinuedLiteral_ContinuesTheDebuggingLine()
    {
        const string prefix = "    DISPLAY \"";
        string src = ToMarginR("000100", "D", prefix, 'C') + "\n000200-    \"DD\".\n000300     STOP RUN.\n";
        var (m, bag) = Normalize(src, InitialReferenceFormat.Fixed, 85);
        string[] lines = m.Text.Split('\n');
        Assert.Equal(Carrier + prefix + new string('C', 65 - prefix.Length) + "DD\".", lines[0]);
        Assert.Equal("    STOP RUN.", lines[1]);
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
    }

    [Theory] // the walk cannot know whether the debugging line is a comment (no WITH DEBUGGING MODE) or
             // source, so it NOTES the line it passed over, and the line is diagnosed (COBOL3473) only when the rewriter
             // reports it as source - a source line is outside §2023:6.3.5 SR2: only comment lines and blank lines may be there.
    [InlineData(false, false)]
    [InlineData(true, true)]
    public void DebuggingLine_PassedOverInALiteral_IsDiagnosedOnlyWhenItIsSource(bool isSource, bool diagnosed)
    {
        const string prefix = "    MOVE \"";
        string src = ToMarginR("000100", " ", prefix, 'A') + "\n000200D    DISPLAY \"X\".\n000300-    \"TAIL\" TO V.\n";
        var bag = new DiagnosticBag();
        var gates = new ReferenceFormatDiagnostics(85, permissive: false, bag);
        var m = LogicalLineConverter.NormalizeToFreeFormMapped(src, gates, "t.cob", true, out _, false);
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);            // the walk itself reports nothing
        var debuggingLine = m.Lines[1].Origin;                              // the logical line the debugging line kept (physical line 2)
        Assert.Equal(2, debuggingLine.Line);
        gates.OnSourceDebuggingLines(isSource ? new[] { debuggingLine } : Array.Empty<SourceOrigin>());
        var d = bag.Diagnostics.Where(x => x.Code == "COBOL3473").ToArray();
        Assert.Equal(diagnosed ? 1 : 0, d.Length);
        if (diagnosed) Assert.Equal((1, 6), (d[0].Location!.Value.Line, d[0].Location!.Value.Column));   // 0-based: line 2, the indicator column
    }

    [Fact] // a debugging line the walk did NOT pass over (no literal awaits its continuation) is never diagnosed, source or not
    public void DebuggingLine_OutsideALiteral_IsNeverDiagnosed()
    {
        var bag = new DiagnosticBag();
        var gates = new ReferenceFormatDiagnostics(85, permissive: false, bag);
        var m = LogicalLineConverter.NormalizeToFreeFormMapped("000100     STOP RUN.\n000200D    DISPLAY \"X\".\n", gates, "t.cob", true, out _, false);
        gates.OnSourceDebuggingLines([m.Lines[1].Origin]);
        Assert.DoesNotContain(bag.Diagnostics, d => d.Code == "COBOL3473");
    }

    [Fact] // a debugging line after a line that needs no continuation is the latest logical line: its continuation is its own
    public void DebuggingLine_ThenAContinuationLine_ContinuesTheDebuggingLine()
    {
        string src = "000100     MOVE A TO\n000200D    B\n000300-    C.\n";
        var (m, _) = Normalize(src, InitialReferenceFormat.Fixed, 85);
        string[] lines = m.Text.Split('\n');
        Assert.Equal("    MOVE A TO", lines[0]);
        Assert.Equal(Carrier + "    BC.", lines[1]);
    }

    [Fact] // a debugging line of spaces is a blank line (§2023:6.5 GR2): never the join target, its slot the BARE carrier
    public void DebuggingLine_OfSpaces_IsABlankLine()
    {
        string src = "000100     MOVE A TO X\n000200D\n000300-    Y.\n";
        var (m, _) = Normalize(src, InitialReferenceFormat.Fixed, 85);
        string[] lines = m.Text.Split('\n');
        Assert.Equal("    MOVE A TO XY.", lines[0]);
        Assert.Equal(Carrier, lines[1]);
    }
}
