// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The Table-10 ROLE a picture symbol OCCURRENCE plays (ISO/IEC 1989:2023 §2023:13.18.40.6, Table 10 — Format 1
/// picture symbol order of precedence). The values ARE the table's column indexes, in the printed order, so a
/// role indexes <see cref="PictureComposition.MayPrecede"/> directly.
/// <para>Eight symbols occupy TWO columns and two rows each, because their precedence depends on WHERE they
/// stand, and the standard says exactly which is which: the currency symbol used as a FIXED insertion symbol
/// ("the leftmost column and the uppermost row … represent its use as the first or second symbol in
/// character-string-1"; the rightmost/lowermost, "the last or penultimate symbol"); '+' and '−' used as a
/// NON-FLOATING insertion symbol (uppermost = "the first symbol", lowermost = "the last symbol"); and 'P', the
/// floating currency symbol, the zero-suppression pair 'Z'/'*' and the floating sign pair (uppermost = "their
/// use to the LEFT of the decimal point position", lowermost = "to the RIGHT"). Assigning each occurrence its
/// role IS the composition problem; the matrix then answers it.</para>
/// </summary>
internal enum PicRole
{
    /// <summary>B 0 / — simple insertion (§2023:13.18.40.5 GR3).</summary>
    SimpleInsertion = 0,
    /// <summary>The GROUPING separator: ',' — or, under DECIMAL-POINT IS COMMA, '.' (§2023:13.18.40.3 SR13).</summary>
    Grouping = 1,
    /// <summary>The DECIMAL separator: '.' — or, under DECIMAL-POINT IS COMMA, ',' (SR13).</summary>
    DecimalSeparator = 2,
    /// <summary>The exponent's '+' — "the symbol '+' that appears in a column and in a row by itself, represents
    /// its use in the exponent part of character-string-1 for a floating-point numeric-edited item".</summary>
    ExponentSign = 3,
    /// <summary>'+' / '−' as a non-floating insertion symbol, FIRST in character-string-1.</summary>
    SignLeading = 4,
    /// <summary>'+' / '−' as a non-floating insertion symbol, LAST in character-string-1.</summary>
    SignTrailing = 5,
    /// <summary>CR / DB — each two-character pair is ONE symbol (§2023:13.18.40.3 SR12 NOTE 2).</summary>
    CrDb = 6,
    /// <summary>The currency symbol as FIXED insertion, first or second symbol.</summary>
    CurrencyLeading = 7,
    /// <summary>The currency symbol as FIXED insertion, last or penultimate symbol.</summary>
    CurrencyTrailing = 8,
    /// <summary>'Z' / '*' left of the decimal point position.</summary>
    SuppressLeft = 9,
    /// <summary>'Z' / '*' right of the decimal point position.</summary>
    SuppressRight = 10,
    /// <summary>'+' / '−' as a FLOATING insertion symbol, left of the decimal point position.</summary>
    FloatSignLeft = 11,
    /// <summary>'+' / '−' as a FLOATING insertion symbol, right of the decimal point position.</summary>
    FloatSignRight = 12,
    /// <summary>The currency symbol as a FLOATING insertion symbol, left of the decimal point position.</summary>
    FloatCurrencyLeft = 13,
    /// <summary>The currency symbol as a FLOATING insertion symbol, right of the decimal point position.</summary>
    FloatCurrencyRight = 14,
    /// <summary>9.</summary>
    Digit = 15,
    /// <summary>A / X.</summary>
    AlphaNumeric = 16,
    /// <summary>S.</summary>
    OperationalSign = 17,
    /// <summary>V.</summary>
    ImpliedPoint = 18,
    /// <summary>'P' left of the decimal point position — i.e. a TRAILING 'P' string, whose implied point is
    /// "to the right of the string of 'P's" (§2023:13.18.40.4 GR14).</summary>
    ScaleLeft = 19,
    /// <summary>'P' right of the decimal point position — a LEADING 'P' string, implied point to its left.</summary>
    ScaleRight = 20,
    /// <summary>1 — boolean (§2023:8.5.2.5).</summary>
    Boolean = 21,
    /// <summary>N — national (§2023:8.5.2.10).</summary>
    National = 22,
    /// <summary>E — the floating-point exponent separator (§2023:13.18.40.4 GR13b).</summary>
    Exponent = 23,
}

/// <summary>
/// The COMPOSITION validator for a Format-1 PICTURE character-string: ISO/IEC 1989:2023 §2023:13.18.40.3's
/// composition syntax rules plus §2023:13.18.40.6's Table 10 precedence, as ONE pass over the repeat-expanded symbol
/// string. It answers the second obligation of SR2 — "Character-string-1 shall consist of an ALLOWABLE
/// COMBINATION of characters used as picture symbols. The allowable combinations of symbols for a PICTURE clause
/// are specified in 13.18.40.6, Precedence rules" — which <see cref="PictureAnalyzer"/>'s symbol loop, testing
/// MEMBERSHIP only, never reached.
/// <para>⛔ THE SHAPE IS DELIBERATE (data-model design D24). Table 10 is DATA — the 24×24 matrix
/// transcribed cell-for-cell in the standard's own printed order, drift-tested against
/// <c>specs/ISO_COBOL_2023.md</c> — and the composition rules are a fixed, cited sequence of declarative checks.
/// Symbol ORDER is decided by ASSIGNING each occurrence its Table-10 role and asking the matrix about every
/// ordered pair, never by hand-written positional <c>if</c>s: that is why SR25 ('+'/'−' leftmost or rightmost)
/// and SR26 (the currency symbol's placement) need no code of their own — the leading-sign ROW is empty, so
/// nothing may precede a leading sign; the trailing-sign and CR/DB COLUMNS are empty, so nothing may follow one;
/// and the leading-currency row admits only a leading sign. A rule the matrix already carries is not written
/// down twice.</para>
/// <para>The comma/period ROLES are a PARAMETER (SR13: "The rules for the symbol period apply to the symbol
/// comma, and the rules for the symbol comma apply to the symbol period"; §2023:13.18.40.6: "When the DECIMAL-POINT
/// IS COMMA clause is specified, the precedence rules for the symbols comma and period are interchanged"), so
/// the whole rule set transfers with one flag rather than growing a comma copy of every period rule.</para>
/// </summary>
internal static class PictureComposition
{
    /// <summary>
    /// Test seam: when set, every Table-10 walk (<see cref="Precedence"/>) reports how many role
    /// tests it made — one per live symbol per candidate assignment, plus the culprit scan on a refusal. The scale
    /// gate asserts that COUNT grows linearly with the symbol count; it replaced a stopwatch ratio that a loaded
    /// runner turned red with no code change. <see cref="AsyncLocal{T}"/>, so only the observing test's own
    /// analysis reports here while the Unit assembly runs in parallel.
    /// </summary>
    internal static readonly AsyncLocal<Action<long>?> WalkObserver = new();

    /// <summary>Each §2023:13.18.40.3 syntax rule the composition screen cites, by its number in §2002:13.16.38.2 and
    /// §2014:13.18.40.2: 2023's SR12 a/b (the content and only-once rules) are 2002's SR9 and SR10 and 2014's SR8 and SR9, and the
    /// later rules shift by the editing-sign-control rules 2023 adds.</summary>
    private static readonly FrozenDictionary<string, (string Y2002, string Y2014)> SyntaxRuleNumbers =
        new Dictionary<string, (string, string)>
        {
            ["SR12"] = ("SR9", "SR8"), ["SR12 b"] = ("SR10", "SR9"), ["SR13"] = ("SR11", "SR10"), ["SR16"] = ("SR12", "SR13"),
            ["SR17"] = ("SR13", "SR14"), ["SR18"] = ("SR14", "SR15"), ["SR19"] = ("SR15", "SR16"), ["SR20"] = ("SR16", "SR17"),
            ["SR21"] = ("SR17", "SR18"), ["SR23"] = ("SR19", "SR20"), ["SR24"] = ("SR20", "SR21"), ["SR29"] = ("SR26", "SR27"),
        }.ToFrozenDictionary();

    // ── ISO §2023:13.18.40.6, Table 10 — Format 1 picture symbol order of precedence ──────────────────────────────
    // One entry per SECOND symbol (the table's ROW, in printed order = the PicRole order); within an entry, one
    // cell per FIRST symbol (the table's COLUMN, same order). 'x' == "the symbol at the top of the column MAY
    // PRECEDE (but not necessarily immediately) in character-string-1 the symbol at the left of the row"; '.' is
    // the printed BLANK, which is therefore a PROHIBITION.
    //
    // Transcribed from the canonical PDF (printed folios 459-460) by GEOMETRY — every 'x' glyph bucketed into a
    // cell by the page's own ruling lines — and verified identical to the specs/ISO_COBOL_2023.md transcription, all
    // 576 cells. `PictureTable10DriftTests` re-derives it from the markdown on every run, so this array can
    // never silently drift from the standard.
    //
    //                                                  f  f  f  f
    //                              +  +        c  c  Z  Z  +  +  c  c        A        P  P
    //                     B  ,  .  e  -  -  C  s  s  *  *  -  -  s  s  9  X  S  V  L  R  1  N  E
    //                     0        x  L  R  R  L  R  L  R  L  R  L  R
    //                     /                 D
    internal static readonly string[] Table10Rows =
    [
        /* B 0 /  */ "x x x . x . . x . x x x x x x x x . x . x . x .",
        /* ,      */ "x x x . x . . x . x x x x x x x . . x . x . . .",
        /* .      */ "x x . . x . . x . x . x . x . x . . . . . . . .",
        /* +  exp */ ". . . . . . . . . . . . . . . . . . . . . . . x",
        /* + - L  */ ". . . . . . . . . . . . . . . . . . . . . . . .",
        /* + - R  */ "x x x . . . . x x x x . . x x x . . x x x . . .",
        /* CR DB  */ "x x x . . . . x x x x . . x x x . . x x x . . .",
        /* cs L   */ ". . . . x . . . . . . . . . . . . . . . . . . .",
        /* cs R   */ "x x x . x . . . . x x . . . . x . . x x x . . .",
        /* Z * L  */ "x x . . x . . x . x . . . . . . . . . . . . . .",
        /* Z * R  */ "x x x . x . . x . x x . . . . . . . x . x . . .",
        /* f+- L  */ "x x . . . . . x . . . x . . . . . . . . . . . .",
        /* f+- R  */ "x x x . . . . x . . . x x . . . . . x . . . . .",
        /* fcs L  */ "x x . . x . . . . . . . . x . . . . . . . . . .",
        /* fcs R  */ "x x x . x . . . . . . . . x x . . . x . . . . .",
        /* 9      */ "x x x x x . . x . x . x . x . x x x x . x . . x",
        /* A X    */ "x . . . . . . . . . . . . . . x x . . . . . . .",
        /* S      */ ". . . . . . . . . . . . . . . . . . . . . . . .",
        /* V      */ "x x . . x . . x . x . x . x . x . x . x . . . .",
        /* P L    */ "x x . . x . . x . x . x . x . x . x . x . . . .",
        /* P R    */ ". . . . x . . x . . . . . . . . . x x . x . . .",
        /* 1      */ ". . . . . . . . . . . . . . . . . . . . . x . .",
        /* N      */ "x . . . . . . . . . . . . . . . . . . . . . x .",
        /* E      */ "x x x . x . . . . . . . . . . x . . . . . . . .",
    ];

    /// <summary>Row r's admitted FIRST symbols, as a bit set over <see cref="PicRole"/> — bit k is set when the
    /// role-k symbol may precede the role-r symbol. Packed once; the walk is then one shift and one test.</summary>
    internal static readonly int[] MayPrecede = PackTable();

    /// <summary>The two roles of a NON-FLOATING currency-like symbol — the fixed currency symbol and, by
    /// §2023:13.18.40.6's closing sentence, the fixed extended editing sign control symbol — as a bit set over
    /// <see cref="PicRole"/>. Their order against one another is SR24/SR25/SR26's, never the matrix's.</summary>
    private const int CurrencyLikeRoles = (1 << (int)PicRole.CurrencyLeading) | (1 << (int)PicRole.CurrencyTrailing);

    private static int[] PackTable()
    {
        var packed = new int[Table10Rows.Length];
        for (int r = 0; r < Table10Rows.Length; r++)
        {
            string row = Table10Rows[r];
            int col = 0, mask = 0;
            for (int i = 0; i < row.Length; i++)
            {
                if (row[i] == ' ') continue;
                if (row[i] == 'x') mask |= 1 << col;
                col++;
            }
            if (col != Table10Rows.Length)
                throw new InvalidOperationException($"Table 10 row {r} has {col} cells, expected {Table10Rows.Length}");
            packed[r] = mask;
        }
        return packed;
    }

    /// <summary>One RUN of identical symbols of the repeat-expanded character-string. <see cref="Text"/> is the symbol
    /// as the standard names it — one character, or the two-character <c>CR</c>/<c>DB</c>, which SR12 NOTE 2 makes ONE
    /// symbol. <see cref="At"/> is the 0-based SYMBOL ordinal (not a character offset) of the run's first symbol, which
    /// is the position every rule below counts in, and <see cref="Count"/> how many symbols the run holds.
    /// <para>⛔ THE RULES WALK RUNS, NEVER SYMBOLS. A repetition factor is a count (§2023:13.18.40.3 SR4
    /// caps character-string-1 at 63 characters AS WRITTEN, and <c>PIC X(67108864)</c> obeys it), so the expanded string
    /// holds as many symbols as the item has positions, while the composition rules ask only which symbols occur, how
    /// often, and in what order. Every rule here is a question about runs: a count is a sum of run lengths, a position the
    /// ordinal of a run's first or last symbol, adjacency the order of runs, and Table 10 is asked once per run, plus once
    /// more where a run repeats a role whose own row may refuse it. One symbol per element cost 30 s for a 64 M-position
    /// PICTURE (a string allocated per character, and each rule a pass over 64 M elements).</para></summary>
    internal readonly record struct Sym(string Text, char Kind, int At, int Count)
    {
        /// <summary>The ordinal of the run's last symbol.</summary>
        public int Last => At + Count - 1;
    }

    /// <summary>⛔ THE ONE ASKER OF SR13's ROLE SWAP. §2023:13.18.40.3 SR13 — "When the DECIMAL-POINT IS
    /// COMMA clause is specified, the symbol comma is the decimal separator and the symbol period is the grouping
    /// separator. The rules for the symbol period apply to the symbol comma, and the rules for the symbol comma
    /// apply to the symbol period" — and §2023:13.18.40.6 ("the precedence rules for the symbols comma and period are
    /// interchanged") decide which character plays the DECIMAL separator in every rule that names "the symbol
    /// period" (SR12 b in both of its forms, SR17, SR20, Table 10's period row). Every consumer asks THIS pair
    /// instead of spelling <c>decimalPointIsComma ? ',' : '.'</c> itself: the composition validator, the
    /// floating-string detector, the FOR-form symbol screen and the floating-point significand each had their
    /// own copy, and the last two forgot the swap. <c>PictureSeparatorDriftTests</c> fails if a literal ternary
    /// returns.</summary>
    internal static char DecimalSeparator(bool decimalPointIsComma) => decimalPointIsComma ? ',' : '.';

    /// <summary>The GROUPING separator — the symbol <see cref="DecimalSeparator"/> is not (SR13).</summary>
    internal static char GroupingSeparator(bool decimalPointIsComma) => decimalPointIsComma ? '.' : ',';

    /// <summary>
    /// Validate the composition of one Format-1 character-string. Returns its resolved <see cref="PictureShape"/> when
    /// it is an allowable combination; otherwise emits ONE diagnostic naming the exact rule and returns
    /// <see langword="null"/>. <paramref name="expanded"/> is the repeat-expanded, uppercased symbol string;
    /// <paramref name="cs"/> the picture's currency symbol; <paramref name="char1"/> the declared PICTURE EDITING
    /// character-1 letters; <paramref name="decimalPointIsComma"/> the SPECIAL-NAMES switch that interchanges the
    /// comma and period ROLES (SR13).
    /// </summary>
    public static PictureShape? Validate(string picture, string expanded, char cs, IReadOnlySet<char> char1,
        IReadOnlySet<char> char1Extended, bool blankWhenZero, bool decimalPointIsComma, EditionContext edition,
        string where)
    {
        char decimalSep = DecimalSeparator(decimalPointIsComma);
        char grouping = GroupingSeparator(decimalPointIsComma);
        var syms = Tokenize(expanded);
        int runs = syms.Count;
        if (runs == 0) return PictureShape.Empty;   // the empty string is already COBOL0808 at the caller
        int n = syms[^1].Last + 1;    // the SYMBOL count, which the decimal point position counts in

        PictureShape? Fail(DiagnosticDescriptor code, string why)
        {
            // Only a repetition factor makes the expansion longer to read than the string as written.
            string shown = picture.Contains('(') ? $"PICTURE {picture} (expanded: {expanded})" : $"PICTURE {picture}";
            edition.Error(code, $"invalid {shown} — {where}: {why}");
            return null;
        }

        // ⛔ THE CITATION OF EACH COMPOSITION RULE BY EDITION (kb/Work PB4950, PB6488): §2023:13.18.40.3's syntax rule, the same
        // rule under §2002:13.16.38.2's and §2014:13.18.40.2's numbers (SyntaxRuleNumbers), and the 1985 general or editing rule
        // of §1985:VI.5.9.4 / VI.5.9.5 that says the same thing.
        string Rule(string sr, string rule1985) =>
            edition.Edition.Cite(rule1985, $"§2023:13.18.40.3 {sr}", y2002: $"§2002:13.16.38.2 {SyntaxRuleNumbers[sr].Y2002}",
                y2014: $"§2014:13.18.40.2 {SyntaxRuleNumbers[sr].Y2014}");
        // SR13's role swap: at COBOL-85 it is the period symbol's own rule (§1985:VI.5.9.4 GR8, "the rules for the period apply to the comma").
        string Swap() => edition.Edition.Cite("§1985:VI.5.9.4 GR8", "SR13", y2002: SyntaxRuleNumbers["SR13"].Y2002,
            y2014: SyntaxRuleNumbers["SR13"].Y2014);

        int Count(string sym)
        {
            int k = 0;
            foreach (var s in syms) if (s.Text == sym) k += s.Count;
            return k;
        }

        var floating = MarkFloating(syms, cs, char1, char1Extended, decimalSep, grouping);
        bool IsFloating(int r) => floating[r];

        // ⛔ THE ONE DEFINITION OF THE DIGIT POSITIONS (§2023:13.18.40.4 GR14): 9, the zero-suppression
        // symbols, every 'P' ("not counted in the size of the item, but each symbol 'P' is counted in the maximum number
        // of digit positions") and each occurrence of a floating insertion string, of EVERY floating insertion symbol
        // §2023:13.18.40.5 GR6 names: "The currency symbol, the extended editing sign control symbols, if specified,
        // and the fixed editing sign control symbols '+' and '-' are used as the floating insertion symbols", each
        // string's second symbol "the leftmost limit of the numeric data". SR16 asks only for the leftmost and the
        // rightmost, and the P split below (which the analyzer's scale reads from the shape) is decided from them. This
        // list once left out the extended symbols while the analyzer's own copy counted them, so `PIC LLLPPV EDITING L
        // FOR NEGATIVE IS "-"` was refused (the 'P's read as LEADING) and `PIC LLPP99` bound with the 'P's between two
        // digit positions.
        int firstDigit = -1, lastDigit = -1;
        for (int r = 0; r < runs; r++)
            if (syms[r].Kind is '9' or 'Z' or '*' or 'P' || IsFloating(r))
            {
                if (firstDigit < 0) firstDigit = syms[r].At;
                lastDigit = syms[r].Last;
            }

        // ── §2023:13.18.40.3's composition syntax rules, each cited, in a fixed order so the message names the most
        // specific rule the string breaks. Every one of them is a PROHIBITION on a combination; the precedence
        // walk below then decides the ORDER question SR2 delegates to §2023:13.18.40.6.

        // SR12 b) "Each of the symbols from the set 'CR', 'DB', 'E', 'S', 'V' '.' may appear only once in
        // character-string-1." (SR13 puts the comma in the period's place under DECIMAL-POINT IS COMMA.)
        // The currency symbol is never one of them: at COBOL-85 it may be the letter E, which is no picture symbol of
        // that edition (§1985:VI.4.5.4 GR11), so it is skipped wherever its letter is a symbol of the set.
        foreach (string once in new[] { "CR", "DB", "E", "S", "V", decimalSep.ToString() })
            if (once != cs.ToString() && Count(once) is var k and > 1)
                return Fail(DiagnosticCatalog.PictureComposition,
                    $"the symbol '{once}' appears {k} times — each of the symbols 'CR', 'DB', 'E', 'S', 'V', "
                    + $"'{decimalSep}' may appear only once in character-string-1 ({EditionInfo.Designated(Rule("SR12 b", "§1985:VI.5.9.4 GR7"))}"
                    + (decimalPointIsComma ? $"; {Swap()} — the rules for the symbol period apply to the symbol comma)" : ")"));

        // SR20 "The symbol 'V' and the symbol '.' are mutually exclusive in character-string-1."
        if (Count("V") > 0 && Count(decimalSep.ToString()) > 0)
            return Fail(DiagnosticCatalog.PictureComposition,
                $"the symbol 'V' and the symbol '{decimalSep}' are mutually exclusive in character-string-1 — both "
                + $"indicate the decimal point position ({EditionInfo.Designated(Rule("SR20", "§1985:VI.5.9.5 GR5"))}"
                + (decimalPointIsComma ? $"; {Swap()})" : ")"));

        // SR17 "The symbol 'P' and the symbol '.' are mutually exclusive in character-string-1."
        if (Count("P") > 0 && Count(decimalSep.ToString()) > 0)
            return Fail(DiagnosticCatalog.PictureComposition,
                $"the symbol 'P' and the symbol '{decimalSep}' are mutually exclusive in character-string-1 — 'P' "
                + $"already implies the assumed decimal point ({EditionInfo.Designated(Rule("SR17", "§1985:VI.5.9.4 GR8"))}"
                + (decimalPointIsComma ? $"; {Swap()})" : ")"));

        // SR21 "The symbol 'Z' and the symbol '*' are mutually exclusive in character-string-1."
        if (Count("Z") > 0 && Count("*") > 0)
            return Fail(DiagnosticCatalog.PictureComposition,
                "the symbol 'Z' and the symbol '*' are mutually exclusive in character-string-1 — one item has one "
                + $"replacement character, space for 'Z' and asterisk for '*' ({EditionInfo.Designated(Rule("SR21", "§1985:VI.5.9.5 GR3"))}"
                + edition.Edition.Cite("; §1985:VI.5.9.5 GR8", "; §2023:13.18.40.5 GR7",
                    y2002: "; §2002:13.16.38.4 GR7",
                    y2014: "; §2014:13.18.40.4 GR7") + ")");

        // SR23 "The editing sign control symbols '+', '-', 'CR', and 'DB' are mutually exclusive in
        // character-string-1 with the exception of a numeric-edited data item for a floating-point edited
        // result" — and a floating-point picture reaches this walk one PART at a time (the significand alone),
        // in which NOTE 3's sanctioned pair is never both present.
        var signKinds = new List<string>(2);
        foreach (string k in new[] { "+", "-", "CR", "DB" }) if (Count(k) > 0) signKinds.Add(k);
        if (signKinds.Count > 1)
            return Fail(DiagnosticCatalog.PictureComposition,
                $"the editing sign control symbols '{signKinds[0]}' and '{signKinds[1]}' are mutually exclusive in "
                + $"character-string-1 ({EditionInfo.Designated(Rule("SR23", "§1985:VI.5.9.4 GR8"))})");

        // SR18 "The symbol 'S', if present, shall be the first symbol in character-string-1."
        if (Count("S") > 0 && syms[0].Kind != 'S')
            return Fail(DiagnosticCatalog.PictureComposition,
                $"the symbol 'S' shall be the FIRST symbol in character-string-1 ({EditionInfo.Designated(Rule("SR18", "§1985:VI.5.9.4 GR8"))})");

        // SR16 "The symbol 'P' may appear only as a continuous string of 'P's in the leftmost or rightmost digit
        // positions in character-string-1." Both halves are measured: one contiguous run, and that run standing
        // at an END of the DIGIT-POSITION sequence (GR14's digit positions, so `PIC $$$$PP` counts the floating
        // currency positions and its 'P's are rightmost).
        // Identical adjacent symbols are one run, so the 'P's are continuous exactly when they are one run.
        int pRun = -1;
        for (int r = 0; r < runs; r++)
        {
            if (syms[r].Kind != 'P') continue;
            if (pRun >= 0)
                return Fail(DiagnosticCatalog.PictureComposition,
                    "the symbols 'P' do not form a CONTINUOUS string — 'P' may appear only as a continuous "
                    + $"string of 'P's in the leftmost or rightmost digit positions ({EditionInfo.Designated(Rule("SR16", "§1985:VI.5.9.4 GR8"))})");
            pRun = r;
        }
        bool leadingP = false, trailingP = false;
        int firstP = pRun >= 0 ? syms[pRun].At : -1, lastP = pRun >= 0 ? syms[pRun].Last : -1;
        if (pRun >= 0)
        {
            leadingP = firstP == firstDigit;
            trailingP = lastP == lastDigit;
            if (!leadingP && !trailingP)
                return Fail(DiagnosticCatalog.PictureComposition,
                    "the string of 'P's stands at neither the leftmost nor the rightmost digit positions of "
                    + $"character-string-1 ({EditionInfo.Designated(Rule("SR16", "§1985:VI.5.9.4 GR8"))})");
        }

        // SR19 "When the symbol 'V' and one or more symbols 'P' are used in character-string-1, the symbol 'V'
        // shall either immediately precede the first symbol 'P' or immediately follow the last symbol 'P'."
        if (pRun >= 0 && Count("V") > 0)
        {
            int v = -1;
            for (int r = 0; r < runs; r++) if (syms[r].Kind == 'V') { v = syms[r].At; break; }
            if (v != firstP - 1 && v != lastP + 1)
                return Fail(DiagnosticCatalog.PictureComposition,
                    "the symbol 'V' neither immediately precedes the first symbol 'P' nor immediately follows the "
                    + $"last ({EditionInfo.Designated(Rule("SR19", "§1985:VI.5.9.4 GR8"))})");
        }

        // SR22 "Neither the symbol 'S' nor the symbol '*' shall be specified in character-string-1 when the
        // BLANK WHEN ZERO clause is specified for the subject of the entry." (the 2002 text's SR18 says the same). COBOL-85
        // bars the asterisk alone: "The asterisk when used as the zero suppression symbol and the clause BLANK WHEN ZERO
        // may not appear in the same entry" (§1985:VI.5.9.3 SR7), and its BLANK WHEN ZERO clause takes any numeric
        // PICTURE (§1985:VI.5.4.3 SR1), so PIC S9(4) BLANK WHEN ZERO is a COBOL-85 entry.
        if (blankWhenZero && Count("*") > 0)
            return Fail(DiagnosticCatalog.PictureComposition,
                "the symbol '*' is specified beside a BLANK WHEN ZERO clause — "
                + (edition.Edition.Cite(
                    "the asterisk when used as the zero suppression symbol and the clause BLANK WHEN ZERO may not appear in "
                      + "the same entry (§1985:VI.5.9.3 SR7)",
                    "neither 'S' nor '*' may be (ISO §2023:13.18.40.3 SR22)",
                    y2002: "neither 'S' nor '*' may be (ISO §2002:13.16.38.2 SR18)",
                    y2014: "neither 'S' nor '*' may be (ISO §2014:13.18.40.2 SR19)")));
        if (blankWhenZero && Count("S") > 0 && !edition.Edition.BlankWhenZeroAdmitsSignedPicture)
            return Fail(DiagnosticCatalog.PictureComposition,
                "the symbol 'S' is specified beside a BLANK WHEN ZERO clause — neither 'S' nor '*' may be (ISO "
                + "§2023:13.18.40.3 SR22)");

        // SR24 "For fixed insertion with editing sign control symbols, only one currency symbol and only one
        // editing sign control symbol may be used in character-string-1."
        // ⛔ A PICTURE EDITING character-1 is NOT counted, and that is a reading, not an oversight. SR12 calls
        // the IS form "a fixed editing sign control symbol", which would put it under this sentence and bound it
        // to ONE - but SR12 a) names "at least two occurrences of one of the symbols from the set character-1 ..."
        // as a way to BE a valid character-string, and SR24's own second sentence, "For extended editing sign
        // control symbols, either one or two extended editing sign control symbols may be used in
        // character-string-1", sanctions two. Counting character-1 here would reject `PIC LL EDITING L IS ":"`
        // and `PIC L999F`. Its placement is SR8-SR12 / SR25 / SR26, in EditingPhraseAnalyzer.ValidateEditing.
        int fixedCurrency = 0, fixedSign = 0;
        for (int r = 0; r < runs; r++)
        {
            if (IsFloating(r)) continue;
            if (syms[r].Kind == cs) fixedCurrency += syms[r].Count;
            else if (syms[r].Text is "+" or "-" or "CR" or "DB") fixedSign += syms[r].Count;
        }
        if (fixedCurrency > 1)
            return Fail(DiagnosticCatalog.PictureComposition,
                $"character-string-1 uses {fixedCurrency} currency symbols as FIXED insertion — only one currency "
                + $"symbol may be used ({EditionInfo.Designated(Rule("SR24", "§1985:VI.5.9.5 GR6"))}). Two or more ADJACENT occurrences would be a floating "
                + $"insertion string ({edition.Edition.CiteByChain("§2023:13.18.40.5 GR6",
                    y2002: "§2002:13.16.38.4 GR6",
                    y2014: "§2014:13.18.40.4 GR6")}); "
                + "these are separated by other symbols");
        if (fixedSign > 1)
            return Fail(DiagnosticCatalog.PictureComposition,
                $"character-string-1 uses {fixedSign} editing sign control symbols as FIXED insertion — only one may "
                + $"be used ({EditionInfo.Designated(Rule("SR24", "§1985:VI.5.9.5 GR6"))})");

        // SR24, second sentence: "For extended editing sign control symbols, either one or two extended editing sign
        // control symbols may be used in character-string-1." A symbol is an OCCURRENCE — a FLOATING string of one
        // extended character-1 is the single floating insertion symbol rule 6 makes of it (Annex D.24's
        // `PIC LLLL9.99F` uses TWO) — so the count is the floating strings plus the non-floating occurrences. It
        // lives here, over the picture, and not over the EDITING phrases (a check there would miss a repeated fixed
        // `L9L9L` under ONE phrase), and it is also the bound that keeps the position-ambiguous role search below at
        // 2^4 assignments.
        int extendedFixed = 0;
        var extendedFloating = new HashSet<char>();
        for (int r = 0; r < runs; r++)
        {
            if (!char1Extended.Contains(syms[r].Kind)) continue;
            if (IsFloating(r)) extendedFloating.Add(syms[r].Kind); else extendedFixed += syms[r].Count;
        }
        if (extendedFixed + extendedFloating.Count > 2)
            return Fail(DiagnosticCatalog.PictureEditingExtendedCount,
                $"character-string-1 uses {extendedFixed + extendedFloating.Count} extended editing sign control "
                + "symbols (each fixed occurrence, and each floating string of one character-1, is one) — either ONE "
                + "or TWO may be used (ISO §2023:13.18.40.3 SR24)");

        // SR27 admits ONE floating insertion string in character-string-1 ("No more than one of the following may be
        // specified in character-string-1: a string of two or more symbols '+' / '-' / currency symbol, ..."; NOTE 5:
        // `+++$$$` is invalid), and the extended editing sign control symbols are floating insertion symbols beside
        // them (§2023:13.18.40.5 GR6). The Table-10 walk asks that of '+', '-' and the currency symbol, which it gives
        // floating roles; a floating extended string is asked only what may PRECEDE it and joins no
        // `seen` set (`PIC LLLL9.99F`, Annex D.24, ends in a fixed extended symbol that the cs-trailing cell refuses
        // after a floating cs), so the count of strings is made here: a second run of the same extended symbol that something other than a transparent
        // symbol separates (`PIC LL9LL`), or a run of another extended character-1 (`PIC LL99FF`), is a second
        // string.
        int extendedFloatingStrings = 0;
        for (int r = 0; r < runs; r++)
        {
            if (!IsFloating(r) || !char1Extended.Contains(syms[r].Kind)) continue;
            if (!ContinuesEarlierRun(syms, r, char1, decimalSep, grouping)) extendedFloatingStrings++;
        }
        if (extendedFloatingStrings > 1)
            return Fail(DiagnosticCatalog.PictureComposition,
                $"character-string-1 holds {extendedFloatingStrings} floating insertion strings of extended editing sign "
                + "control symbols — no more than one floating insertion string may be specified "
                + "(ISO §2023:13.18.40.3 SR27)");

        // The same SR27 count across KINDS: a floating string of the currency symbol is a floating insertion
        // string beside a floating extended one, in either order, so it is a second string. The floating '+' / '-' strings
        // beside an extended one never reach here: SR12 b refuses '+' and '-' under a FOR phrase (COBOL1596). The Table-10 walk
        // cannot ask it, because a floating extended string joins no `seen` set.
        if (extendedFloatingStrings >= 1)
            for (int r = 0; r < runs; r++)
                if (syms[r].Kind == cs && IsFloating(r))
                    return Fail(DiagnosticCatalog.PictureComposition,
                        $"character-string-1 holds a floating insertion string of the currency symbol '{cs}' beside a floating "
                        + "insertion string of extended editing sign control symbols — no more than one floating insertion string "
                        + "may be specified (ISO §2023:13.18.40.3 SR27)");

        // SR26, second sentence: "For extended editing sign control, the currency symbol when used shall be either the leftmost
        // symbol in character-string-1, optionally preceded by character-1, or the rightmost symbol in character-string-1
        // optionally followed by character-1." Table 10 gives a fixed currency symbol that is not at the right end the column of
        // "the first or second symbol in character-string-1" (§2023:13.18.40.6), so ONE character-1 may precede it and a floating
        // string of two or more may not (`PIC LL$99`, as `PIC ++$99`). The walk below cannot ask it: a floating extended
        // string joins no `seen` set. `PIC LL99$` and `PIC LL99$F` have the currency symbol at the right end.
        if (extendedFloatingStrings >= 1)
        {
            int lastOther = runs - 1;   // the last run that is not a trailing extended symbol: where "the rightmost symbol" stands
            if (char1Extended.Contains(syms[lastOther].Kind) && !IsFloating(lastOther)) lastOther--;
            bool afterString = false;
            for (int r = 0; r < lastOther; r++)
            {
                if (char1Extended.Contains(syms[r].Kind) && IsFloating(r)) afterString = true;
                else if (afterString && syms[r].Kind == cs)
                    return Fail(DiagnosticCatalog.PictureComposition,
                        $"the currency symbol '{syms[r].Text}' at symbol position {syms[r].At + 1} follows a floating insertion string "
                        + "of an extended editing sign control symbol — the currency symbol shall be either the leftmost symbol, "
                        + "optionally preceded by one character-1, or the rightmost symbol, optionally followed by one "
                        + "(ISO §2023:13.18.40.3 SR26)");
            }
        }

        // SR12 a) "Character-string-1 shall contain: — at least on[e] one of the symbols from the set 'A', 'N',
        // 'X', 'Z', '1', '9', *', or — at least two occurrences of one of the symbols from the set character-1,
        // 'x', '+', '-', and the currency symbol." (The two printed defects — "at least on one" and the
        // lowercase "'x'", which is the symbol 'X' and is already covered by the first bullet — are the PRINTED
        // standard's, verified against the canonical PDF; the transcription is faithful.) Without one of these a
        // character-string describes no digit position and no character position, so it defines no category at
        // all (§2023:13.18.40.4 GR5-GR13).
        bool anyContent = false;
        foreach (var s in syms)
            if (s.Kind != cs && s.Kind is 'A' or 'N' or 'X' or 'Z' or '1' or '9' or '*') { anyContent = true; break; }
        if (!anyContent)
        {
            foreach (char c in Doubled(char1, cs))
                if (Count(c.ToString()) >= 2) { anyContent = true; break; }
        }
        if (!anyContent)
            return Fail(DiagnosticCatalog.PictureComposition,
                "character-string-1 describes no digit position and no character position — it shall contain at "
                + edition.Edition.Cite(
                    // §1985:VI.5.9.6 names 'A', 'X', 'Z', '9', '*' and the '+', '-', 'cs' pairs: no 'N', '1' or character-1.
                    "least one of the symbols 'A', 'X', 'Z', '9', '*', or at least two occurrences of one "
                    + $"of '+', '-', '{cs}'",
                    "least one of the symbols 'A', 'N', 'X', 'Z', '1', '9', '*', or at least two occurrences of one "
                    + $"of character-1, 'X', '+', '-', '{cs}'",
                    // §2002:13.16.38.2 SR9 and §2014:13.18.40.2 SR8 have no character-1 (the editing sign control is 2023's).
                    y2002: "least one of the symbols 'A', 'N', 'X', 'Z', '1', '9', '*', or at least two occurrences of one "
                    + $"of '+', '-', '{cs}'",
                    y2014: "least one of the symbols 'A', 'N', 'X', 'Z', '1', '9', '*', or at least two occurrences of one "
                    + $"of '+', '-', '{cs}'")
                + $" ({EditionInfo.Designated(Rule("SR12", "§1985:VI.5.9.6"))})");

        // The DECIMAL POINT POSITION — derived ONCE, here, because two rules count from it: SR29 just below and
        // the Table-10 role assignment (which of the eight two-row symbols' halves an occurrence takes).
        int dp = DecimalPointPosition(syms, n, decimalSep, leadingP, firstP);

        // SR29 "For floating insertion, at least one insertion symbol shall be specified to the left of the
        // decimal point position." A floating string is anchored left of the point BY DEFINITION: §2023:13.18.40.5
        // rule 6 a) represents "any or all of the leading numeric character positions TO THE LEFT of the decimal
        // point position by the same insertion symbol", and rule 6 b) "ALL of the numeric character positions",
        // whose result "is the same as if the floating insertion editing were defined only to the left of the
        // decimal point position". A string lying WHOLLY to the right of the point matches neither, so the
        // standard defines no image for it — `PIC .$$` and `PIC V--` are not merely unrejected today, they
        // render one the rules do not derive. Table 10 refuses most of these shapes already,
        // because a '9' may not precede a right-of-point floating symbol; what it cannot refuse is the string
        // that has NOTHING to its left but the point itself (`PIC .$$`, `PIC V$$`, `PIC B.++`), which is exactly
        // the residue this rule names.
        int firstFloat = -1;
        for (int r = 0; r < runs; r++) if (IsFloating(r)) { firstFloat = r; break; }
        if (firstFloat >= 0 && syms[firstFloat].At >= dp)
        {
            char atPoint = dp < n ? syms[RunOf(syms, dp)].Kind : '\0';
            string point = atPoint is 'V'
                ? $"the symbol 'V' at symbol position {dp + 1}"
                : dp < n && atPoint == decimalSep
                    ? $"the symbol '{decimalSep}' at symbol position {dp + 1}"
                    : $"the assumed point to the left of the 'P' string at symbol position {dp + 1}";
            return Fail(DiagnosticCatalog.PictureComposition,
                $"the floating insertion string of '{syms[firstFloat].Text}' lies wholly to the RIGHT of the "
                + $"decimal point position ({point}) — for floating insertion, at least one insertion symbol "
                + $"shall be specified to the LEFT of the decimal point position ({EditionInfo.Designated(Rule("SR29", "§1985:VI.5.9.5 GR7"))}"
                + (decimalPointIsComma ? $"; {Swap()} — the rules for the symbol period apply to the symbol comma" : "")
                + $"). {edition.Edition.CiteByChain("§2023:13.18.40.5 GR6", y2002: "§2002:13.16.38.4 GR6", y2014: "§2014:13.18.40.4 GR6")} "
                + "defines the image only for a string that starts left of the point");
        }

        // ── §2023:13.18.40.6 Table 10 — the ORDER question SR2 delegates ("The allowable combinations of symbols for
        // a PICTURE clause are specified in 13.18.40.6, Precedence rules"). Assign every occurrence its role,
        // then require an 'x' for EVERY ordered pair: an 'x' means the column symbol "may precede (BUT NOT
        // NECESSARILY IMMEDIATELY)" the row symbol, so the relation binds non-adjacent pairs too.
        if (!Precedence(syms, cs, char1, char1Extended, dp, decimalSep, grouping, IsFloating, leadingP,
                edition.DialectLevel, (code, why) => Fail(code, why)))
            return null;
        int pCount = pRun >= 0 ? syms[pRun].Count : 0;
        // GR14's two places of the assumed point: a 'P' string at BOTH ends of the digit positions (it is all of them)
        // is the leading one, the reading DecimalPointPosition and the role map above already take.
        return new PictureShape(syms, floating, leadingP: leadingP ? pCount : 0,
            trailingP: !leadingP && trailingP ? pCount : 0);
    }

    /// <summary>The index of the run that holds the symbol at <paramref name="ordinal"/> (a binary search: the runs are
    /// in order and contiguous).</summary>
    private static int RunOf(List<Sym> syms, int ordinal)
    {
        int lo = 0, hi = syms.Count - 1;
        while (lo < hi)
        {
            int mid = (lo + hi + 1) / 2;
            if (syms[mid].At <= ordinal) lo = mid; else hi = mid - 1;
        }
        return lo;
    }

    /// <summary>
    /// The DECIMAL POINT POSITION of a Format-1 character-string, as the SYMBOL ORDINAL the point stands at — so
    /// a symbol at a LOWER ordinal is "to the left of the decimal point position" and one at a higher ordinal is
    /// to its right. 'V' and the decimal separator each state it outright (SR20 has already made them mutually
    /// exclusive); with neither, a LEADING 'P' string puts it immediately to that string's left (§2023:13.18.40.4
    /// GR14 — "The symbol 'P' implies an assumed decimal point that is either — to the left of the string of
    /// 'P's if they indicate the leftmost digit positions in character-string-1; or — to the right of the string
    /// of 'P's if they indicate the rightmost digit positions"), and otherwise it lies past the last symbol,
    /// which makes every symbol left of it.
    /// <para>⛔ ONE DEFINITION for the whole file: SR29 and the Table-10 role assignment both count from it, and
    /// they must agree about which half of a two-row symbol an occurrence takes.</para>
    /// </summary>
    private static int DecimalPointPosition(List<Sym> syms, int n, char decimalSep, bool leadingP, int firstP)
    {
        foreach (var s in syms)
            if (s.Kind == 'V' || s.Kind == decimalSep) return s.At;
        return leadingP ? firstP : n;
    }

    /// <summary>
    /// ⛔ THE ONE DEFINITION OF A FLOATING INSERTION STRING (ISO §2023:13.18.40.5 GR6): which RUN belongs to one. The
    /// composition rules read it here and <see cref="PictureAnalyzer"/>'s geometry and EDITING rules read it from the
    /// <see cref="PictureShape"/> <see cref="Validate"/> returns, so the two can never disagree.
    /// "Floating insertion editing is indicated by specifying a string of at least two IDENTICAL floating
    /// insertion editing symbols. Any of the simple insertion editing symbols embedded in this string or to the
    /// immediate right of this string are part of the string" — and rule 6 b) lets the string span the decimal
    /// point ("The second way is to represent ALL of the numeric character positions by the same insertion
    /// symbol"), so what states the point, the decimal separator or the symbol 'V', continues a run as well:
    /// <c>PIC $$V$</c> is one string, as <c>PIC $$.$</c> is. Floating-ness is therefore an ADJACENCY
    /// property, never a bare occurrence count: <c>PIC +999+</c>, <c>PIC $999$</c> and <c>PIC L999L</c> hold two
    /// FIXED occurrences each (rule 5), which SR24 bounds to one for '+', '-' and the currency symbol.
    /// </summary>
    private static bool[] MarkFloating(List<Sym> syms, char cs, IReadOnlySet<char> char1,
        IReadOnlySet<char> char1Extended, char decimalSep, char grouping)
    {
        int n = syms.Count;
        var floating = new bool[n];
        // "Any of the SIMPLE INSERTION editing symbols embedded in this string or to the immediate right of this
        // string are part of the string" (ISO §2023:13.18.40.5 GR6), plus — by rule 6 b), which represents ALL the
        // numeric character positions — the decimal point, written or implied ('V'). The simple-insertion SET is CobolEdit's, read and not
        // re-spelled (a copy written out at several sites would drift, for instance to {',', 'B'}).
        // A PICTURE EDITING character-1 stays transparent to this walk in EITHER form, for the reason the role map
        // below records: it constrains no neighbour, and breaking a floating run on one would answer a Table-10
        // question the standard does not ask here.
        bool Embedded(char c) => IsEmbedded(c, char1, decimalSep, grouping);
        // ⛔ THE FLOATING INSERTION SYMBOLS are §2023:13.18.40.5 GR6's own list, all four kinds: "The currency
        // symbol, the EXTENDED EDITING SIGN CONTROL SYMBOLS, if specified, and the fixed editing sign control
        // symbols '+' and '-' are used as the floating insertion symbols." The extended ones are exactly the
        // character-1 letters declared with a FOR phrase (SR12), which is why they arrive as their own set
        // rather than being guessed from the character-string: an IS-form character-1 is a SIMPLE insertion
        // symbol (rule 3) and stays transparent to this walk, an extended one is a candidate for the ≥2 test
        // below. Leaving them out is what made `PIC LLLL9.99F` a render GAP — its LLLL is a
        // floating string that no detector saw.
        var floatSymbols = new List<char>(3 + char1Extended.Count) { '+', '-', cs };
        floatSymbols.AddRange(char1Extended);
        foreach (char sym in floatSymbols)
        {
            for (int i = 0; i < n;)
            {
                if (syms[i].Kind != sym) { i++; continue; }
                int last = i, occ = 0;
                for (int j = i; j < n && (syms[j].Kind == sym || Embedded(syms[j].Kind)); j++)
                    if (syms[j].Kind == sym) { last = j; occ += syms[j].Count; }
                if (occ >= 2)
                    for (int j = i; j <= last; j++) if (syms[j].Kind == sym) floating[j] = true;
                i = last + 1;
            }
        }
        return floating;
    }

    /// <summary>Does <paramref name="c"/> continue a floating insertion string it stands inside or to the immediate right
    /// of — a simple insertion symbol, the decimal separator, the symbol 'V', or a PICTURE character-1 (§2023:13.18.40.5 GR6; see
    /// <see cref="MarkFloating"/>)?</summary>
    private static bool IsEmbedded(char c, IReadOnlySet<char> char1, char decimalSep, char grouping) =>
        WiseOwl.Cobol.Runtime.CobolEdit.IsSimpleInsertionSymbol(c, grouping) || c is 'V' || c == decimalSep || char1.Contains(c);

    /// <summary>Does run <paramref name="at"/> continue the floating string of the nearest earlier run of its own kind:
    /// is every run between the two floating-string-transparent (<see cref="IsEmbedded"/>)?</summary>
    private static bool ContinuesEarlierRun(List<Sym> syms, int at, IReadOnlySet<char> char1, char decimalSep,
        char grouping)
    {
        char kind = syms[at].Kind;
        for (int j = at - 1; j >= 0; j--)
        {
            if (syms[j].Kind == kind) return true;
            if (!IsEmbedded(syms[j].Kind, char1, decimalSep, grouping)) return false;
        }
        return false;
    }

    private static IEnumerable<char> Doubled(IReadOnlySet<char> char1, char cs)
    {
        foreach (char c in char1) yield return c;
        yield return 'X';
        yield return '+';
        yield return '-';
        yield return cs;
    }

    /// <summary>The Table-10 walk. Two symbol kinds are POSITION-AMBIGUOUS — a non-floating '+'/'−' is either
    /// the leading or the trailing sign, and a non-floating currency symbol either the leading or the trailing
    /// one — so the assignment is SEARCHED rather than guessed: the string is an allowable combination when SOME
    /// assignment satisfies the matrix. SR24 has already bounded each to one occurrence, so the search is at most
    /// four assignments. Reporting picks the assignment that got FURTHEST, so the message names the pair a reader
    /// would name.
    /// <para><paramref name="dp"/> is the decimal point position from <see cref="DecimalPointPosition"/> — the
    /// ONE derivation of it (SR29 counts from the same one), and what splits the eight two-row symbols into
    /// their left-of-point and right-of-point halves.</para></summary>
    private static bool Precedence(List<Sym> syms, char cs, IReadOnlySet<char> char1,
        IReadOnlySet<char> char1Extended, int dp, char decimalSep, char grouping, Func<int, bool> isFloating,
        bool leadingP, int dialectLevel,
        Action<DiagnosticDescriptor, string> fail)
    {
        // One entry per RUN. A run never straddles the decimal point position: 'V' and the decimal
        // separator are runs of their own, and a leading 'P' string puts the point at its own first symbol, so every
        // symbol of a run is on one side of it and takes the run's role.
        int n = syms.Count;
        var roleA = new PicRole[n];      // the first candidate role
        var roleB = new PicRole[n];      // the second, where the occurrence is position-ambiguous
        var live = new bool[n];
        var floatingExtended = new bool[n];   // a floating extended string: asked what precedes it, never what follows it
        var ambiguous = new List<int>(4);
        for (int i = 0; i < n; i++)
        {
            char c = syms[i].Kind;
            bool left = syms[i].At < dp;
            // ⛔ A PICTURE EDITING character-1 TAKES A TABLE-10 ROLE ONLY WHEN THE STANDARD GIVES IT ONE. The
            // standard gives a Table-10 precedence to 'es' ALONE — "If the EDITING phrase is specified, the
            // precedence of 'es' as related to Table 10 … has the same precedence as the 'cs' symbol in the column
            // and row of non-floating insertion symbols" (§2023:13.18.40.6) — where 'es' is the EXTENDED editing sign
            // control symbol, the FOR form (SR12: "If literal-1 is specified, character-1 is a fixed editing sign
            // control symbol. If the FOR phrase is specified, character-1 is an extended editing sign control
            // symbol"). So a NON-FLOATING extended occurrence is position-ambiguous exactly like a fixed currency
            // symbol, leading (first or second symbol) or trailing (last or penultimate), and is asked of every
            // OTHER symbol by the matrix (`PIC 99L99` places it mid-string, where neither cs role
            // admits it). Three things stay outside the matrix, each for a stated reason:
            //  - the IS form is SIMPLE insertion (§2023:13.18.40.5 GR3) and the standard assigns it no Table-10
            //    precedence, so it constrains no neighbour (`PIC LL EDITING L IS ":"` is the shape SR12 a) names as
            //    sufficient);
            //  - a FLOATING extended string is floating insertion (rule 6), and §2023:13.18.40.6 states the 'cs'
            //    mapping for the NON-floating column and row alone. Rule 6 makes the string stand for "the leading
            //    numeric character positions" (and ends it at "the first character position for which no floating
            //    insertion editing is specified"), so what may PRECEDE it is the floating rows' question — a digit
            //    position before it (`PIC 99LL`) is the blank cell `PIC 99++` and `PIC 99$$` hit — and the string
            //    is asked of the matrix as a floating symbol, left or right of the point, but never ENTERS the
            //    walk's set of seen roles: what may FOLLOW it is not Table 10's to say (Annex D.24's fixed trailing
            //    `F` in `LLLL9.99F`, the adjudicated `PIC LLLZZ9` of SR12 b);
            //  - the ORDER OF ONE CURRENCY-LIKE SYMBOL AGAINST ANOTHER is not the matrix's: the blank
            //    leading-currency-before-trailing-currency cell would refuse the very pairs SR25 ("the first
            //    occurrence of the EDITING phrase shall be for the leftmost symbol … the second … for the rightmost
            //    symbol": Annex D.24's `PIC L9999.99F`) and SR26 (a currency symbol "optionally preceded by
            //    character-1", `PIC L$999`) sanction, so the walk below exempts that one pair of roles and
            //    ValidateEditing asks SR25 itself.
            if (char1.Contains(c))
            {
                if (char1Extended.Contains(c) && !isFloating(i))
                {
                    live[i] = true;
                    roleA[i] = PicRole.CurrencyLeading; roleB[i] = PicRole.CurrencyTrailing; ambiguous.Add(i);
                }
                else if (char1Extended.Contains(c))
                {
                    live[i] = true; floatingExtended[i] = true;
                    roleA[i] = left ? PicRole.FloatCurrencyLeft : PicRole.FloatCurrencyRight;
                }
                else live[i] = false;
                continue;
            }
            live[i] = true;
            // The currency symbol is asked BEFORE the picture letters: at COBOL-85 it may be E or N, which are picture
            // symbols only from COBOL-2002 (§1985:VI.4.5.4 GR11). No edition admits a currency symbol
            // that is one of its own picture symbols, so the order changes nothing else.
            // A fixed currency symbol has the trailing role only from COBOL-2002, which adds "the rightmost symbol in
            // character-string-1" (§2002:13.16.38.2 SR23, §2023:13.18.40.3 SR26). The 1985 chart has one non-floating cs
            // row and column, the leading one: "The currency symbol must be the leftmost character position to be counted
            // in the size of the item except that it can be preceded by either a '+' or a '-' symbol" (§1985:VI.5.9.5
            // GR6), so PIC 999$ and 999$CR are no COBOL-85 character-strings.
            if (c == cs)
            {
                if (isFloating(i)) roleA[i] = left ? PicRole.FloatCurrencyLeft : PicRole.FloatCurrencyRight;
                else if (!EditionInfo.Of(dialectLevel).CurrencySymbolMayTrail) roleA[i] = PicRole.CurrencyLeading;
                else { roleA[i] = PicRole.CurrencyLeading; roleB[i] = PicRole.CurrencyTrailing; ambiguous.Add(i); }
                continue;
            }
            switch (c)
            {
                case 'B' or '0' or '/': roleA[i] = PicRole.SimpleInsertion; break;
                case '9': roleA[i] = PicRole.Digit; break;
                case 'A' or 'X': roleA[i] = PicRole.AlphaNumeric; break;
                case 'S': roleA[i] = PicRole.OperationalSign; break;
                case 'V': roleA[i] = PicRole.ImpliedPoint; break;
                case '1': roleA[i] = PicRole.Boolean; break;
                case 'N': roleA[i] = PicRole.National; break;
                case 'E': roleA[i] = PicRole.Exponent; break;
                case 'Z' or '*': roleA[i] = left ? PicRole.SuppressLeft : PicRole.SuppressRight; break;
                case 'P': roleA[i] = leadingP ? PicRole.ScaleRight : PicRole.ScaleLeft; break;
                case 'C' or 'D': roleA[i] = PicRole.CrDb; break;          // the CR / DB pair
                default:
                    if (c == decimalSep) { roleA[i] = PicRole.DecimalSeparator; break; }
                    if (c == grouping) { roleA[i] = PicRole.Grouping; break; }
                    if (c is '+' or '-')
                    {
                        if (isFloating(i)) { roleA[i] = left ? PicRole.FloatSignLeft : PicRole.FloatSignRight; break; }
                        roleA[i] = PicRole.SignLeading; roleB[i] = PicRole.SignTrailing; ambiguous.Add(i); break;
                    }
                    live[i] = false; break;   // unreachable: the SR2 whitelist admitted nothing else
            }
        }

        // ⛔ THE WALK IS OVER ROLES, NOT OVER PAIRS. The precedence relation's operands are the 24 Table-10
        // roles, so the whole prefix of a character-string is summarised by the SET of roles it has used: a
        // symbol is admissible exactly when every role seen so far is in its row. Carrying that set as a bit
        // mask answers every one of the O(n^2) ordered pairs in one test per symbol. This is not a
        // micro-optimization — `ExpandRepeats` turns `PIC X(30000)` into a 30 000-symbol string (SR4's
        // 63-character limit is on character-string-1 AS WRITTEN, which `X(30000)` obeys), and a pair loop over
        // that is 9x10^8 comparisons inside the binder.
        // A RUN is asked of the matrix once for its first symbol and, when it repeats, once more for its second: by then
        // its own role is in `seen`, and a role whose own row refuses it (the empty S and leading-sign rows) may not
        // repeat. Every later symbol of the run asks the same question again with the same `seen`, so the answer is the
        // second's.
        var role = new PicRole[n];
        int combos = 1 << ambiguous.Count;
        (int First, int Second) worst = (-1, -1);   // SYMBOL ordinals, for the message
        long tests = 0;   // the work the scale gate counts (WalkObserver)
        for (int pick = 0; pick < combos; pick++)
        {
            for (int i = 0; i < n; i++) role[i] = roleA[i];
            for (int k = 0; k < ambiguous.Count; k++)
                if ((pick & (1 << k)) != 0) role[ambiguous[k]] = roleB[ambiguous[k]];
            (int First, int Second) bad = (-1, -1);
            int seen = 0;
            for (int j = 0; j < n && bad.First < 0; j++)
            {
                if (!live[j]) continue;
                for (int occurrence = 0; occurrence < Math.Min(2, syms[j].Count); occurrence++)
                {
                    tests++;
                    int mayPrecede = MayPrecede[(int)role[j]];
                    // A floating extended string is a floating insertion string of the currency kind or the sign kind:
                    // whatever may precede either may precede it (the currency symbol's row admits a leading sign,
                    // the sign's a fixed currency symbol).
                    if (floatingExtended[j])
                        mayPrecede |= MayPrecede[(int)(role[j] == PicRole.FloatCurrencyLeft ? PicRole.FloatSignLeft : PicRole.FloatSignRight)];
                    int refused = seen & ~mayPrecede;
                    // The pair-of-currency-likes exemption (see the role map above): a fixed currency symbol is bounded to
                    // ONE by SR24, so before extended symbols took these roles a currency role was never in `seen` when
                    // a currency role was asked and the exemption removed nothing.
                    if (role[j] is PicRole.CurrencyLeading or PicRole.CurrencyTrailing) refused &= ~CurrencyLikeRoles;
                    if (refused != 0)
                    {
                        // Report the LOWEST refused role's FIRST occurrence — deterministic, and the symbol a
                        // reader would name (the earliest one the row forbids). The run itself holds it when the
                        // refusal is the run's own repetition.
                        var culprit = (PicRole)System.Numerics.BitOperations.TrailingZeroCount(refused);
                        for (int i = 0; i <= j; i++)
                        {
                            tests++;
                            if (live[i] && !floatingExtended[i] && role[i] == culprit) { bad = (syms[i].At, syms[j].At + occurrence); break; }
                        }
                        break;
                    }
                    if (!floatingExtended[j]) seen |= 1 << (int)role[j];
                }
            }
            if (bad.First < 0) { WalkObserver.Value?.Invoke(tests); return true; }
            if (bad.Second > worst.Second || (bad.Second == worst.Second && bad.First > worst.First)) worst = bad;
        }

        WalkObserver.Value?.Invoke(tests);
        // A non-floating EXTENDED character-1 on either side of the pair stands in the cs column and row (§2023:13.18.40.6,
        // closing sentence), which is not obvious from the picture, so the message says it.
        int firstRun = RunOf(syms, worst.First), secondRun = RunOf(syms, worst.Second);
        bool esInPair = IsFixedExtended(syms[firstRun], firstRun) || IsFixedExtended(syms[secondRun], secondRun);
        // Each edition's own rule and words (kb/Work PB7377): the COBOL-85 chart is the 2023 table cell for cell save its one
        // non-floating cs row and column, the leading ones, so the 85 message names its own clause and that difference.
        var edition = EditionInfo.Of(dialectLevel);
        fail(DiagnosticCatalog.PicturePrecedence,
            $"the symbol '{syms[secondRun].Text}' at symbol position {worst.Second + 1} may not follow the symbol "
            + $"'{syms[firstRun].Text}' at symbol position {worst.First + 1}. "
            + edition.Cite(
                "\"A character-string consists of certain allowable combinations of characters in the COBOL character set used as "
                + "symbols\" (§1985:VI.5.9.3 SR2), and the chart of §1985:VI.5.9.6 \"shows the order of precedence when using "
                + "characters as symbols in a character-string\", whose blank intersection here is a prohibition; its fixed "
                + "currency symbol is leftmost, preceded at most by '+' or '-' (§1985:VI.5.9.5 GR6)",
                "Character-string-1 shall consist of an allowable COMBINATION of characters used as picture symbols (ISO "
                + "§2023:13.18.40.3 SR2), and the allowable combinations are §2023:13.18.40.6, Table 10 — Format 1 picture symbol "
                + "order of precedence, whose blank cell here is a prohibition",
                y2002: "Character-string-1 shall consist of an allowable combination of characters from the COBOL character "
                + "repertoire used as symbols (ISO §2002:13.16.38.2 SR2), and the allowable combinations are §2002:13.16.38.5, "
                + "Table 11 — Format 1 picture symbol order of precedence, whose blank cell here is a prohibition",
                y2014: "Character-string-1 shall consist of an allowable combination of characters used as picture symbols (ISO "
                + "§2014:13.18.40.2 SR2), and the allowable combinations are §2014:13.18.40.5, Table 11 — Format 1 picture symbol "
                + "order of precedence, whose blank cell here is a prohibition")
            + (esInPair
                ? ". A non-floating extended editing sign control symbol (a character-1 written with the FOR phrase) "
                  + "\"has the same precedence as the 'cs' symbol in the column and row of non-floating insertion "
                  + "symbols\" (§2023:13.18.40.6), so it may stand only where a fixed currency symbol may: first or "
                  + "second, or last or penultimate"
                : ""));
        return false;

        bool IsFixedExtended(Sym s, int at) => char1Extended.Contains(s.Kind) && !isFloating(at);
    }

    /// <summary>Split the repeat-expanded string into SYMBOLS: one character each, except <c>CR</c> and
    /// <c>DB</c>, which SR12 NOTE 2 makes one symbol apiece ("The symbols 'CR' and 'DB' although consisting of
    /// two characters, are each considered to be a symbol by itself"). The caller's SR2 whitelist has already
    /// guaranteed that a 'C' or 'D' outside such a pair is impossible.
    /// <para>Identical adjacent symbols form one <see cref="Sym"/> run; <c>CR</c> and <c>DB</c> are never
    /// merged, so each stays one symbol whose repetition SR12 b) counts.</para></summary>
    private static List<Sym> Tokenize(string expanded)
    {
        var syms = new List<Sym>();
        var runs = PictureSymbolRuns.Of(expanded).Runs;
        int ordinal = 0, taken = 0;   // `taken`: the first character of this run, already the second half of CR / DB
        for (int r = 0; r < runs.Count; r++)
        {
            var (c, count) = runs[r];
            count -= taken;
            taken = 0;
            // The last 'C' / 'D' of its run opens CR / DB when the next run starts with 'R' / 'B'.
            bool pair = (c == 'C' && r + 1 < runs.Count && runs[r + 1].Symbol == 'R')
                || (c == 'D' && r + 1 < runs.Count && runs[r + 1].Symbol == 'B');
            if (c is 'C' or 'D')
            {
                // The 'C' / 'D' characters before the last are a run of their own (a declared character-1 or the currency
                // symbol; the SR2 whitelist admits no other), and CR / DB is one symbol, never merged with its neighbour.
                int lone = count - (pair ? 1 : 0);
                if (lone > 0) { syms.Add(new Sym(c.ToString(), c, ordinal, lone)); ordinal += lone; }
                if (pair) { syms.Add(new Sym(c == 'C' ? "CR" : "DB", c, ordinal++, 1)); taken = 1; }
                continue;
            }
            if (count == 0) continue;
            syms.Add(new Sym(c.ToString(), c, ordinal, count));
            ordinal += count;
        }
        return syms;
    }
}

/// <summary>
/// The RESOLVED SHAPE of a legal Format-1 character-string: what <see cref="PictureComposition.Validate"/> derived to
/// decide the composition, handed to <see cref="PictureAnalyzer"/>'s geometry and EDITING rules so neither derives it
/// a second time (the PictureParser seam of DESIGN-architecture-review §8.3). It holds the symbol runs,
/// which of them belong to a floating insertion string (§2023:13.18.40.5 GR6, <see cref="PictureComposition"/>'s
/// one definition), and the split of the 'P' string between the leftmost and the rightmost digit positions
/// (§2023:13.18.40.4 GR14), all counted from the ONE list of digit positions the composition rules read.
/// </summary>
internal sealed class PictureShape
{
    /// <summary>The shape of the empty character-string (refused by the caller's SR2 screen before it is read).</summary>
    internal static readonly PictureShape Empty = new([], [], leadingP: 0, trailingP: 0);

    private readonly List<PictureComposition.Sym> runs;
    private readonly bool[] floating;   // one entry per run

    internal PictureShape(List<PictureComposition.Sym> runs, bool[] floating, int leadingP, int trailingP)
    {
        this.runs = runs;
        this.floating = floating;
        LeadingP = leadingP;
        TrailingP = trailingP;
        // §2023:13.18.40.3 SR27 admits one floating string per character-string (the Table-10 walk refuses a second
        // of "+", "-" or the currency symbol, Validate a second extended one), so the first floating run names it.
        for (int r = 0; r < runs.Count; r++)
        {
            if (!floating[r]) continue;
            char symbol = runs[r].Kind;
            int occurrences = 0;
            for (int k = r; k < runs.Count; k++)
                if (floating[k] && runs[k].Kind == symbol) occurrences += runs[k].Count;
            FloatingString = (symbol, occurrences);
            break;
        }
    }

    /// <summary>How many 'P's stand in the LEFTMOST digit positions — the assumed point "to the left of the string of
    /// 'P's" (§2023:13.18.40.4 GR14); 0 when there is no such string. A 'P' string that is every digit position counts
    /// here.</summary>
    public int LeadingP { get; }

    /// <summary>How many 'P's stand in the RIGHTMOST digit positions — the assumed point "to the right of the string of
    /// 'P's" (§2023:13.18.40.4 GR14); 0 when there is no such string.</summary>
    public int TrailingP { get; }

    /// <summary>The floating insertion string's symbol and how many times it occurs in it, or <c>('\0', 0)</c> when
    /// the character-string has none.</summary>
    public (char Symbol, int Occurrences) FloatingString { get; }

    /// <summary>Is any occurrence of <paramref name="letter"/> part of a floating insertion string? — rule 6's own
    /// ADJACENCY test, which is what <c>CobolEdit.EditRule.Floating</c> records for an extended character-1: a bare
    /// occurrence count is not that test, since <c>PIC L999L</c> holds two FIXED occurrences, each rendering its own
    /// sign literal.</summary>
    public bool IsFloating(char letter)
    {
        for (int r = 0; r < runs.Count; r++)
            if (floating[r] && runs[r].Kind == letter) return true;
        return false;
    }

    /// <summary>Which CHARACTER of the repeat-expanded string belongs to a floating insertion string: one entry per
    /// character (the two characters of <c>CR</c> / <c>DB</c> carry their symbol's answer). It tells the FIXED
    /// occurrences of an extended character-1 from its floating string when it has both (<c>PIC LL9L</c>: SR24 counts
    /// the floating string as one symbol and the trailing occurrence as another).</summary>
    public bool[] FloatingMarks()
    {
        int length = 0;
        foreach (var run in runs) length += run.Text.Length * run.Count;
        var marks = new bool[length];
        int at = 0;
        for (int r = 0; r < runs.Count; r++)
        {
            int chars = runs[r].Text.Length * runs[r].Count;
            if (floating[r]) Array.Fill(marks, true, at, chars);
            at += chars;
        }
        return marks;
    }
}
