// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE VALUE-CLAUSE LITERAL SCREEN (ISO §2023:13.18.63.3, the VALUE clause's syntax rules): the one
/// service that decides whether a literal written in a VALUE clause fits the category, range and size of the item it
/// initializes or names a condition of, and returns the literal text that gets STORED. Every format reaches it — the
/// data description entry's format 1 and format 2 (table) literals, the level-88 literals and THROUGH ranges, the
/// group-level VALUE, the report section's printable-item literals and the screen section's literal — and so do the two passes that screen a VALUE
/// after the forest is built (<c>CheckGroupValueDeclarationsPass</c>, <c>CheckValueLiteralClassesPass</c>).
/// <para>It reads nothing but the targeted edition (<see cref="EditionContext"/>: the edition's rules and the
/// diagnostic sink), so the data binder, the report and screen section binders and the passes share one instance
/// (<see cref="DataBinder.ValueLiterals"/>) and a rule added here reaches every format by construction. Reading the
/// literal out of the parse tree (<c>ValueOperandReader.RawValueOperandText</c>) and ordering a condition-name's values
/// (<c>ConditionValueRules.ConditionValueOf</c>, which reads the program's collating sequence) are not screening and stay
/// with the binder that walks the entry.</para>
/// </summary>
internal sealed class ValueLiteralScreen(EditionContext edition)
{
    /// <summary>The targeted edition whose rules the screen applies and whose sink receives its findings.</summary>
    private EditionContext Edition { get; } = edition;

    /// <summary>The boolean VALUE rule at the edition in force (boolean data is COBOL-2002's).</summary>
    private string BooleanValueRule => Edition.Edition.CiteRuleFrom2002(
        "§2002:13.16.61.2 SR6", "§2023:13.18.63.3 SR10", y2014: "§2014:13.18.63.2 SR6");

    /// <summary>The rule that says which class of literal a subject takes that is neither national nor boolean, asked when a national or
    /// boolean literal is written for one: SR2 of a numeric subject; SR4 of an alphabetic, alphanumeric or alphanumeric-edited one; and of
    /// a numeric-edited one, §2023:13.18.63.3 SR6 and SR7, which COBOL-2023 added: in 2002 and 2014 such an item is of the class its usage
    /// gives it, so SR4 or, with usage national, SR5 speaks of it.</summary>
    private string SubjectLiteralRule(PicInfo pic) => pic.Category switch
    {
        PicCategory.Numeric => Edition.Edition.CiteRuleFrom2002("§2002:13.16.61.2 SR2", "§2023:13.18.63.3 SR2", y2014: "§2014:13.18.63.2 SR2"),
        PicCategory.NumericEdited when pic.Usage is Usage.National =>
            Edition.Edition.CiteRuleFrom2002("§2002:13.16.61.2 SR5", "§2023:13.18.63.3 SR6; §2023:13.18.63.3 SR7", y2014: "§2014:13.18.63.2 SR5"),
        PicCategory.NumericEdited =>
            Edition.Edition.CiteRuleFrom2002("§2002:13.16.61.2 SR4", "§2023:13.18.63.3 SR6; §2023:13.18.63.3 SR7", y2014: "§2014:13.18.63.2 SR4"),
        _ => Edition.Edition.CiteRuleFrom2002("§2002:13.16.61.2 SR4", "§2023:13.18.63.3 SR4", y2014: "§2014:13.18.63.2 SR4"),
    };

    /// <summary>How a VALUE operand's text reads as a numeric literal (optional sign, digits, one decimal point —
    /// ISO §2023:8.3.3.3.2 fixed-point; the floating-point form's significand likewise, §2023:8.3.3.3.3: the exponent cannot
    /// make a zero significand nonzero): <see cref="NumericLiteralMagnitude.NotNumeric"/> for a quoted, national,
    /// boolean or figurative operand, else whether the value is zero.</summary>
    private static NumericLiteralMagnitude MagnitudeOfNumericLiteral(string raw) =>
        !NumericLiteral.TryParse(raw, out var parts) ? NumericLiteralMagnitude.NotNumeric
            : parts.IsZero ? NumericLiteralMagnitude.Zero : NumericLiteralMagnitude.NonZero;

    /// <summary>What <see cref="MagnitudeOfNumericLiteral"/> found: no numeric literal at all, the literal zero (any
    /// of its integer and decimal spellings) or a nonzero numeric literal.</summary>
    private enum NumericLiteralMagnitude { NotNumeric, Zero, NonZero }

    /// <summary>The numeric-literal FORM test (§2023:8.3.3.3.2 fixed-point: an optional sign, digits, at most one decimal
    /// point, at least one digit) — the shape a permissive digits-only alphanumeric VALUE must have to be stored as a
    /// number, read through the one numeric-literal split.</summary>
    private static bool IsNumericLiteralForm(string text) => NumericLiteral.TryParse(text, out var parts) && !parts.IsFloating;

    /// <summary>⛔ THE ONE DIGIT-CAPACITY SCREEN OF A PICTURE (ISO §2023:13.18.40.3 SR14): "For data items of
    /// category numeric, and for fixed-point data items of category numeric-edited, the number of digit positions
    /// described by character-string-1 shall range from 1 through 31" — and COBOL-85's own limit is 18
    /// (<see cref="EditionContext.CheckDigitCapacity"/>). It is measured against DIGIT POSITIONS, not the '9' count (a
    /// numeric-edited <c>Z(11)9(8)</c> is 19 positions and <c>Z(35)</c> is 35), and the floating-point form's
    /// capacity is SR15's 1..36 significand digits, checked by the analyzer (DigitPositions is 0
    /// there). A report group entry's PICTURE is "the same clause" as a data description entry's (§2023:13.15.4 GR2), so
    /// both binders ask it HERE; a report entry's `PIC 9(20) SUM …` is refused at COBOL-85 too.
    /// <para>⛔ THE SCREEN'S DOMAIN IS NAMED POSITIVELY: an ANALYSED picture
    /// (<see cref="PicInfo.AnalyzedCategory"/> is null for a recovery profile, whose picture was already rejected) of
    /// category numeric or fixed-point numeric-edited, and a WRITTEN one — the callers pass only an entry that carries
    /// a PICTURE clause, so a PICTURE-less usage (INDEX, the pointers: category numeric, no digit position, no PICTURE
    /// for SR14 to speak of) is out of the domain by construction. The screen is not gated on
    /// <c>DigitPositions &gt; 0</c>, which would let the very count SR14's lower bound forbids skip the
    /// check.</para></summary>
    /// <returns><see langword="true"/> when SR14 refused the count: the entry has no description a later rule may read
    /// (the composite-of-operands and VALUE range rules would each refuse the same mistake again), so the caller binds it
    /// as <see cref="PicInfo.Recovery"/> (kb/Work PB7360).</returns>
    internal bool ScreenPictureDigitCapacity(PicInfo pic, string what) =>
        pic is { IsFloat: false, IsFloatEdited: false }
            && pic.AnalyzedCategory is PicCategory.Numeric or PicCategory.NumericEdited
            && Edition.CheckDigitCapacity(pic.DigitPositions, what);

    /// <summary>⛔ THE ONE VALUE-CLAUSE LITERAL SCREEN — every literal of every VALUE format passes through here,
    /// and the raw text it returns is what gets STORED (unchanged, or the --permissive rewrite of a class-mismatched
    /// literal on a numeric subject).
    /// <para>ISO §2023:13.18.63.3 SR2 ("If the category of the subject of the entry is numeric, all literals in the VALUE
    /// clause shall be numeric and shall be permissible values within the range indicated by the PICTURE clause or
    /// the USAGE clause") is an <b>ALL FORMATS</b> rule, and SR16 carries SRs 10–15 into FORMAT 2 as well
    /// ("Syntax rules 10, 11,12,13,14,and 15 above apply") — so the format-2 (table) literals are governed exactly
    /// as the format-1 one is. They were not: the four checks below sat INLINE at the format-1 call site, and
    /// <c>ValueClauseReader.BuildTableValueSpecs</c>' per-occurrence literals reached the emitter unscreened, so
    /// <c>05 B PIC 9(4) COMP OCCURS 2 VALUE "0012" FROM (1) TO (2)</c> compiled clean at strict 2023 where its
    /// format-1 twin is COBOL1657. The <c>feedback_two_arm_dispatch</c> shape on the VALUE clause's own formats;
    /// extracting the screen is the fix, so a rule added here reaches every format BY CONSTRUCTION.</para>
    /// <para>⛔ <b>And format 3.</b> The level-88 literals — every literal-2, both ends of a
    /// literal-2 THROUGH literal-3 range, and the WHEN SET TO FALSE literal-4 — called
    /// <see cref="ValidateValueCategory"/> directly, SR2's CLASS half only, so `01 W PIC 9(2). 88 C-BIG VALUE
    /// 12345.` compiled clean at every edition (a condition-name that can never be true) while its format-1 twin
    /// `01 W2 PIC 9(2) VALUE 12345.` was COBOL1625. SR2 and SR3 open "ALL FORMATS" and speak of "all literals
    /// in the VALUE clause", so the third arm of the dispatch takes the same funnel, with the
    /// CONDITIONAL VARIABLE's picture as the subject whose range the literal must fit (§2023:13.18.63.4 GR19 gives the
    /// condition-name its conditional variable's characteristics). The funnel's one SIZE rule below stays dark
    /// for it, because <see cref="ValueSubject.ForConditionName"/> carries no size. The report
    /// section's format 4 printable-item literals were the fourth arm, reached by NO part of this funnel but SR6's
    /// edition gate: `03 COLUMN 1 PIC 9(2) VALUE 12345.` printed `45`. They take it too (ReportSectionBinder).</para>
    /// <para>⛔ <b>A subject whose description was already refused is not screened</b> (<see cref="PicInfo.IsRecovery"/>,
    /// asked in <see cref="ValidateValueCategory"/>, the step every format takes). Every sentence of §2023:13.18.63.3 SR2-SR16
    /// is worded by the subject's category, size or usage, and a recovery profile has none the program declared: its
    /// alphanumeric category is a storage placeholder. Asking SR2's class rule of it turned the one refused
    /// <c>PIC 9V(1)99 VALUE 1.5</c> at COBOL-85 into COBOL7078 and then COBOL1657 "the item is alphanumeric"
    /// (kb/Work PB7360). The literal's own rules (its form and digit count, §2023:8.3.3) are the literal screen's and still
    /// apply.</para></summary>
    internal string ScreenValueLiteral(PicInfo pic, string raw, string where, ValueSubject subject)
    {
        if (pic.IsRecovery) return raw;
        // VALUE-clause literal/category conformance for the string-stored 2002 categories (ISO §2023:13.18.63
        // SR5 national / SR10 boolean — the 0898 band, both directions) and SR2's CLASS half.
        // ONE FAULT, ONE VERDICT: a fixed-point literal written in more digits than this compiler allows at the
        // edition (§1985:IV.4.2.2.2.2 "The implementor must allow for numeric literals of 1 through 18 digits in length", the
        // limit at 85; §2023:8.3.3.3.2's 31 from 2002) is refused by the literal screen as a literal (COBOL0801 / COBOL0802), the
        // fault of the literal itself, so no PICTURE range is asked of it here as well. The test is the screen's own: the one
        // count and the one capacity decider.
        string written = raw.Trim();
        bool overCapacity = NumericLiteral.IsFixedPointLiteralForm(written)
            && Edition.Edition.DigitCapacityExcess(NumericLiteral.WrittenDigits(written)) is not null;
        raw = ValidateValueCategory(pic, raw, where, subject);
        // VALUE-clause range/sign conformance for a fixed-point NUMERIC subject (ISO §2023:13.18.63.3 SR2/SR3): a numeric
        // VALUE literal must be a permissible value in the PICTURE range, representable WITHOUT truncation of a
        // leading/trailing nonzero digit (SR2), and a signed literal (either sign) requires a signed subject (SR3). The
        // initializer path (ValueInitializer → EmitText.UnscaledDigitsAtScale) does NO high-order modulo and NO
        // unsigned-magnitude, so absent this bind-time gate an out-of-range / wrong-sign VALUE silently seeds an
        // out-of-range native field (COBOL1625). A NUMERIC-EDITED subject's numeric literal rides the same check
        // (SR6 — converted per the MOVE rules "such that no truncation of digits or sign is required").
        if (!overCapacity && !IsConditionNameNumericOverNumericEdited(pic, raw, subject)
            && pic is { Category: PicCategory.Numeric, IsFloat: false } or { Category: PicCategory.NumericEdited })
            ValidateNumericValue(pic, raw, where, subject);
        // The class of a numeric-edited item's character literal is read off the item's usage. A report or screen entry's is settled
        // here (its own USAGE clause or an enclosing entry's). A data description entry's is not until its
        // groups have handed theirs down, so CheckValueLiteralClassesPass asks the same screen for those.
        if (subject.UsageIsSettled) ScreenNumericEditedLiteralClass(pic, raw, where, subject);
        // (⛔ ALL of §2023:13.18.63.3 SR6 — the formats that admit a numeric literal, the literal-FORM rule AND the edition
        // on which a numeric literal became writable at all — is <see cref="ScreenNumericEditedNumericLiteral"/>'s, reached
        // from ValidateValueCategory above, which is the funnel EVERY format's literal passes through: the item VALUE
        // (formats 1 and 2), the level-88 set (formats 3 and 5, which SR6 does not admit) and the group-level VALUE. One
        // funnel, not a split — see that method's remarks; D21.)
        // (⛔ The SIZE sentences of §2023:13.18.63.3 SR4 are ValidateValueCategory's, for EVERY category they reach:
        // the alphanumeric item AND the numeric-edited item, at every edition. The numeric-edited arm does not
        // sit here behind a hard-coded `DialectLevel >= 2023`, which would be a second copy of the rule with an edition axis
        // the sentence does not have.)
        return raw;
    }

    /// <summary>⛔ THE ONE §2023:13.18.63.3 SR6 SCREEN — in which formats and from which edition a NUMERIC literal may seed a
    /// NUMERIC-EDITED subject, asked once for EVERY general format of the VALUE clause.
    ///
    /// <para><b>The rule.</b> §2023:13.18.63.3 SR6 — "If the item is of category numeric-edited, then, subject to
    /// Syntax rules 2 and 3, literals in formats 1, 2, and 4 of the VALUE clause may be numeric when they shall
    /// be converted to their numeric-edited forms according to the rules for the MOVE statement" — is the ONLY
    /// rule that admits a numeric literal on a numeric-edited subject, and Annex E.3.3 item 43 DATES it: "VALUE
    /// clause, numeric-edited items and numeric literals. It is now permitted to allow numeric-edited data items
    /// to be assigned values specified as numeric literals." A COBOL-2023 addition, so below 2023 a numeric-edited
    /// VALUE required an alphanumeric or national edited-image literal (§2023:13.18.63.3 SR7). EVERY numeric literal
    /// is gated, the literal zero (<c>0</c>, <c>0.0</c>) included: the
    /// last sentence of SR6, "the integer and decimal forms of the literal zero may also be specified for either
    /// format", separates the fixed-point from the floating-point formats INSIDE the 2023 permission and is no
    /// all-edition exemption, and the one zero a numeric-edited item had before 2023 was the FIGURATIVE constant
    /// ZERO (Annex E.2 item 28), which is no numeric literal and stays accepted at every edition.</para>
    ///
    /// <para>⛔ <b>Why it is a method and not four call sites.</b> SR6 was written down TWICE: its literal-FORM
    /// half (fixed-point vs floating-point) sat in <see cref="ValidateValueCategory"/>, which the item VALUE, the
    /// level-88 set and the group-level VALUE all funnel through; its EDITION half sat inline in
    /// <see cref="ScreenValueLiteral"/>, which only the item VALUE reaches. ONE rule, two places, and the two
    /// places covered different formats — the [[two_arm_dispatch]] shape, measured: `01 X PIC ZZ9.99 VALUE 10.`
    /// (format 1) was refused at --std 85 while `01 X PIC ZZ9.99. 88 X-TEN VALUE 10.` (format 3, which no edition admits) was
    /// ACCEPTED there and stored the 2023 edited image ` 10.00`, and a report-section printable item
    /// `10 COLUMN 1 PIC ZZ9.99 VALUE 10.` (format 4 — a format SR6 NAMES) was accepted there too and printed it.
    /// Asking the question in one place, from the funnel every format's literal already passes through, is what
    /// makes the next format automatic.</para>
    ///
    /// <para><b>Formats 3 and 5 are not in SR6's list, so they take no numeric literal at any edition.</b> SR6 admits a
    /// numeric literal in "formats 1, 2, and 4" only; a condition-name's literal over a numeric-edited conditional variable
    /// (format 3, and format 5's content-validation entry) is the edited image SR7 describes, of class alphanumeric or
    /// national. §2023:13.18.63.4 GR19 (a condition-name takes its conditional variable's characteristics) and
    /// §2023:14.9.39.4 GR6 (SET TO TRUE places the literal "according to the rules for the VALUE clause") say how a legal
    /// literal is treated; neither adds a format to a syntax rule that names its formats. Every earlier edition says the
    /// same without SR6's exception: §2014:13.18.63.2 SR4 and §2002:13.16.61.2 SR4 give a class-alphanumeric item (a
    /// numeric-edited item of usage display) alphanumeric literals, SR5 a class-national one national literals, and
    /// §1985:VI.5.15.4 GR1b gives a numeric edited item nonnumeric literals. So the literal is refused with the class rule's
    /// own diagnostic (COBOL1657) and no edition gate, and the screen returns true so no other rule is asked of it (one
    /// mistake, one diagnostic).</para></summary>
    /// <param name="pic">The SUBJECT's picture — the screen asks the category itself rather than trusting a
    /// caller to have asked, because "is this subject numeric-edited" is half the rule.</param>
    /// <param name="raw">The folded literal text, as the one literal-position reader returned it. A literal that
    /// is not numeric at all — an alphanumeric or national edited image, or a figurative — answers no here, so a
    /// caller never has to pre-classify it.</param>
    /// <param name="where">The diagnostic subject phrase (an item, a condition-name, or a report entry).</param>
    /// <param name="subject">Which subject the VALUE clause has: a condition-name's is format 3 or 5.</param>
    /// <returns><see langword="true"/> when the literal is a condition-name's, which no edition admits (refused here).</returns>
    private bool ScreenNumericEditedNumericLiteral(PicInfo pic, string raw, string where, ValueSubject subject)
    {
        if (pic.Category is not PicCategory.NumericEdited || MagnitudeOfNumericLiteral(raw) is NumericLiteralMagnitude.NotNumeric)
            return false;
        if (subject.Kind is ValueSubjectKind.ConditionName)
        {
            bool national = pic.Usage is Usage.National;
            Edition.Error(DiagnosticCatalog.ValueLiteralClass, $"{where}: the VALUE literal {raw} is numeric, but the conditional "
                + $"variable is numeric-edited — a condition-name's literal is the item's edited image, {(national ? "a national" : "an alphanumeric")} "
                + "literal; a numeric literal is admitted only in the data item, table and report formats of the VALUE clause ("
                + Edition.Edition.CiteRule("§1985:VI.5.15.4 GR1b", "§2023:13.18.63.3 SR6; §2023:13.18.63.3 SR7",
                    national ? "§2002:13.16.61.2 SR5" : "§2002:13.16.61.2 SR4", national ? "§2014:13.18.63.2 SR5" : "§2014:13.18.63.2 SR4")
                + ")");
            return true;
        }
        ConstructRegistry.Check(Edition.Edition, Edition.Sink, Constructs.ValueNumericLiteralNumericEdited2023, where);
        return false;
    }

    /// <summary>A condition-name's numeric literal over a numeric-edited conditional variable, which
    /// <see cref="ScreenNumericEditedNumericLiteral"/> refuses at every edition: no range (SR2 through SR6) is asked of it.</summary>
    private static bool IsConditionNameNumericOverNumericEdited(PicInfo pic, string raw, ValueSubject subject) =>
        subject.Kind is ValueSubjectKind.ConditionName && pic.Category is PicCategory.NumericEdited
        && MagnitudeOfNumericLiteral(raw) is not NumericLiteralMagnitude.NotNumeric;

    /// <summary>⛔ THE §2023:13.18.63.3 VALUE-OPERAND SCREEN — the ONE place that decides whether a VALUE clause's
    /// literal may seed its subject, for EVERY subject the rules name: an elementary item, a condition-name's
    /// conditional variable, and a GROUP carrying a group-level VALUE. Returns the raw VALUE text
    /// to STORE — the input unchanged, or (--permissive only) the representable numeric rewrite of a
    /// class-mismatched literal on a numeric subject.
    ///
    /// <para><b>Why a group subject enters HERE rather than a second screen.</b> SR4, SR5 and SR10 each say "the
    /// item" / "the subject of the entry", never "the elementary item": §2023:8.5.2.1 gives a group a class and a
    /// category of its own ("an alphanumeric group item has class and category alphanumeric"; "a bit group item
    /// has class and category boolean"; "a national group item has class and category national"), and
    /// §2023:13.18.29.4 GR1b/GR2b give a bit / national group an as-if PICTURE. So the group is a subject with a
    /// category and a size exactly as an elementary item is, and SR13 sentence 1 — "If the VALUE clause is
    /// specified at the group level, literal-1 shall be of the same category as the group item or shall be a
    /// figurative constant that is permitted in a MOVE statement to a receiving item of that category" — is
    /// those same three rules restated for it. Writing it twice is how the two answers drift.</para>
    ///
    /// <para>⚠ <b>Reached through <see cref="ScreenValueLiteral"/></b> for the item VALUE of formats 1 and 2,
    /// the level-88 literals of format 3 and the report-section literals of format 4 (a literal that
    /// skipped the funnel would never reach SR2's range half), and directly by exactly one other kind of site: the
    /// group-level VALUE (<c>CheckGroupValueDeclarationsPass</c>). A NEW direct caller inherits only ONE of SR2's
    /// two halves — the CLASS half here, never the RANGE half <see cref="ValidateNumericValue"/> carries —
    /// so route it through the funnel unless its subject cannot be of category numeric at all, which is the
    /// group arm's standing reason (§2023:8.5.2.1 gives a group item category alphanumeric, national or
    /// boolean, never numeric).</para>
    ///
    /// <para>⛔ <b>WHICH SUBJECT it is decides which SENTENCES bind</b>, and that decision is
    /// <see cref="ValueSubject"/>'s, never a call site's. SR4/SR5/SR10 are each a sentence PAIR: sentence 1 is a
    /// CLASS rule over "the item" / "the subject of the entry", and sentences 2–3 are a SIZE rule that names only
    /// two subjects — "an elementary item" (bounded by "an <b>explicit</b> PICTURE clause") and a group item
    /// (bounded by "the size of the group item"). A CONDITION-NAME is neither, so it carries no size and the size
    /// arms below stay dark for it (the derivation is on
    /// <see cref="ValueSubject.ForConditionName"/>). Passing the CONDITIONAL VARIABLE's size here would reject
    /// legal source: `01 XV PIC X. 88 XC VALUE "cd".`</para></summary>
    /// <param name="subject">Which of §2023:13.18.63.3's three subjects this VALUE clause has, and the size — if any —
    /// its SR4/SR5/SR10 size sentences measure the literal against. Built ONLY by
    /// <see cref="ValueSubject.ForElementary"/>, <see cref="ValueSubject.ForGroup"/> or
    /// <see cref="ValueSubject.ForConditionName"/>, each of which states its size rule with its citation.</param>
    internal string ValidateValueCategory(PicInfo pic, string raw, string where, ValueSubject subject)
    {
        // A subject whose description was already refused has no category, size or usage to measure the literal against
        // (see ScreenValueLiteral; kb/Work PB7360): one mistake, one diagnostic.
        if (pic.IsRecovery) return raw;
        // A literal whose format the edition lacks (a national, boolean or hexadecimal literal below COBOL-2002) is refused
        // once, by its format gate, and has no class to measure against the subject (kb/Work PB7431).
        if (!LiteralScreen.EditionHasFormat(raw, Edition.Edition)) return raw;
        // ⛔ THE LITERAL'S CLASS COMES FROM THE ONE CLASSIFIER (CobolLiteral.ClassOf): raw-text
        // tests (`raw[1] is '"'`) would refuse the Format-2 hexadecimal spellings NX"…" / BX"…" (§2023:8.3.3.5.2 /
        // §2023:8.3.3.4.2 — the SAME class as N"…" / B"…") and every `ALL literal` figurative, whose class is
        // literal-1's (§2023:8.3.3.6.3 SR2 / §2023:14.9.25.4 GR7 Table 17). `ALL "AB"` (an alphanumeric literal-1) stays
        // illegal for a national or boolean item; `ALL SPACES` / `ALL ZEROS` is the figurative WORD (legal).
        LiteralClass? lit = CobolLiteral.ClassOf(raw);
        // THE one §2023:8.3.3.6.2 operand classifier decides which FORMAT this operand is, so the
        // validator, the VALUE initializer, the SET store and the condition test all part the same text the same
        // way. NULL/NULLS stays out (includeNull: false) — it is not a character figurative and this rule's
        // national/alphanumeric allowance never covered it.
        var figOp = FigurativeConstants.Classify(raw, includeNull: false);
        string? allRaw = figOp.AllLiteral;
        LiteralClass? allLit = allRaw is null ? null : CobolLiteral.ClassOf(allRaw);
        bool isNatLit = lit is LiteralClass.National || allLit is LiteralClass.National;
        bool isBoolLit = lit is LiteralClass.Boolean || allLit is LiteralClass.Boolean;
        bool isPlainString = lit is LiteralClass.Alphanumeric;
        bool isNumeric = raw.Length >= 1 && (char.IsAsciiDigit(raw[0]) || raw[0] is '+' or '-' or '.');
        bool isFloatLit = isNumeric && WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsFloatingPointForm(raw);
        bool isAllQuoted = allLit is LiteralClass.Alphanumeric;
        // Formats 1-5 — the KEYWORD figuratives, each of which admits the optional word ALL, both in the spelling
        // the parse tree glues ("ALLSPACES") and in the one it preserves. The word table is FigurativeConstants'
        // (it is not written out a second time here).
        bool isZeroWord = figOp.Kind is 'Z';
        bool isNationalFigurative = figOp.Kind is not null;
        // ⛔ SR6's FORMAT and EDITION halves, asked HERE rather than at one caller, so they reach every VALUE format this
        // funnel serves — the item VALUE (formats 1 and 2), the level-88 set (formats 3 and 5) and the group-level
        // VALUE. See ScreenNumericEditedNumericLiteral for the rule. A condition-name's numeric literal it refused is
        // asked nothing more.
        if (ScreenNumericEditedNumericLiteral(pic, raw, where, subject)) return raw;
        // §2023:8.3.3.6.3 SR1a's ALL half: a numeric subject restricts its VALUE literals to numeric
        // ones (§2023:13.18.63.3 SR2), so ZERO is admitted only WITHOUT the ALL phrase. Classify carries the written
        // ALL (so ALL ZEROS is not read as ZERO here). The edition edge is the gate's (VCR 7.28).
        if (pic.Category is PicCategory.Numeric && isZeroWord && figOp.BeginsWithAll)
            FigurativeAssociation.GateAllZeroAsNumeric(Edition.Edition, Edition.Sink,
                $"{where} (VALUE ALL {raw.Trim()[3..].TrimStart()})");   // the parse text glues the two words
        // §2023:8.3.3.6.3 SR3 (§2002:8.3.1.2.5.2 SR3, §2014:8.3.1.2.5.2 SR3): an ALL literal of more than one character is not
        // associated with a numeric-edited item, whichever format of the VALUE clause writes it. COBOL-85 admits it as obsolete. A
        // numeric subject is not asked: no ALL literal is a numeric literal (SR2, below). A boolean literal-1 is refused by its
        // class alone.
        if (pic.Category is PicCategory.NumericEdited && allRaw is not null && !isBoolLit)
            FigurativeAssociation.GateSr3(Edition.Edition, Edition.Sink, CobolLiteral.Decode(allRaw).Length, pic.Category,
                $"{where}, literal ALL {allRaw.Trim()}");
        switch (pic.Category)
        {
            // ── The numeric literal's FORM vs the subject's (the floating-point form is ISO §2023:8.3.3.3.3):
            //    a FIXED-POINT numeric subject takes a floating-point literal at its EXACT value (§2023:8.3.3.3.3 GR5 —
            //    significand × 10^exponent; SR2's "numeric ... representable exactly", checked on the expanded text
            //    downstream by ValidateNumericValue) — the raw text is REWRITTEN to that fixed-point value here, once,
            //    so no later reader (the carrier initializer, a level-88 membership test) meets an E-form it cannot
            //    scale (before this the emitter wrote `15EL` and Roslyn failed with CS0595). A FLOAT-usage subject
            //    keeps the floating form (its initializer is a binary64 literal).
            //    A literal whose exponent §2023:8.3.3.3.3 SR3 has refused is not expanded: it travels as
            //    written, and ValidateNumericValue asks nothing more of it.
            case PicCategory.Numeric when isFloatLit && !pic.IsFloat:
                return NumericLiteral.TryExpandFloatingPoint(raw, out string expanded) ? expanded : raw;
            //    A numeric literal (either form) seeding a FLOAT-SHORT / FLOAT-LONG / FLOAT-BINARY-32/64 subject shall be
            //    "a permissible value within the range indicated by ... the USAGE clause" (§2023:13.18.63.3 SR2) — the
            //    receiver's binary form (a value beyond it would become an overflowing C# double literal, CS0594).
            //    A literal whose form SR2/SR3/SR4 refused is not judged again for its value.
            case PicCategory.Numeric when isNumeric && pic.IsFloat
                && SpecialNamesBinder.FloatingFormIssue(raw, Edition.Edition.Year) is NumericLiteral.FloatingLiteralIssue.None
                && !NumericLiteral.FitsBinaryFloat(raw, pic.IsSingle):
                Edition.Error(DiagnosticCatalog.FloatingLiteral, $"{where}: the VALUE literal {raw} lies outside the range of the "
                    + $"item's {(pic.IsSingle ? "binary32" : "binary64")} ({UsageFamilies.UsageWord(pic.Usage)}) "
                    + "usage — a numeric VALUE shall be a permissible value within the range the USAGE indicates (ISO " + Edition.Edition.CiteFrom2002("§2002:13.16.61.2 SR2", "§2023:13.18.63.3 SR2", y2014: "§2014:13.18.63.2 SR2") + "; "
                    + "the exponent range is implementor-defined, " + Edition.Edition.CiteFrom2002("§2002:8.3.1.2.2.2 SR3", "§2023:8.3.3.3.3 SR3", y2014: "§2014:8.3.1.2.2.2 SR3") + ")");
                return raw;
            //    SR2's second sentence — "The values specified shall be representable exactly in the subject of the entry, without truncation of
            //    leading or trailing nonzero digits" — with exception b) for "a standard binary floating-point usage and the value is a noninteger
            //    literal". ⛔ THE TERM IS THE LITERAL'S FORM: "An integer literal is a fixed-point numeric literal that contains no decimal point"
            //    (§2023:8.3.3.3.2), so 16777217 is refused in a FLOAT-BINARY-32 item, which holds 24 significant bits, while 16777217.0 and
            //    1.6777217E+7 are rounded. The other binary usages (FLOAT-SHORT, FLOAT-LONG, FLOAT-EXTENDED) are exception a), implementor-defined.
            case PicCategory.Numeric when isNumeric && !isFloatLit && UsageFamilies.IsStandardBinaryFloat(pic.Usage)
                && !NumericLiteral.IntegerIsExactInBinaryFloat(raw, pic.IsSingle):
                Edition.Error(DiagnosticCatalog.ValueNumericOutOfRange, $"{where}: the VALUE literal {raw} is not representable exactly in the item's "
                    + $"{(pic.IsSingle ? "FLOAT-BINARY-32 usage (24" : "FLOAT-BINARY-64 usage (53")} significant bits) — an integer literal shall not lose a nonzero "
                    + "digit; only a noninteger literal may be rounded (ISO " + Edition.Edition.CiteFrom2014("§2014:13.18.63.2 SR2", "§2023:13.18.63.3 SR2") + ")");
                return raw;
            //    §2023:13.18.63.3 SR6 — a numeric-edited subject's numeric literal shall be of ITS form: "literals for
            //    fixed-point formats shall be specified as fixed-point, while literals for floating-point formats
            //    shall be specified as floating-point, though the figurative constant ZERO or ZEROES and the integer
            //    and decimal forms of the literal zero may also be specified for either format" (D21). The rule
            //    reaches formats 1, 2 and 4 of the VALUE clause — this funnel serves the item VALUE and the level-88 set.
            //    Below COBOL-2023 a numeric literal in a numeric-edited item's VALUE is its gate's alone
            //    (value-numeric-literal-numeric-edited-2023, ScreenNumericEditedNumericLiteral), so SR6 is not asked (kb/Work PB7430).
            case PicCategory.NumericEdited when isFloatLit && !pic.IsFloatEdited
                && !Edition.GateRefuses(Constructs.ValueNumericLiteralNumericEdited2023):
                Edition.Error(DiagnosticCatalog.ValueEditedLiteralForm, $"{where}: the VALUE literal {raw} is a floating-point "
                    + "numeric literal but the item is a fixed-point numeric-edited item — literals for fixed-point formats "
                    + "shall be specified as fixed-point (ISO §2023:13.18.63.3 SR6)");
                return NumericLiteral.TryExpandFloatingPoint(raw, out string editedExpansion) ? editedExpansion : raw;
            case PicCategory.NumericEdited when pic.IsFloatEdited && isNumeric && !isFloatLit && MagnitudeOfNumericLiteral(raw) is NumericLiteralMagnitude.NonZero
                && !Edition.GateRefuses(Constructs.ValueNumericLiteralNumericEdited2023):
                Edition.Error(DiagnosticCatalog.ValueEditedLiteralForm, $"{where}: the VALUE literal {raw} is a fixed-point "
                    + "numeric literal but the item is a floating-point numeric-edited item — its VALUE shall be a "
                    + "floating-point literal, ZERO, or the literal zero (ISO §2023:13.18.63.3 SR6)");
                return raw;
            // National: an N"…" literal or a figurative constant (§2023:8.3.3.6.4 GR1/GR6/GR7 — SPACE/QUOTE/HIGH/
            // LOW/ZERO, incl. their ALL-prefixed forms). Plain strings, B"…", numeric, and ALL "literal" are
            // illegal.
            case PicCategory.National when isPlainString || isBoolLit || isNumeric || isAllQuoted
                    || !(isNatLit || isNationalFigurative):
                Edition.Error(DiagnosticCatalog.ValueNationalLiteralRule, $"{where}: the VALUE of a national data item shall be a national "
                    + $"literal (N\"…\") or a figurative constant ({Edition.Edition.CiteRule("§2023:13.18.63.3 SR5", "§2023:13.18.63.3 SR5", y2002: "§2002:13.16.61.2 SR5", y2014: "§2014:13.18.63.2 SR5")})");
                break;
            // SR5 sentences 2 and 3 — ONE sentence pair, ONE arm: "National literals in the VALUE clause of an
            // elementary item shall not exceed the size indicated by an explicit PICTURE clause. National
            // literals in the VALUE clause of a national group item shall not exceed the size of the group item."
            // The limit is the SUBJECT's (ValueSubject.SizePositions), never pic.Length: a DYNAMIC LENGTH item's
            // picture indicates no size, and a CONDITION-NAME subject indicates none at all (the derivations are
            // on ValueSubject.ForElementary and .ForConditionName — both were live rejections of legal source).
            case PicCategory.National when lit is LiteralClass.National
                    && subject.SizePositions is { } natLimit && CobolLiteral.Decode(raw).Length > natLimit:
                Edition.Error(DiagnosticCatalog.ValueNationalLiteralRule, $"{where}: the VALUE national literal exceeds the item's "
                    + $"{natLimit} national positions ({Edition.Edition.CiteRule("§2023:13.18.63.3 SR5", "§2023:13.18.63.3 SR5", y2002: "§2002:13.16.61.2 SR5", y2014: "§2014:13.18.63.2 SR5")})");
                break;
            // Boolean: a B"…" literal or figurative ZERO (incl. ALL ZEROS) — no boolean SPACE/QUOTE/HIGH/LOW
            // exists (§2023:14.9.25.3 SR7 posture).
            case PicCategory.Boolean when !isBoolLit && !isZeroWord:
                Edition.Error(DiagnosticCatalog.ValueBooleanLiteralRule, $"{where}: the VALUE of a boolean data item shall be a boolean "
                    + $"literal (B\"…\") or the figurative constant ZERO ({BooleanValueRule})");
                break;
            // SR10 sentences 2 and 3 — the same sentence pair as SR5's, over boolean positions: an elementary
            // item's explicit PICTURE, or "the size of the group item" for a bit group item (whose positions are
            // §2023:8.5.1.6.3's bit extent, DataItem.AsIfPic).
            case PicCategory.Boolean when lit is LiteralClass.Boolean
                    && subject.SizePositions is { } boolLimit && CobolLiteral.Decode(raw).Length > boolLimit:
                Edition.Error(DiagnosticCatalog.ValueBooleanLiteralRule, $"{where}: the VALUE boolean literal exceeds the item's "
                    + $"{boolLimit} boolean positions ({BooleanValueRule})");
                break;
            // ⛔ A NUMERIC-EDITED SUBJECT'S CHARACTER LITERAL IS §2023:13.18.63.3 SR7's, AND SR7 IS NOT ASKED HERE.
            //   Every other arm of this screen reads the subject's CATEGORY, which entry bind
            //    has settled; SR7 reads its CLASS, and §2023:8.5.2.1 Table 2 makes a numeric-edited item's class its
            //    USAGE ("Numeric-edited (if usage is display)" under class alphanumeric, "Numeric-edited (if
            //    usage is national)" under class national) — a fact §2023:13.18.60.4 GR1 group inheritance can still
            //    change after this point. The verdict therefore belongs to
            //    <see cref="ScreenNumericEditedLiteralClass"/>, asked once the usage is settled. Excluding the
            //    category from the cross-category arm below is what keeps a CONFORMING `PIC ZZ9 USAGE NATIONAL
            //    VALUE N"  1"` from being refused here as "a national literal may seed only its own category".
            case not (PicCategory.National or PicCategory.Boolean)
                    when isBoolLit || isNatLit && pic.Category is not PicCategory.NumericEdited:
                Edition.Error(isNatLit ? DiagnosticCatalog.ValueNationalLiteralRule : DiagnosticCatalog.ValueBooleanLiteralRule,
                    $"{where}: a {(isNatLit ? "national (N\"…\")" : "boolean (B\"…\")")} "
                    + $"literal may seed only a data item of its own category ({SubjectLiteralRule(pic)})");
                break;
            // ── §2023:13.18.63.3 SR2: a NUMERIC subject takes numeric literals (and figurative ZERO) only.
            //    A digits-only alphanumeric literal (or a digits-only ALL "literal" repeated to the digit width) is
            //    the representable vendor leniency: error strict, warning + the number under --permissive; a
            //    character figurative (SPACE / QUOTE / HIGH-VALUE / LOW-VALUE) is stored as ZERO under --permissive
            //    (a native numeric holds no character fill — said in the warning); anything else is an error on
            //    both axes (the former path rendered it as a numeric initializer and the C# backend crashed).
            case PicCategory.Numeric when isPlainString || isAllQuoted:
            {
                string content = CobolLiteral.Decode(isAllQuoted ? allRaw! : raw);
                if (isAllQuoted && content.Length > 0 && content.All(char.IsAsciiDigit))
                    // ALL "digits" repeats to the receiver's DIGIT positions — §2023:8.3.3.6.4 GR2, through THE one
                    // fold (EmitText.RepeatToWidth → the runtime's CobolString.FigToWidth), which is where
                    // MoveEmitter.AllDigitFill takes the same rule from. It was open-coded here:
                    // a second copy of GR2 that could drift from the runtime the emitted code measures against.
                    content = WiseOwl.Cobol.Runtime.CobolString.FigToWidth(content, Math.Max(pic.Digits, 1));
                if (IsNumericLiteralForm(content))
                {
                    Edition.Removed(DiagnosticCatalog.ValueLiteralClass.Code, $"{where}: the VALUE literal "
                        + $"{raw} is alphanumeric but the item is numeric — all literals in the VALUE clause of a "
                        + $"numeric item shall be numeric ({Edition.Edition.CiteRule(subject.Rule1985("§1985:VI.5.15.4 GR1a", "§1985:XIII.3.22.4 GR1a"), "§2023:13.18.63.3 SR2",
                            y2002: "§2002:13.16.61.2 SR2",
                            y2014: "§2014:13.18.63.2 SR2")}); under --permissive it is stored as "
                        + $"the number {content.Trim()}");
                    return Edition.Permissive ? content.Trim() : raw;
                }
                Edition.Error(DiagnosticCatalog.ValueLiteralClass, $"{where}: the VALUE literal {raw} is not a "
                    + $"numeric literal and the item is numeric ({Edition.Edition.CiteRule(subject.Rule1985("§1985:VI.5.15.4 GR1a", "§1985:XIII.3.22.4 GR1a"), "§2023:13.18.63.3 SR2",
                        y2002: "§2002:13.16.61.2 SR2",
                        y2014: "§2014:13.18.63.2 SR2")})");
                return raw;
            }
            case PicCategory.Numeric when isNationalFigurative && !isZeroWord:
                Edition.Removed(DiagnosticCatalog.ValueLiteralClass.Code, $"{where}: the figurative constant "
                    + $"{raw} is not a numeric literal — the VALUE of a numeric item shall be numeric or ZERO ("
                    + $"{EditionInfo.Designated(Edition.Edition.Cite(subject.Rule1985("§1985:VI.5.15.4 GR1a", "§1985:XIII.3.22.4 GR1a"), "§2023:13.18.63.3 SR2",
                        y2002: "§2002:13.16.61.2 SR2",
                        y2014: "§2014:13.18.63.2 SR2"))}); under --permissive the item is initialized to ZERO (a native numeric item "
                    + "holds no character fill)");
                return Edition.Permissive ? "0" : raw;
            // ── SR4 sentence 1: an alphabetic / alphanumeric / alphanumeric-edited subject takes alphanumeric
            //    literals only. On an ELEMENTARY subject a numeric literal is the vendor leniency (the digits,
            //    left-justified, as MOVE would store them): error strict, warning + that store under --permissive.
            //    On a GROUP subject there is no such store — §2023:13.18.63.4 GR5 deposits the operand's CHARACTERS
            //    over the group area and a numeric literal has none, so SR13 sentence 1's "shall be of the same
            //    category as the group item" is an error on both axes (`01 GN VALUE 1234. 05 N1 PIC X(2). 05 N2 PIC X(2).` is refused, not seeded as SPACES).
            case PicCategory.Alphanumeric when isNumeric && IsNumericLiteralForm(raw) && subject.IsGroup:
                Edition.Error(DiagnosticCatalog.ValueLiteralClass, $"{where}: the VALUE literal {raw} is numeric "
                    + "but the subject is an alphanumeric group item — a group-level VALUE literal shall be of the "
                    + "same category as the group item, or a figurative constant permitted in a MOVE statement to "
                    + "a receiving item of that category ("
                    + Edition.Edition.CiteRule("§1985:VI.5.15.6 GR3",
                        "§2023:13.18.63.3 SR13; §2023:8.5.2.1 — an alphanumeric group item has class and category alphanumeric",
                        y2002: "§2002:13.16.61.2 SR11; §2002:8.5.2 — an alphanumeric group item has class and category alphanumeric",
                        y2014: "§2014:13.18.63.2 SR12; §2014:8.5.2 — an alphanumeric group item has class and category alphanumeric")
                    + ")");
                break;
            case PicCategory.Alphanumeric when isNumeric && IsNumericLiteralForm(raw):
                Edition.Removed(DiagnosticCatalog.ValueLiteralClass.Code, $"{where}: the VALUE literal {raw} is "
                    + "numeric but the item is alphabetic / alphanumeric / alphanumeric-edited — its VALUE literals "
                    + $"shall be alphanumeric ({Edition.Edition.CiteRule(subject.Rule1985("§1985:VI.5.15.4 GR1b", "§1985:XIII.3.22.4 GR1b"), "§2023:13.18.63.3 SR4",
                        y2002: "§2002:13.16.61.2 SR4",
                        y2014: "§2014:13.18.63.2 SR4")}); under --permissive the literal's characters are "
                    + "stored as MOVE would store them");
                break;
            // ── SR4 sentences 2 and 3 — THE THIRD ARM of the size rule, which had no implementation at all while
            //    its national (SR5) and boolean (SR10) twins had theirs above: "Alphanumeric literals in the VALUE
            //    clause of an elementary item shall not exceed the size indicated by an explicit PICTURE clause.
            //    Alphanumeric literals in the VALUE clause of an alphanumeric group item shall not exceed the size
            //    of the group item." Measured on c86e0bf1, both silently TRUNCATED: `01 E1 PIC X(2) VALUE "ABCD".`
            //    displayed `AB`, and `01 GZ VALUE "ABCDEF". 05 O1 PIC X(2). 05 O2 PIC X(2).` displayed `ABCD`.
            //   Scoped to a plain alphanumeric literal: a FIGURATIVE constant is repeated and
            //    truncated to the subject's size BY RULE (§2023:8.3.3.6.4 GR2, which names the VALUE clause), so
            //    `01 GH VALUE ALL "XYZ".` over four positions is conforming source seeding `XYZX`.
            case PicCategory.Alphanumeric when lit is LiteralClass.Alphanumeric
                    && subject.SizePositions is { } alnumLimit && CobolLiteral.Decode(raw).Length > alnumLimit:
                Edition.Error(DiagnosticCatalog.ValueLiteralOversize, $"{where}: the VALUE alphanumeric literal "
                    + $"({CobolLiteral.Decode(raw).Length} characters) exceeds the "
                    + $"{(subject.IsGroup ? $"group item's {alnumLimit} character positions"
                                          : $"item's {alnumLimit} character positions indicated by its PICTURE clause")}"
                    + $" ({subject.CharacterSizeRule(Edition.Edition)})");
                break;
            // ── The SAME sentence on a NUMERIC-EDITED elementary subject. SR4's size sentences name
            //    "Alphanumeric literals in the VALUE clause of an elementary item", not the categories of the sentence
            //    before them, and a numeric-edited item of usage DISPLAY is of class alphanumeric (§2023:8.5.2.1 Table 2),
            //    so the alphanumeric literal that seeds it (SR7) is measured against the edited PICTURE's size, the
            //    editing characters counted. The sentence is in ISO/IEC 1989:2002 (§2002:13.16.61.2 SR4, and SR8: "Editing characters
            //    in a picture character-string are included in determining the size of the data item"), 2014
            //    (§2014:13.18.63.2 SR4, SR8) and 2023 alike, so there is NO edition test and no construct row here: Annex E.2 item 27 describes
            //    the content of a literal that fits, not this length rule. The same Error at every edition as the
            //    alphanumeric arm above (a truncating --permissive store is no response to a "shall"). 1985: no text
            //    is held and the 2002 Annex F.1 list of 1985-to-2002 changes names no VALUE-literal size change, so
            //    the rule is read as 1985's too, as the unconditional alphanumeric arm already does. The size is the
            //    SUBJECT'S, so a CONDITION-NAME subject, which carries none, stays dark. A national
            //    literal on a USAGE NATIONAL numeric-edited item is SR7's class half AND SR5's size half, both asked
    //    once the usage is resolved (ScreenNumericEditedLiteralClass).
            case PicCategory.NumericEdited when lit is LiteralClass.Alphanumeric
                    && subject.SizePositions is { } editedLimit && CobolLiteral.Decode(raw).Length > editedLimit:
                Edition.Error(DiagnosticCatalog.ValueNumericEditedOversize, $"{where}: the VALUE literal "
                    + $"({CobolLiteral.Decode(raw).Length} characters) exceeds the numeric-edited item's "
                    + $"{editedLimit}-character edited size ({subject.CharacterSizeRule(Edition.Edition)})");
                break;
        }
        return raw;
    }

    /// <summary>⛔ THE ONE §2023:13.18.63.3 SR7 SCREEN, for every format of the VALUE clause: <i>"If the item is of category
    /// numeric-edited and the literal is of class alphanumeric or national, the class of the literal shall conform to that of the data
    /// item, if the class is otherwise undefined, then the class of the data item shall be that of the literal."</i>
    /// <para>It is the one VALUE-literal rule that reads the subject's CLASS instead of its category. §2023:8.5.2.1 Table 2 makes the
    /// class of a numeric-edited item its USAGE, alphanumeric when it is display and national when it is national, so the caller asks
    /// once the usage is settled: <c>CheckValueLiteralClassesPass</c> for the data description entry (formats 1, 2, 3 and 5), after
    /// §2023:13.18.60.4 GR1 inheritance, and <see cref="ScreenValueLiteral"/> for the report group description entry (format 4) and the
    /// screen description entry, whose usage is settled when it is read. COBOL-2002 and 2014 state the same through the rule of the item's class (SR4 or SR5).</para>
    /// <para>A NUMERIC literal is SR2/SR6's business, and a figurative constant takes the receiver's class (§2023:8.3.3.6), so neither
    /// reaches the test. SR7's third clause has no site in this model: §2023:13.18.60.3 SR13 implies a usage for every item given none,
    /// so a numeric-edited item's class is always defined.</para>
    /// <para>The SIZE of a national literal lives beside it: once the class conforms, §2023:13.18.63.3 SR5 sentence 2, "National
    /// literals in the VALUE clause of an elementary item shall not exceed the size indicated by an explicit PICTURE clause", measures it
    /// against the edited picture's positions, the editing characters counted. Its alphanumeric twin is the SR4 arm of
    /// <see cref="ValidateValueCategory"/>, which needs no usage. <paramref name="subject"/> is the one the entry-bind screen builds, so
    /// a CONDITION-NAME subject, which indicates no size, stays dark for this arm exactly as for that one.</para></summary>
    internal void ScreenNumericEditedLiteralClass(PicInfo pic, string raw, string where, ValueSubject subject)
    {
        if (pic.Category is not PicCategory.NumericEdited) return;
        // A literal whose format the edition lacks has no class to conform (kb/Work PB7431).
        if (!LiteralScreen.EditionHasFormat(raw, Edition.Edition)) return;
        LiteralClass? lit = CobolLiteral.ClassOf(raw);
        LiteralClass? allLit = CobolLiteral.AllLiteralRaw(raw) is { } allRaw ? CobolLiteral.ClassOf(allRaw) : null;
        bool isNatLit = lit is LiteralClass.National || allLit is LiteralClass.National;
        bool isAlnumLit = lit is LiteralClass.Alphanumeric || allLit is LiteralClass.Alphanumeric;
        if (!isNatLit && !isAlnumLit) return;   // a numeric literal, a boolean literal or a figurative — not SR7's
        bool isNatItem = pic.Usage is Usage.National;
        if (isNatLit == isNatItem)
        {
            if (lit is LiteralClass.National && subject.SizePositions is { } natLimit
                && CobolLiteral.Decode(raw).Length > natLimit)
                Edition.Error(DiagnosticCatalog.ValueNationalLiteralRule, $"{where}: the VALUE national literal "
                    + $"exceeds the numeric-edited item's {natLimit} national positions ({Edition.Edition.CiteRule("§2023:13.18.63.3 SR5", "§2023:13.18.63.3 SR5", y2002: "§2002:13.16.61.2 SR5", y2014: "§2014:13.18.63.2 SR5")})");
            return;
        }
        Edition.Error(DiagnosticCatalog.ValueLiteralClassNumericEdited, $"{where}: the VALUE literal {raw} is of class "
            + $"{(isNatLit ? "national" : "alphanumeric")}, but the numeric-edited item is of usage "
            + $"{(isNatItem ? "NATIONAL and therefore of class national" : "DISPLAY and therefore of class alphanumeric")}"
            + " — the class of the literal shall conform to that of the data item ("
            // COBOL-2002 and 2014 have no rule of their own for a numeric-edited item: the rule of the class its usage
            // gives it (alphanumeric items SR4, national items SR5) and the table of categories to classes say it.
            + $"{Edition.Edition.CiteRuleFrom2002($"§2002:13.16.61.2 {(isNatItem ? "SR5" : "SR4")}", "§2023:13.18.63.3 SR7", y2014: $"§2014:13.18.63.2 {(isNatItem ? "SR5" : "SR4")}")}; "
            + $"{Edition.Edition.CiteFrom2002("§2002:8.5.2 Table 3", "§2023:8.5.2.1 Table 2", y2014: "§2014:8.5.2 Table 3")})");
    }

    /// <summary>ISO §2023:13.18.63.3 SR2/SR3: a numeric VALUE literal on a fixed-point numeric subject shall be a
    /// permissible value within the range the PICTURE indicates, representable EXACTLY in the subject "without
    /// truncation of leading or trailing nonzero digits" (SR2), and a signed numeric literal requires a signed
    /// subject (SR3). Both are syntax rules ('shall'), so the only conforming response to a violation is a
    /// compile-time diagnostic (COBOL1625) — never the legacy lenient truncating/sign-dropping store, which the
    /// typed-native initializer would otherwise perform (ValueInitializer emits the literal verbatim through
    /// <c>EmitText.UnscaledDigitsAtScale</c>, which does NO high-order modulo and NO unsigned magnitude).
    /// <para>The NUMERIC-EDITED subject rides the same check: SR6 converts its numeric literal "according
    /// to the rules for the MOVE statement, such that no truncation of digits or sign is required" and SR3 admits a
    /// signed literal only for "a numeric-edited data item with a representation of a sign". A fixed-point edited
    /// picture's stored span is its DIGIT POSITIONS (9 / Z / * / the floating-insertion digit positions) at the
    /// MASK's scale (the '.' or V, P-scaled — <c>CobolEdit.MaskScale</c>, the same scale every edited store aligns
    /// to); a FLOATING-POINT numeric-edited picture (D21) holds a literal iff its significand's nonzero digit
    /// run fits the mask's significand digits and its normalized exponent lies within the exponent field's range
    /// (<c>CobolEdit.FloatMask</c>, the ONE parser of the form).</para></summary>
    /// <remarks>
    /// The subject's stored ('9') digit positions are modeled by their power-of-ten exponents. Uniformly across an
    /// implied point (V), a leading-P, and a trailing-P scaled picture — given <see cref="PicInfo.Digits"/> stored
    /// digits and the signed <see cref="PicInfo.Scale"/> (trailing P ⇒ negative, leading P ⇒ &gt; Digits; ISO
    /// §2023:13.18.40.4) — the lowest stored exponent is <c>-Scale</c> and the highest is <c>Digits - Scale - 1</c>. The
    /// literal is representable exactly iff every NONZERO digit of the literal lands within <c>[low, high]</c>; a
    /// nonzero digit above the high exponent is a leading-nonzero truncation, one below the low exponent a
    /// trailing-nonzero truncation. Zero (and a literal whose only nonzero digits are outside the tested span) is
    /// handled naturally: a literal of value zero is always representable and skipped. A picture-less numeric item
    /// (USAGE INDEX, Digits 0) has no digit positions to test and is skipped; SR3's signed-literal-into-unsigned test is
    /// independent of the digit range. A fixed-width binary item (<c>NumericTruncation.BinaryCapacity</c>: BINARY-CHAR
    /// … -DOUBLE, COMP-5) takes its LEADING range from its USAGE, never from the PICTURE's digit count: a literal
    /// shall lie within <see cref="AlgebraicRanges.Of"/>'s band, the one statement the runtime store bound and the
    /// HIGHEST/LOWEST-ALGEBRAIC fold also read, so `PIC 9(4) COMP-5 VALUE 65535` is admitted and
    /// 65536 refused with the USAGE range named; the digit test keeps the TRAILING side
    /// (<c>S99V99 COMP-5 VALUE 1.234</c> truncates), which the container cannot see.
    /// </remarks>
    private void ValidateNumericValue(PicInfo pic, string raw, string where, ValueSubject subject)
    {
        bool edited = pic.Category is PicCategory.NumericEdited;
        string mask = pic.EditMask ?? "";
        if (edited ? pic.DigitPositions <= 0 && !pic.IsFloatEdited : pic.Digits <= 0) return;   // picture-less numeric (INDEX) — no digit positions
        // A numeric literal of either form, split by the one reader: the floating-point form of
        // §2023:8.3.3.3.3 reaches only a floating-point numeric-edited subject here, or a literal whose exponent SR3 has
        // already refused (ValidateValueCategory expands any other to its exact value first, and leaves that one as
        // written: it is asked nothing more, one fault, one verdict). Figurative words, quoted
        // alphanumeric, and national/boolean literals are validated on their own paths and are out of scope here.
        if (!NumericLiteral.TryParse(raw, out var literal)) return;
        if (!literal.TryExponent(out int exp10) || Math.Abs((long)exp10) > NumericLiteral.WidestExponent) return;
        bool signedLiteral = literal.Sign is not null;   // §2023:8.3.3.3.2 SR2: a literal written with a sign is a signed literal
        bool negativeLiteral = literal.Negative;
        string magnitudeText = signedLiteral ? raw.Trim()[1..] : raw.Trim();   // as written (sign stripped), for the USAGE-band test
        string digits = literal.Digits;

        // SR3 (ISO §2023:13.18.63.3, ISO_COBOL_2023.md:22914): a signed numeric literal requires a signed numeric subject or "a
        // numeric-edited data item with a representation of a sign" (an editing sign symbol +, -, CR or DB — the
        // floating-point form's significand sign included). EVERY signed literal is refused by an unsigned subject, '+'
        // as '-': §2023:8.3.3.3.2 SR2 makes a literal written with a sign a signed literal whatever its value, and
        // SR3 has no sign-value carve-out ("+5 == 5, no data loss" was the CA34 implementer's latitude call, not the rule).
        // (a floating-point edited mask's exponent '+' is NOT a representation of the value's sign — only the
        // significand's own sign symbol is, CobolEdit.FloatMask.SigSign.)
        bool signBearing = pic.IsFloatEdited ? CobolEdit.FloatMask.Parse(mask, pic.DecimalPointIsComma).SigSign != '\0'
            // A format-2 (LOCALE) item has no mask: its sign representation is the picture's '+' (§2023:13.18.40.4
            // GR18 — Signed carries it). Reading the empty mask here would falsely reject a legal negative
            // VALUE on a '+'-bearing format-2 picture.
            : pic.LocaleEdit is not null ? pic.Signed
            : pic.HoldsSign;
        if (signedLiteral && !signBearing)
        {
            // The numeric-edited data item with a representation of a sign is COBOL-2023's addition: the earlier texts admit a signed
            // numeric data item alone.
            Edition.Error(DiagnosticCatalog.ValueNumericOutOfRange, $"{where}: a signed numeric literal in the VALUE clause "
                + $"requires a signed numeric {Edition.Edition.Cite("", "or sign-bearing numeric-edited ", y2002: "", y2014: "")}subject ('{raw.Trim()}'; {Edition.Edition.CiteRule(subject.Rule1985("§1985:VI.5.15.3 SR2", "§1985:XIII.3.22.3 SR1"), "§2023:13.18.63.3 SR3",
                    y2002: "§2002:13.16.61.2 SR3",
                    y2014: "§2014:13.18.63.2 SR3")})");
            return;
        }

        int litScale = literal.Scale;                        // the literal's fractional-digit count
        int firstNonZero = -1, lastNonZero = -1;
        for (int i = 0; i < digits.Length; i++)
            if (digits[i] != '0') { if (firstNonZero < 0) firstNonZero = i; lastNonZero = i; }
        if (firstNonZero < 0) return;                       // the literal is zero — always representable (SR2 / SR6)
        int last = digits.Length - 1;
        int highLitExp = exp10 - litScale + (last - firstNonZero); // exponent of the most-significant nonzero digit
        int lowLitExp = exp10 - litScale + (last - lastNonZero);   // exponent of the least-significant nonzero digit

        // A FLOATING-POINT numeric-edited subject (SR6, D21): the nonzero digit run is the significand the mask
        // must hold whole (no truncation of digits), and the value normalizes to a leading-nonzero significand
        // (§2023:14.6.8.4 GR1) whose exponent shall fit the exponent field: value = 0.d1d2… × 10^(highLitExp + 1) →
        // E = highLitExp + 1 − (integer significand digits).
        if (pic.IsFloatEdited)
        {
            var fm = CobolEdit.FloatMask.Parse(mask, pic.DecimalPointIsComma);
            int run = lastNonZero - firstNonZero + 1;
            int normExp = highLitExp + 1 - (fm.SigDigits - fm.SigScale);
            if (run > fm.SigDigits || normExp > fm.MaxExp || normExp < -fm.MaxExp)
                Edition.Error(DiagnosticCatalog.ValueNumericOutOfRange, $"{where}: the numeric literal {raw.Trim()} in the VALUE clause is not "
                    + $"representable in the floating-point numeric-edited PICTURE {mask} without truncation — the "
                    + $"significand holds {fm.SigDigits} digit(s) (the literal has {run} significant digits) and the "
                    + $"exponent ranges over -{fm.MaxExp}..+{fm.MaxExp} (the normalized exponent is {normExp:+0;-0}) (ISO §2023:13.18.63.3 SR6)");
            return;
        }

        // SR2 (ISO §2023:13.18.63.3, ISO_COBOL_2023.md:22906): the literal shall be a permissible value in the PICTURE range,
        // representable without truncation of a leading or trailing nonzero digit. Compare the literal's nonzero
        // digit-exponent span against the subject's stored-digit exponent span [-Scale, Digits-Scale-1] —
        // StoredShapeOf, the ONE fixed-point (digits, scale) geometry (the §2023:14.7.7
        // composite aligns on the same shape).
        var (storedDigits, storedScale) = StoredShapeOf(pic);
        int lowStoredExp = -storedScale;
        int highStoredExp = storedDigits - storedScale - 1;
        // ⛔ A FIXED-WIDTH BINARY SUBJECT'S RANGE IS ITS USAGE'S. SR2 admits "permissible values within the
        // range indicated by the PICTURE clause or the USAGE clause", and a usage that takes its range from the container
        // (COMP-5: DOC-A.1-208, BINARY-*: §2023:13.18.60.4 GR12) has its VALUE range from the container too: the PICTURE's digit
        // count bounds only the TRAILING side (the scale), and the LEADING side is the band, asked once below. Asking the
        // PICTURE's high exponent first refused `PIC 9(4) COMP-5 VALUE 65535`, a value MOVE, arithmetic and SET store.
        var band = !edited && pic.Truncation == WiseOwl.Cobol.Runtime.NumericTruncation.BinaryCapacity ? AlgebraicRanges.Of(pic) : null;
        if (lowLitExp < lowStoredExp || (band is null && highLitExp > highStoredExp))
            Edition.Error(DiagnosticCatalog.ValueNumericOutOfRange, edited
                ? $"{where}: the numeric literal {raw.Trim()} in the VALUE clause is not representable in the numeric-edited "
                    + $"PICTURE {mask} without truncation of leading or trailing nonzero digits ({Edition.Edition.CiteRule(subject.Rule1985("§1985:VI.5.15.3 SR3", "§1985:XIII.3.22.3 SR2"), "§2023:13.18.63.3 SR6",
                        // The numeric literal on a numeric-edited item is COBOL-2023's (Annex E.3.3 item 43): below 2023 its
                        // gate speaks first, and a message that also speaks names the rule of the edition that has it (P2.3a(a)).
                        y2002: "§2023:13.18.63.3 SR6", y2014: "§2023:13.18.63.3 SR6")})"
                : $"{where}: the numeric literal {raw.Trim()} in the VALUE clause is not a "
                    + "permissible value in the range the PICTURE indicates — it is not representable without truncation "
                    + $"of leading or trailing nonzero digits ({Edition.Edition.CiteRule(subject.Rule1985("§1985:VI.5.15.3 SR3", "§1985:XIII.3.22.3 SR2"), "§2023:13.18.63.3 SR2",
                        y2002: "§2002:13.16.61.2 SR2",
                        y2014: "§2014:13.18.63.2 SR2")})");
        else if (band is { } usageBand && !AlgebraicRanges.Admits(usageBand, magnitudeText, negative: negativeLiteral))
            // SR2's other half: "permissible values within the range indicated by the PICTURE clause or the USAGE
            // clause" (ISO §2023:13.18.63.3 SR2). A fixed-width binary usage (BINARY-CHAR … -DOUBLE, COMP-5) owns the
            // native two's-complement band of its byte width (§2023:13.18.60.4 GR12; docs/CONFORMANCE.md DOC-A.1-206/-208),
            // a band the PICTURE's digit span cannot see (BINARY-CHAR's three digits admit 255; `PIC 9(4) COMP-5` holds
            // 65535). The band is read from AlgebraicRanges.Of, the one statement the runtime store bound and the
            // HIGHEST/LOWEST-ALGEBRAIC fold agree on.
            Edition.Error(DiagnosticCatalog.ValueNumericOutOfRange, $"{where}: the numeric literal {raw.Trim()} in the VALUE clause is not a "
                + $"permissible value in the range the USAGE clause indicates — {(usageBand.FarthestNegative ?? "0")} through "
                + $"{usageBand.Farthest} ({Edition.Edition.CiteRule(subject.Rule1985("§1985:VI.5.15.3 SR3", "§1985:XIII.3.22.3 SR2"), "§2023:13.18.63.3 SR2",
                    y2002: "§2002:13.16.61.2 SR2",
                    y2014: "§2014:13.18.63.2 SR2")})");
    }

    /// <summary>The stored digit-position span and P-signed scale of a FIXED-POINT item — plain numeric
    /// (Digits/Scale), numeric-edited (the MASK's geometry: DigitPositions less its P positions, at
    /// <c>CobolEdit.MaskScale</c> — the '.' or V, P-signed; SR6 "no truncation of digits or sign" spans the
    /// digit positions, P excluded because P scales and stores nothing), or locale-edited format 2
    /// (DigitPositions at the analyzer's Scale — there is no mask for MaskScale to read, and 'P' does not
    /// exist in format 2). The scale is <see cref="PicInfo.ReceiverScale"/>, the ONE receiver-scale rule, never a
    /// second spelling of it here. The ONE (digits, scale) shape the §2023:13.18.63.3
    /// SR2/SR6 VALUE-fit check and the §2023:14.7.7 SR2 composite of operands both align on. Callers exclude floating-point forms
    /// first (<see cref="PicInfo.IsFloat"/> / <see cref="PicInfo.IsFloatEdited"/> — no fixed decimal
    /// alignment exists for them).</summary>
    internal static (int Digits, int Scale) StoredShapeOf(PicInfo pic)
    {
        bool edited = pic.Category is PicCategory.NumericEdited;
        string mask = pic.EditMask ?? "";
        return (edited ? pic.DigitPositions - mask.Count(c => c == 'P') : pic.Digits, pic.ReceiverScale());
    }

    /// <summary>⛔ ONE THROUGH PHRASE, ONE FINDING PER RULE. Screen both endpoints of a level-88
    /// <c>literal-2 THROUGH literal-3</c> through <see cref="ScreenValueLiteral"/> — each endpoint must be screened, since
    /// either can break a rule the other keeps — and report what the CLAUSE breaks: a rule both endpoints break is ONE
    /// diagnostic that names both, because the range is one value specification of the format (§2023:13.18.63.2 Format 3;
    /// §1985:VI.5.15.2 Format 2), and a rule only one endpoint breaks keeps its own message, which names that literal. Before
    /// this the screen reported per call, so <c>01 X PIC X(3). 88 XR VALUE 1 THRU 9.</c> drew two COBOL1657 at one position
    /// at every edition. The merge is by code and severity over the held records (<see cref="EditionContext.Gather"/>), so a
    /// rule added to the screen is merged the day it is added.</summary>
    /// <returns>The two endpoints as the screen rewrote them (the text later readers store).</returns>
    internal (string Lo, string Hi) ScreenRangeLiterals(PicInfo pic, string rawLo, string rawHi, string where, ValueSubject subject)
    {
        string lo = rawLo, hi = rawHi;
        var loFound = Edition.Gather(() => lo = ScreenValueLiteral(pic, rawLo, where, subject));
        var hiFound = Edition.Gather(() => hi = ScreenValueLiteral(pic, rawHi, where, subject));
        var hiLeft = hiFound.ToList();
        foreach (var finding in loFound)
        {
            int twin = hiLeft.FindIndex(h => h.Code == finding.Code && h.Severity == finding.Severity);
            if (twin < 0) { Edition.Report(finding); continue; }
            hiLeft.RemoveAt(twin);
            Edition.Report(finding with
            {
                Message = $"{finding.Message}. Both endpoints of the THROUGH phrase break this rule: literal-2 {rawLo.Trim()} "
                    + $"and literal-3 {rawHi.Trim()}",
            });
        }
        foreach (var finding in hiLeft) Edition.Report(finding);
        return (lo, hi);
    }

    /// <summary>The literal screen for an item that has just taken a picture-less usage from a group (§2023:13.18.60.4 GR1): the literals of its
    /// VALUE clause and of its condition-names met no description when their entries were bound, and §2023:13.18.63.3 SR2 holds them to "the
    /// range indicated by the PICTURE clause or the USAGE clause" whichever entry writes the usage. A literal a copy carried is reported where it
    /// is written; the copy takes the text the screen keeps, which <c>--permissive</c> may rewrite.</summary>
    internal void ScreenLiteralsOfAcquiredDescription(DataItem item)
    {
        if (item.Pic is not { IsRecovery: false } pic) return;
        string where = $"data item '{item.DisplayName}'";
        using (Edition.At(item))
            Report(item.ValueCopiedFrom is null, () =>
            {
                if (item.RawValue is { } raw)
                    item.RawValue = ScreenValueLiteral(pic, raw, where,
                        ValueSubject.ForElementary(pic, item.IsDynamicLength, item.IsAnyLength, item.PicIsValueImplied));
                ScreenTableValueLiterals(item, where);
            });

        var conditionSubject = ValueSubject.ForConditionName(pic, Edition.Edition);
        foreach (var cond in item.Level88Entries)
        {
            using var _ = Edition.At(cond.DeclaredAt);
            string condWhere = cond.Subject;
            Report(cond.ClonedFrom is null, () =>
            {
                for (int i = 0; i < cond.Values.Count; i++)
                    cond.Values[i] = cond.Values[i] is { High: { } high, Low: var low }
                        ? ScreenRangeLiterals(pic, low, high, condWhere, conditionSubject)
                        : (ScreenValueLiteral(pic, cond.Values[i].Low, condWhere, conditionSubject), null);
                if (cond.FalseValue is { } falseValue)
                    cond.FalseValue = ScreenValueLiteral(pic, falseValue, condWhere + Condition88.FalsePhraseSubject, conditionSubject);
            });
        }

        void Report(bool written, Action screen)
        {
            if (written) screen();
            else Edition.Gather(screen);
        }
    }

    /// <summary>The ALL-FORMATS literal screen a Format 2 (table) VALUE's occurrence-literals ride (ISO
    /// §2023:13.18.63.3 SR2/SR3 and, through SR16, SR10–SR15) — ONE OCCURRENCE-LITERAL AT A TIME, through the SAME
    /// <see cref="ScreenValueLiteral"/> funnel the Format-1 <see cref="DataItem.RawValue"/> takes.
    /// SR2 — "If the category of the subject of the entry is numeric, all literals in the VALUE clause shall be
    /// numeric and shall be permissible values within the range indicated by the PICTURE clause or the USAGE
    /// clause" — is an ALL FORMATS rule, and SR16 carries SRs 10–15 in as well, so a format-2 literal is governed
    /// exactly as the format-1 one. It was not: <c>ValueClauseReader.BuildTableValueSpecs</c>' literals went straight to the
    /// emitter, so <c>05 B PIC 9(4) COMP OCCURS 2 VALUE "0012" FROM (1) TO (2).</c> compiled clean at strict 2023
    /// where its format-1 twin is COBOL1657. The text the funnel RETURNS is what gets stored — including the
    /// <c>--permissive</c> numeric rewrite of a class-mismatched literal, so the emitter's per-occurrence literal
    /// carries a screened value exactly as <c>item.RawValue</c> does.
    /// <para>⛔ THE LITERAL screen belongs HERE, at entry bind, beside the Format-1 call site: it is a property of
    /// the literal and the subject's own PICTURE, and the two formats answering on ONE timeline is what
    /// <c>ValueFormat2Tests.Format1AndFormat2_ScreenTheSameLiteralAlike</c> pins. The clause's GEOMETRY —
    /// §2023:13.18.63.3 SR18–SR23 and the §2023:13.18.63.4 GR12–GR16 resolution — is NOT here and cannot be: those rules are
    /// written against the entry's ANCESTORS ("or superordinate to that entry"), and <see cref="DataItem.Parent"/>
    /// is assigned by <c>BindEntries</c> only AFTER this returns. They are the post-forest
    /// <c>ResolveTableValues</c> pass (Passes/ResolveTableValuesPass.cs).</para></summary>
    internal void ScreenTableValueLiterals(DataItem item, string where)
    {
        if (item.TableValues is not { Count: > 0 } specs) return;
        if (item.Pic is not { } subject) return;
        // The subject §2023:13.18.63.3 SR4/SR5/SR10 measure each occurrence-literal against is the ELEMENT, an
        // ELEMENTARY item — described once, exactly as the format-1 call site describes it, so
        // the two formats cannot disagree about a size any more than they can about a category.
        var elementSubject = ValueSubject.ForElementary(subject, item.IsDynamicLength, item.IsAnyLength,
            item.PicIsValueImplied);
        var screened = new List<TableValueSpec>(specs.Count);
        bool rewritten = false;
        foreach (var s in specs)
        {
            var lits = new List<string>(s.Literals.Count);
            foreach (string lit in s.Literals)
            {
                string kept = ScreenValueLiteral(subject, lit,
                    $"{where}, Format 2 VALUE FROM ({string.Join(" ", s.From)})", elementSubject);
                rewritten |= !string.Equals(kept, lit, StringComparison.Ordinal);
                lits.Add(kept);
            }
            screened.Add(s with { Literals = lits });
        }
        if (rewritten) item.TableValues = screened;
    }
}
