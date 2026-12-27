// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The COMPOSITION validator's own behaviour: the §2023:13.18.40.3 rules it enforces and — the half
/// that matters more — the legal shapes it must never reject. The conformance corpus proves the same facts end to
/// end; these run at the unit boundary so a refactor that stops CALLING the validator, or one that widens a
/// prohibition by a symbol, fails in seconds rather than in the battery.
/// </summary>
public sealed class PictureCompositionTests
{
    private static string[] Diagnose(string picture, bool blankWhenZero = false, bool decimalComma = false)
    {
        var ed = new EditionContext(EditionInfo.Of(2023));
        PictureAnalyzer.Analyze(picture, Usage.Display, ed, "data item 'T'", blankWhenZero: blankWhenZero,
            decimalPointIsComma: decimalComma);
        return ed.Diagnostics.ToArray();
    }

    [Theory]
    // SR16 — a continuous string of 'P's at the leftmost or rightmost digit positions
    [InlineData("9P9")]
    [InlineData("PP9PP")]
    // SR17 / SR20 — 'P' and 'V' are each mutually exclusive with the decimal separator
    [InlineData("PP99.99")]
    [InlineData("9V9.9")]
    // SR18 — 'S' shall be the first symbol
    [InlineData("9S9")]
    [InlineData("999S")]
    // SR19 — 'V' adjacent to the 'P' string
    [InlineData("9V9PP")]
    // SR21 — 'Z' and '*'
    [InlineData("ZZ**9")]
    // SR23 — the editing sign control symbols are mutually exclusive
    [InlineData("+999CR")]
    // SR24 — one FIXED currency symbol, one FIXED editing sign control symbol
    [InlineData("+999+")]
    [InlineData("$999$")]
    // SR12 b — the once-only set
    [InlineData("9V9V9")]
    [InlineData("99.99.99")]
    [InlineData("999CRCR")]
    // SR12 a — a character-string with no digit position and no character position
    [InlineData("BBB")]
    [InlineData("+")]
    public void ACompositionViolation_IsCOBOL1934(string picture)
        => Assert.Contains(Diagnose(picture), d => d.Contains("COBOL1934"));

    [Theory]
    // Table 10 blanks: no '9' before a zero-suppression symbol; no 'A'/'X' before 'V'; nothing after CR/DB;
    // a lone sign or currency symbol that is neither leftmost nor rightmost (SR25 / SR26 without a rule of
    // their own); two floating strings (SR27); a 'V' contradicting a trailing 'P' string's implied point.
    [InlineData("9ZZ")]
    [InlineData("XV9")]
    [InlineData("99CR99")]
    [InlineData("9+9")]
    [InlineData("9$9")]
    [InlineData("++$$$")]
    [InlineData("99VPP")]
    // a floating string across the implied point represents EVERY numeric position (kb/Work PB7860)
    [InlineData("$$V$9")]
    [InlineData("$$9V$")]
    [InlineData("++V++$")]
    public void APrecedenceViolation_IsCOBOL1935(string picture)
        => Assert.Contains(Diagnose(picture), d => d.Contains("COBOL1935"));

    [Theory]
    // SR22 — neither 'S' nor '*' beside a BLANK WHEN ZERO clause. The 'S' leg was worse than unenforced: the
    // numeric-edited promotion required !signed, so the clause was silently DISCARDED.
    [InlineData("***9")]
    [InlineData("S9(5)")]
    public void BlankWhenZeroWithSOrAsterisk_IsCOBOL1934(string picture)
        => Assert.Contains(Diagnose(picture, blankWhenZero: true), d => d.Contains("COBOL1934"));

    [Theory]
    // ⛔ THE HALF THAT MATTERS MORE. A prohibition written one symbol too wide rejects LEGAL source, which is
    // worse than the under-rejection it replaces; these are the shapes the standard permits.
    [InlineData("ZZ9")] [InlineData("99PP")] [InlineData("PP99")] [InlineData("S999")]
    [InlineData("99PPV")] [InlineData("VPP99")] [InlineData("***9")] [InlineData("$999+")]
    [InlineData("$$$9.99")] [InlineData("+$$99")] [InlineData("999$+")] [InlineData("++")]
    [InlineData("999.99CR")] [InlineData("ZZZ,ZZ9.99")] [InlineData("XXBXX")] [InlineData("9,999")]
    [InlineData("-999")] [InlineData("999-")] [InlineData("9V9")] [InlineData("$$$$PP")]
    [InlineData("S9(5)V99")] [InlineData("X(120)")] [InlineData("$**.99")] [InlineData("$99.99CR")]
    [InlineData("+$$$,$$9.99")] [InlineData("Z(5)")] [InlineData("9(18)")] [InlineData("AAAA")]
    public void ALegalCharacterString_IsAccepted(string picture)
        => Assert.DoesNotContain(Diagnose(picture), d => d.Contains("COBOL1934") || d.Contains("COBOL1935"));

    /// <summary>
    /// ISO §2023:13.18.40.3 SR13 and §2023:13.18.40.6's closing paragraph interchange the comma and period ROLES, so the
    /// whole rule set transfers with one flag. Without it the NIST comma-mode shapes (NC107A's
    /// <c>9.999.999,99</c>, SM103A's <c>ZZ.ZZZ.ZZZ,99</c>) are rejected as legal source — the exact regression a
    /// composition validator that forgot SR13 would cause, and the reason the flag is threaded from DataBinder.
    /// </summary>
    [Theory]
    [InlineData("9.999.999,99", true, false)]     // legal in comma mode: two GROUPING periods
    [InlineData("ZZ.ZZZ.ZZZ,99", true, false)]
    [InlineData("9.999.999,99", false, true)]     // the same string in period mode: two DECIMAL separators
    [InlineData("9V9,9", true, true)]             // SR20 transferred to the comma
    [InlineData("PP99,99", true, true)]           // SR17 transferred to the comma
    [InlineData("ZZZ,ZZ9.99", false, false)]      // legal in period mode
    public void TheCommaPeriodRolesFollowDecimalPointIsComma(string picture, bool commaMode, bool rejected)
    {
        var diags = Diagnose(picture, decimalComma: commaMode);
        bool got = diags.Any(d => d.Contains("COBOL1934") || d.Contains("COBOL1935"));
        Assert.True(got == rejected,
            $"PIC {picture} with DECIMAL-POINT IS COMMA={commaMode} should be "
            + $"{(rejected ? "REJECTED" : "accepted")}: {string.Join("; ", diags)}");
    }

    /// <summary>
    /// SR29 — "For floating insertion, at least one insertion symbol shall be specified to the left of the
    /// decimal point position". §2023:13.18.40.5 GR6 defines the image ONLY for a string anchored
    /// left of the point (a: "any or all of the leading numeric character positions to the left of the decimal
    /// point position"; b: all of them, whose result "is the same as if the floating insertion editing were
    /// defined only to the left of the decimal point position"), so a string lying wholly to its right has no
    /// defined image — <c>PIC .$$</c> rendered 0.5 as ".00". Table 10 refuses most of these already (no '9' may
    /// precede a right-of-point floating symbol); the ones with NOTHING but the point to their left are the
    /// residue only this rule names.
    /// </summary>
    [Theory]
    [InlineData(".$$")]        // nothing at all to the left of the point
    [InlineData("V$$")]        // the same with the IMPLIED point
    [InlineData(".++")]        // the floating-sign leg
    [InlineData("V--")]
    [InlineData("B.$$")]       // ⛔ a SIMPLE insertion symbol left of the point does not satisfy it: "for
                               //    floating insertion … insertion symbol" is the FLOATING one (rule 6)
    [InlineData("9.$$")]       // also a Table-10 blank; the more specific rule is the one reported
    [InlineData("999.++")]
    public void AFloatingStringRightOfThePoint_IsCOBOL1934(string picture)
        => Assert.Contains(Diagnose(picture), d => d.Contains("COBOL1934") && d.Contains("SR29"));

    /// <summary>⛔ THE COMPLEMENT OF SR29 — the shapes it must NOT refuse. A floating string that STARTS left of
    /// the point satisfies it however far right it runs (rule 6 b spans the point); a string with no decimal
    /// point position written at all is wholly left of it; a TRAILING 'P' string puts the assumed point to its
    /// right (§2023:13.18.40.4 GR14), not its left; and ZERO SUPPRESSION is not floating insertion — SR29 names
    /// floating insertion alone and the standard states no analogue for 'Z'/'*', so <c>PIC .ZZ</c> stays
    /// legal.</summary>
    [Theory]
    [InlineData("$$.$$")] [InlineData("$$.99")] [InlineData("$$$$")] [InlineData("$$V99")]
    [InlineData("++.++")] [InlineData("$$$$PP")] [InlineData(".ZZ")] [InlineData(".99")]
    // the string across the IMPLIED point, one symbol right of it (kb/Work PB7860)
    [InlineData("$$V$")] [InlineData("--V-")] [InlineData("++V+")] [InlineData("$,$V$")] [InlineData("$V$")]
    [InlineData("$$V$$")] [InlineData("$$V$,$")] [InlineData("+$$V$")] [InlineData("$$V$CR")] [InlineData("$$.$")]
    public void AFloatingStringAnchoredLeftOfThePoint_IsAccepted(string picture)
        => Assert.DoesNotContain(Diagnose(picture),
            d => d.Contains("COBOL1934") || d.Contains("COBOL1935") || d.Contains("COBOL0808"));

    /// <summary>
    /// SR24 and SR25, each SECOND sentence — the EXTENDED (FOR-phrase) editing sign control symbols as a SET.
    /// Neither is askable while validating ONE phrase: SR24 bounds the COUNT ("either one or
    /// two"), SR25 fixes the phrase ORDER against the symbol order ("the first occurrence of the EDITING phrase
    /// shall be for the leftmost symbol in character-string-1 and the second occurrence … for the rightmost").
    /// </summary>
    [Theory]
    // two phrases in the reverse order of their symbols — SR25
    [InlineData("F999.99L", new[] { 'L', 'F' }, "COBOL1984")]
    [InlineData("L99F", new[] { 'F', 'L' }, "COBOL1984")]
    // two symbols that are not the string's two ends — SR25 as written
    [InlineData("9L9F", new[] { 'L', 'F' }, "COBOL1984")]
    [InlineData("LF$999", new[] { 'L', 'F' }, "COBOL1984")]
    // three extended symbols — SR24, counted over SYMBOLS (a fixed occurrence each), not over phrases
    [InlineData("9L9F9G", new[] { 'L', 'F', 'G' }, "COBOL1985")]
    [InlineData("L9L9L", new[] { 'L' }, "COBOL1985")]
    // a single extended symbol takes the 'cs' precedence (§2023:13.18.40.6): never between digit positions
    [InlineData("99L99", new[] { 'L' }, "COBOL1935")]
    [InlineData("9L9", new[] { 'L' }, "COBOL1935")]
    public void TheExtendedEditingSymbolSet_IsScreened(string picture, char[] phraseOrder, string code)
        => Assert.Contains(DiagnoseEditing(picture, phraseOrder), d => d.Contains(code));

    /// <summary>The complement: every placement the standard sanctions binds. Two symbols are the string's two
    /// ENDS in phrase order (SR25 as written — Annex D.24's own <c>PIC IS L9999.99F</c> included, with a currency
    /// symbol or a floating string beside them); one symbol stands where a fixed currency symbol could, first or
    /// last (§2023:13.18.40.6's closing sentence), and a currency symbol keeps its SR26 place beside it. The order of
    /// one currency-like symbol against another is SR25/SR26's and not Table 10's blank cell, which is why
    /// <c>L$999F</c> and <c>L999L</c> are legal.</summary>
    [Theory]
    [InlineData("F999.99L", new[] { 'F', 'L' })]
    [InlineData("L9999.99F", new[] { 'L', 'F' })]
    [InlineData("L99F", new[] { 'L', 'F' })]
    [InlineData("L$999F", new[] { 'L', 'F' })]
    [InlineData("LLLL9.99F", new[] { 'L', 'F' })]
    [InlineData("L999", new[] { 'L' })]
    [InlineData("9999L", new[] { 'L' })]
    [InlineData("L$999", new[] { 'L' })]
    [InlineData("999$L", new[] { 'L' })]
    [InlineData("L999L", new[] { 'L' })]
    [InlineData("LLLL9.99", new[] { 'L' })]
    public void AConformingExtendedEditingPlacement_IsAccepted(string picture, char[] phraseOrder)
        => Assert.DoesNotContain(DiagnoseEditing(picture, phraseOrder),
            d => d.Contains("COBOL1984") || d.Contains("COBOL1985") || d.Contains("COBOL1934")
                 || d.Contains("COBOL1935"));

    /// <summary>⛔ A FLOATING string is rule 6's ADJACENCY property for an extended character-1 as for the
    /// currency symbol: <c>EditRule.Floating</c> was a bare count of the letter's occurrences, so
    /// <c>PIC L999L</c> — two fixed occurrences — rendered as one floating string ("(0012" for -12).</summary>
    [Theory]
    [InlineData("LLLL9.99F", 'L', true)]
    [InlineData("LLLL9.99F", 'F', false)]
    [InlineData("L999L", 'L', false)]
    [InlineData("L9999.99F", 'L', false)]
    public void AnExtendedFloatingStringIsAdjacency_NotACount(string expanded, char letter, bool floating)
        => Assert.Equal(floating, Shape(expanded, new HashSet<char> { 'L', 'F' }).IsFloating(letter));

    /// <summary>The composition's resolved shape of a legal character-string — the one value the
    /// analyzer's geometry and EDITING rules read.</summary>
    private static PictureShape Shape(string expanded, HashSet<char>? extended = null)
    {
        var ed = new EditionContext(EditionInfo.Of(2023));
        extended ??= [];
        var shape = PictureComposition.Validate(expanded, expanded, '$', extended, extended, blankWhenZero: false,
            decimalPointIsComma: false, ed, "data item 'T'");
        Assert.True(shape is not null, $"PIC {expanded} was refused: {string.Join("; ", ed.Diagnostics)}");
        return shape!;
    }

    /// <summary>
    /// ⛔ ONE LIST OF DIGIT POSITIONS. §2023:13.18.40.5 GR6 names the extended editing sign control
    /// symbols among the floating insertion symbols, so an extended character-1's floating string holds digit positions
    /// exactly as a floating currency or sign string does, and the 'P' string of §2023:13.18.40.3 SR16 stands at an END of
    /// the list that includes it. The composition counted only '+', '-' and the currency symbol while the analyzer's
    /// own copy counted every floating symbol: <c>PIC LLLPPV</c> (trailing 'P's, 'V' after them, SR19) was refused as a
    /// leading 'P' string that 'V' may not follow, and <c>PIC LLPP99</c> (the 'P's between two runs of digit
    /// positions) bound at scale 0.
    /// </summary>
    [Theory]
    [InlineData("LLLPP", 0, 2)]
    [InlineData("LLLPPV", 0, 2)]
    [InlineData("$$$$PP", 0, 2)]
    [InlineData("PP99", 2, 0)]
    [InlineData("99PPP", 0, 3)]
    [InlineData("LLL99PP", 0, 2)]
    public void ThePSplit_CountsEveryFloatingStringsDigitPositions(string expanded, int leadingP, int trailingP)
    {
        var shape = Shape(expanded, new HashSet<char> { 'L' });
        Assert.Equal((leadingP, trailingP), (shape.LeadingP, shape.TrailingP));
    }

    [Theory]
    [InlineData("LLPP99")]
    [InlineData("LL99PPFF")]
    public void APStringBesideAnExtendedFloatingString_IsBetweenDigitPositions(string picture)
    {
        var ed = new EditionContext(EditionInfo.Of(2023));
        var extended = new HashSet<char> { 'L', 'F' };
        Assert.Null(PictureComposition.Validate(picture, picture, '$', extended, extended, blankWhenZero: false,
            decimalPointIsComma: false, ed, "data item 'T'"));
        Assert.Contains(ed.Diagnostics, d => d.Contains("COBOL1934") && d.Contains("SR16"));
    }

    /// <summary>
    /// §2023:13.18.40.3 SR27 admits one floating insertion string, and §2023:13.18.40.5 GR6 makes a string of one
    /// extended character-1 a floating insertion string: a second one, of the same character-1 after a digit position
    /// or of another, is refused. The accepted rows are the shapes that hold ONE string: Annex D.24's
    /// <c>LLLL9.99F</c> (a fixed extended symbol after the string), a string across the decimal point, and a string
    /// whose simple insertion symbol is embedded.
    /// </summary>
    [Theory]
    [InlineData("LL99FF", false)]
    [InlineData("LL9.99FF", false)]
    [InlineData("LL9LL", false)]
    [InlineData("LL99LL", false)]
    [InlineData("LLFF99", false)]
    [InlineData("FFLL99", false)]
    [InlineData("LL99", true)]
    [InlineData("LLLL9.99F", true)]
    [InlineData("LL,LL9", true)]
    [InlineData("LLL.LL", true)]
    [InlineData("LLLVLL", true)]
    [InlineData("LLVL", true)]
    public void ASecondExtendedFloatingString_IsRefusedBySR27(string picture, bool legal)
    {
        var ed = new EditionContext(EditionInfo.Of(2023));
        var extended = new HashSet<char> { 'L', 'F' };
        var shape = PictureComposition.Validate(picture, picture, '$', extended, extended, blankWhenZero: false,
            decimalPointIsComma: false, ed, "data item 'T'");
        if (legal) Assert.Empty(ed.Diagnostics);
        else Assert.Contains(ed.Diagnostics, d => d.Contains("SR27") || d.Contains("COBOL1935") || d.Contains("COBOL1934"));
        Assert.Equal(legal, shape is not null);
    }

    /// <summary>
    /// SR27 admits one floating insertion string (§2023:13.18.40.3, NOTE 5), and a floating extended string
    /// and a floating currency string are two, in either order; a single fixed currency symbol beside the extended string is
    /// not a floating string.
    /// </summary>
    [Theory]
    [InlineData("LL$$9", false)]
    [InlineData("$$LL9", false)]
    [InlineData("LL$$$9.99", false)]
    [InlineData("$LL99", true)]
    [InlineData("LL99", true)]
    [InlineData("$$99", true)]
    public void AFloatingExtendedString_BesideAFloatingCurrencyString_IsRefusedBySR27(string picture, bool legal)
    {
        var ed = new EditionContext(EditionInfo.Of(2023));
        var extended = new HashSet<char> { 'L' };
        var shape = PictureComposition.Validate(picture, picture, '$', extended, extended, blankWhenZero: false,
            decimalPointIsComma: false, ed, "data item 'T'");
        Assert.Equal(legal, shape is not null);
        if (legal) Assert.Empty(ed.Diagnostics); else Assert.Contains(ed.Diagnostics, d => d.Contains("SR27"));
    }

    /// <summary>
    /// SR26 of an extended sign: the currency symbol is "either the leftmost symbol in character-string-1, optionally preceded by
    /// character-1, or the rightmost symbol in character-string-1 optionally followed by character-1" (§2023:13.18.40.3), so
    /// one character-1 may precede it and a floating string may not; at the right end it may follow the string.
    /// </summary>
    [Theory]
    [InlineData("LL$9", false)]
    [InlineData("LL,$99", false)]
    [InlineData("LL$99F", false)]
    [InlineData("L$99", true)]
    [InlineData("LL99$", true)]
    [InlineData("LL99$F", true)]
    [InlineData("L99$", true)]
    public void ACurrencySymbol_AfterAFloatingExtendedString_IsRefusedBySR26(string picture, bool legal)
    {
        var ed = new EditionContext(EditionInfo.Of(2023));
        var extended = new HashSet<char> { 'L', 'F' };
        var shape = PictureComposition.Validate(picture, picture, '$', extended, extended, blankWhenZero: false,
            decimalPointIsComma: false, ed, "data item 'T'");
        Assert.Equal(legal, shape is not null);
        if (legal) Assert.Empty(ed.Diagnostics);
        else if (picture.StartsWith("LL")) Assert.Contains(ed.Diagnostics, d => d.Contains("SR26"));
    }

    /// <summary>
    /// A FLOATING extended string stands for "the leading numeric character positions" (§2023:13.18.40.5
    /// GR6), so a digit position before it is the blank Table-10 cell the floating '+', '-' and currency symbol hit
    /// (<c>PIC 99++</c>); a string after insertion symbols, a leading sign or a fixed extended symbol stays legal, and
    /// nothing is asked of what FOLLOWS it (SR12 b's Z, Annex D.24's fixed trailing character-1).
    /// </summary>
    [Theory]
    [InlineData("99LL", false)]
    [InlineData("99LL9", false)]
    [InlineData("ZZLL9", false)]
    [InlineData("XXLL", false)]
    [InlineData("9LL9.99", false)]
    [InlineData("LL99", true)]
    [InlineData("$LL99", true)]
    [InlineData("-LL99", true)]
    [InlineData("LLLZZ9", true)]
    [InlineData("LLLL9.99F", true)]
    public void AFloatingExtendedString_FollowingADigitPositionIsRefusedByTable10(string picture, bool legal)
    {
        var ed = new EditionContext(EditionInfo.Of(2023));
        var extended = new HashSet<char> { 'L', 'F' };
        var shape = PictureComposition.Validate(picture, picture, '$', extended, extended, blankWhenZero: false,
            decimalPointIsComma: false, ed, "data item 'T'");
        if (legal) Assert.Empty(ed.Diagnostics);
        else Assert.Contains(ed.Diagnostics, d => d.Contains("COBOL1935"));
        Assert.Equal(legal, shape is not null);
    }

    private static string[] DiagnoseEditing(string picture, char[] phraseOrder)
    {
        var ed = new EditionContext(EditionInfo.Of(2023));
        var phrases = phraseOrder
            .Select(c => new EditingPhraseSpec(c.ToString(), null, new EditLiteral("(", EditLiteralClass.Alphanumeric), null, IsForForm: true))
            .ToList();
        PictureAnalyzer.Analyze(picture, Usage.Display, ed, "data item 'T'", editing: phrases);
        return ed.Diagnostics.ToArray();
    }

    /// <summary>
    /// ⛔ ONE floating-string definition (§2023:13.18.40.5 GR6), read by the composition rules AND by
    /// <c>PictureAnalyzer</c>'s geometry. Floating-ness is ADJACENCY ("a string of at least two identical
    /// floating insertion editing symbols", with the simple insertion symbols and — rule 6 b — the decimal point
    /// embedded), never a bare occurrence count: the count this replaced read <c>+999+</c> and <c>$999$</c> as
    /// floating strings and silently answered a question the source never asked. Being FIXED, those two are SR24's
    /// refusals (<see cref="ACompositionViolation_IsCOBOL1934"/>), so they have no shape to read here.
    /// </summary>
    [Theory]
    [InlineData("$$$9.99", '$', 3)]
    [InlineData("$$,$$9", '$', 4)]
    [InlineData("$$$.$$", '$', 5)]      // rule 6 b: the string spans the decimal point
    [InlineData("+$$99", '$', 2)]       // the lone '+' is FIXED; the two '$' are the floating string
    [InlineData("++", '+', 2)]
    [InlineData("$999+", '\0', 0)]      // separated by digits: two FIXED symbols, not a string
    [InlineData("999", '\0', 0)]
    public void AFloatingStringIsAdjacency_NotACount(string expanded, char symbol, int occurrences)
        => Assert.Equal((symbol, occurrences), Shape(expanded).FloatingString);

    /// <summary>
    /// ⛔ THE SCALE GATE. §2023:13.18.40.3 SR4 caps character-string-1 at 63 characters AS WRITTEN, which
    /// <c>PIC X(30000)</c> obeys — so <c>ExpandRepeats</c> hands the composition validator a 30 000-SYMBOL
    /// string, and Table 10's relation binds every ordered PAIR of them. Walked as pairs that is 9x10^8
    /// comparisons inside the binder; walked as a bit set of the 24 ROLES seen so far it is one test per
    /// symbol. This pins the difference: the quadratic form takes minutes on these inputs and the linear one
    /// milliseconds, so the bound is generous and still cannot be met by an accidental regression.
    /// </summary>
    /// <para>⛔ It counts WORK, never time: the walk reports its role tests through
    /// <c>PictureComposition.WalkObserver</c>, for the same five shapes at 3 000 and at 30 000 symbols. The linear
    /// walk makes one test per symbol, so tenfold more symbols is at most ~10x the tests; the quadratic pair walk
    /// is ~100x. The count is deterministic, so no runner load can move it, as it moves a stopwatch ratio.</para>
    /// <para>⛔ The bound is exact: the walk asks the matrix once per RUN of identical symbols (twice where
    /// the run repeats), so a repetition factor costs it nothing at all. The same five shapes at 3 000, 30 000 and
    /// 67 108 864 symbols (the D-ITEM-SIZE limit's half) report the SAME count; a per-symbol walk
    /// reports one test per symbol and fails at once.</para>
    [Fact]
    public void ARepeatFactor_CostsTheTableWalkNoWork()
    {
        long small = TableWalkTests(3_000), large = TableWalkTests(30_000), limit = TableWalkTests(67_108_864);
        // The seam is connected and every shape reached the walk: without this an unobserved walk (0) would pass.
        Assert.True(small >= 5,
            $"the Table 10 walk reported {small} role tests for five shapes — the WalkObserver seam is disconnected or "
            + "the shapes no longer reach the walk");
        Assert.True(small == large && large == limit,
            $"the §2023:13.18.40.6 Table 10 walk reported {small} / {large} / {limit} role tests at 3 000 / 30 000 / "
            + "67 108 864 symbols — its work depends on a repetition factor again (one symbol per element)");
    }

    private long TableWalkTests(int n)
    {
        string[] pictures = [$"X({n})", $"9({n})", $"Z({n})", $"$({n})", $"9({n * 2 / 3})V9({n * 3 / 10})"];
        long tests = 0;
        PictureComposition.WalkObserver.Value = count => tests += count;
        try
        {
            foreach (string picture in pictures) Diagnose(picture);
        }
        finally { PictureComposition.WalkObserver.Value = null; }
        return tests;
    }
}
