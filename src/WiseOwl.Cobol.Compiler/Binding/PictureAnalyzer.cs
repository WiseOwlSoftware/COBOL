// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The PICTURE clause's analysis (ISO/IEC 1989:2023 §2023:13.18.40): it chooses the category a character-string defines and
/// builds the <see cref="PicInfo"/>, a pure value record. Each question it asks has its own type: the string as text and its
/// size (<see cref="PictureCharacterString"/>), the symbols' order (<see cref="PictureComposition"/>), the EDITING phrases
/// (<see cref="EditingPhraseAnalyzer"/>), the usage beside it (<see cref="UsagePictureScreen"/>), and the two forms with rules
/// of their own (<see cref="FloatEditedPicture"/>, <see cref="LocaleEditedPicture"/>).
/// </summary>
public static class PictureAnalyzer
{
    /// <summary>
    /// Analyze a PICTURE string (already stripped of the <c>PIC</c> keyword) plus an optional usage keyword and the
    /// entry's own SIGN clause (<see langword="null"/> when the entry has none — a group-level SIGN may still apply,
    /// via the binder's post-build inheritance pass, ISO §2023:13.18.52.4 GR1–3). <paramref name="currencies"/> is the
    /// unit's CURRENCY SIGN SET (ISO §2023:12.3.7 — symbol → currency string; <c>SpecialNamesBinder.CurrencySigns</c>, the
    /// r25-implied <c>'$' → "$"</c> included), of which a PICTURE uses at most ONE symbol (§2023:13.18.40.3 SR24/r28):
    /// a non-default symbol (e.g. NC107A's <c>W</c>, NC108M's <c>&lt;</c>) classifies exactly like <c>$</c> — its
    /// mask positions are fixed/floating currency insertion, making the item NUMERIC-EDITED (§2023:13.18.40.4) — and
    /// the emitted <see cref="PicInfo.EditMask"/> carries it CANONICALIZED to <c>$</c> with the string it stands
    /// for on <see cref="PicInfo.CurrencyString"/>; a multi-character string widens the item by its extra length
    /// (§2023:13.18.40.4 GR14 — "the first occurrence of the currency symbol adds the number of characters in the
    /// currency string to the size of the item"; AR-15.68.3-3). <paramref name="currency"/> is the
    /// legacy single-symbol form (tests / report items) — ignored when <paramref name="currencies"/> is given.
    /// <paramref name="edition"/>
    /// + <paramref name="where"/> carry the W2 loud-guard diagnostics: the symbol whitelist (§2023:13.18.40.3 SR2) —
    /// a symbol outside the legal set is a COBOL0808 error, and the legal-but-unimplemented 2002+ symbols
    /// <c>N</c>/<c>1</c>/<c>E</c> route their introduction gates + a not-implemented error (never the historical
    /// silent fall-through to "pure numeric, zero digits"). Analyze sees the RAW picture — DECIMAL-POINT IS COMMA
    /// (ISO §2023:13.18.40.3 SR13) swaps the ROLES of <c>,</c> and <c>.</c> at edit time (<c>CobolEdit.MaskScale</c>'s
    /// flag), not the symbols themselves, and both are whitelisted regardless; <paramref name="decimalPointIsComma"/>
    /// carries that same switch into the COMPOSITION validator (<see cref="PictureComposition"/>), where SR13's
    /// "the rules for the symbol period apply to the symbol comma, and the rules for the symbol comma apply to the
    /// symbol period" decides which of the two is the DECIMAL separator that SR12b / SR17 / SR20 and Table 10 speak
    /// of — without it `PIC 9.999.999,99` under DECIMAL-POINT IS COMMA (NIST NC107A) is rejected as legal source.
    /// <para><paramref name="groupUsage"/> is the usage the entry's group hands down to it (§2023:13.18.60.4 GR1), null when no group
    /// it is subordinate to specifies or implies one. The item is analyzed under its own or its implied usage, and
    /// <c>DescriptionInheritance.ApplyEffectiveUsage</c> gives it the group's once the forest is complete; only the rules that ask the
    /// item's usage of what is read here alone, the EDITING phrase's literals (§2023:13.18.40.3 SR9), take it now.</para>
    /// <para>Every analyzed (non-recovery) profile carries <see cref="PicInfo.Clause"/> — the PICTURE clause's
    /// identity, attached HERE for every category arm at once because this is the one place the character-string,
    /// the unit's CURRENCY SIGN set and its DECIMAL-POINT IS COMMA state are all in hand.</para>
    /// </summary>
    public static PicInfo Analyze(string picture, Usage usage, EditionContext edition, string where,
        SignSpec? sign = null, char currency = '$', bool blankWhenZero = false, bool explicitUsage = false,
        IReadOnlyList<EditingPhraseSpec>? editing = null, IReadOnlyDictionary<char, CurrencyDefinition>? currencies = null,
        LocaleEditSpec? localeFormat2 = null, bool decimalPointIsComma = false, Usage? groupUsage = null)
    {
        var pic = AnalyzeCharacterString(picture, usage, edition, where, sign, currency, blankWhenZero, explicitUsage,
            explicitUsage ? null : groupUsage, editing, currencies, localeFormat2, decimalPointIsComma, out var clause);
        // The entry's own SIGN clause on a COBOL-85 BLANK WHEN ZERO promotion of a signed picture, read once the PICTURE is
        // recorded (PicInfo.BlankWhenZeroSigned; a no-op on every other profile).
        if (pic.IsRecovery) return pic;
        var analysed = clause is null ? pic : (pic with { Clause = clause }).WithBlankWhenZeroSeparateSign(sign);
        // A national or boolean PICTURE, or a 2002 usage beside it, below its edition: the description is refused by its gate
        // and binds as a refused one, so no later rule reads a category the edition does not have (kb/Work PB7430).
        return DataDescriptionGates.RefuseIfUnavailable(analysed, explicitUsage ? usage : null, edition);
    }

    /// <summary>The body of <see cref="Analyze"/>; <paramref name="clause"/> is the PICTURE clause identity, set
    /// once the character-string is expanded and its currency symbol known, and completed with the EDITING
    /// phrase rules once those are resolved.</summary>
    private static PicInfo AnalyzeCharacterString(string picture, Usage usage, EditionContext edition, string where,
        SignSpec? sign, char currency, bool blankWhenZero, bool explicitUsage, Usage? acquiredUsage,
        IReadOnlyList<EditingPhraseSpec>? editing, IReadOnlyDictionary<char, CurrencyDefinition>? currencies,
        LocaleEditSpec? localeFormat2, bool decimalPointIsComma, out PictureClauseIdentity? clause)
    {
        clause = null;
        var written = new WrittenPicture(picture, usage, explicitUsage, edition, where);
        if (!WithinLengthBound(written)) return PicInfo.Recovery();

        // The picture's currency symbol — the ONE member of the unit's CURRENCY SIGN SET it uses (§2023:13.18.40.3
        // r24 fixed / r28 floating: a picture carries one currency symbol kind), or the legacy single symbol.
        // Two DIFFERENT set members in one picture are an invalid PICTURE (0808). The mask is canonicalized to
        // '$' below and the symbol's STRING travels on PicInfo.CurrencyString.
        IReadOnlyDictionary<char, CurrencyDefinition> currencySet = currencies
            ?? new Dictionary<char, CurrencyDefinition>
            { [CurrencySymbolEquivalence.Fold(currency, edition.DialectLevel)] = new(currency.ToString(), LiteralClass.Alphanumeric) };

        // Expand (n) repetition into a flat symbol run, e.g. "X(4)" → "XXXX", "9(3)V99" → "999V99". Every
        // repetition factor is VALIDATED here (§2023:13.18.40.3 SR6; at COBOL-85 also the symbol it follows,
        // §1985:VI.5.9.4 GR7) and the expansion is bounded, so no unchecked count reaches StringBuilder.Append.
        // The expansion is case-folded by the edition's rule (FoldPictureCase), so the currency
        // scan below compares each symbol as it stands: at COBOL-85 a lowercase letter that is no PICTURE symbol
        // is not the currency symbol (§1985:VI.5.9.3 SR3).
        if (!PictureCharacterString.TryExpandRepeats(picture, edition, where, currencySet.ContainsKey, decimalPointIsComma, out string expanded))
            return PicInfo.Recovery();
        // Every question below is asked of the expansion's RUNS, never of its characters one at a time: a repetition
        // factor is a count, and a 64 M-position PICTURE cost 30 s asked per character.
        var runs = PictureSymbolRuns.Of(expanded);

        if (CurrencySymbolOf(written, runs, currencySet) is not { } cs) return PicInfo.Recovery();
        string currencyString = cs == '\0' ? "$" : currencySet[cs].Text;
        // §2023:12.3.7.3 SR28's input — the class of the literal-7 behind the symbol THIS picture uses; null when it uses
        // none (the default below is only what the whitelist/editing checks see, not a symbol the picture wrote).
        // A symbol whose clause was refused for its string has no known class: SR28 is not asked.
        // The default '$' of COBOL-2002 has no literal-7 at all (§2002:12.2.6.2 SR24 speaks only of one that is written).
        LiteralClass? currencyClass = cs == '\0' || currencySet[cs].ClauseRefused || currencySet[cs].IsDefaultSign ? null : currencySet[cs].LiteralClass;
        if (cs == '\0') cs = '$';   // no currency symbol in this picture: the whitelist/editing checks see the default
        // GR14: the first occurrence contributes the whole string; the mask below is canonical ('$').
        int currencyExtra = runs.Contains(cs) ? currencyString.Length - 1 : 0;
        clause = PictureClauseIdentity.Of(expanded, cs, currencyString, decimalPointIsComma);

        // ── PICTURE format 2 (the LOCALE phrase, §2023:13.18.40.2): its own analysis — the format-1
        // walker below reads none of its rules (Table 11 replaces Table 10; the item's size is the SIZE integer,
        // not the mask's width; the emitted separators/currency/sign are the locale's). The currency-symbol
        // classification above still applies: the picture's cs is the program's currency symbol (§2023:12.3.7.3 SR22
        // — a CURRENCY SIGN clause's symbol classifies exactly like '$'), canonicalized to '$' below.
        if (localeFormat2 is { } locale2)
            return LocaleEditedPicture.AnalyzeLocaleEdited(picture, expanded, cs, usage, explicitUsage, edition, where, blankWhenZero, locale2,
                hasEditingPhrase: editing is { Count: > 0 });

        // ── PICTURE EDITING phrases (ISO §2023:13.18.40.2 Format 1, COBOL-2023): validate SR8–SR12 and build the
        // render rules. char1Set lets the SR2 whitelist admit the declared editing characters (else char-1
        // letters like 'L'/'T'/'G' would trip COBOL0808); char1Extended is the FOR-phrase subset, which
        // §2023:13.18.40.5 GR6 makes FLOATING insertion symbols. The introduction gate below 2023 is fired by
        // VersionConformancePass.ParseArm.VisitPictureClause.
        // An extended character-1's EditRule.Floating is rule 6's adjacency test, which needs the whole string and the
        // full character-1 sets: it is read from the composition's PictureShape below (ResolveFloating), never here.
        var editRules = EditingPhraseAnalyzer.ValidateEditing(editing, expanded, acquiredUsage ?? usage, edition, where, cs, decimalPointIsComma,
            out var char1Set, out var char1Extended, out var char1Declared);

        var (hasN, has1, hasE, invalid) = SymbolsOf(runs, cs, char1Declared, currencySet);
        // ── The FLOATING-POINT numeric-edited form (§2023:13.18.40.4 GR13 b — data-model design D21): the
        //    whole string is validated as significand 'E' exponent and returned as a numeric-edited PicInfo whose
        //    IsFloatEdited flag drives every store / read dispatch. The COBOL-2002 introduction gate keys on that flag
        //    in DataDescriptionGates.Of (no SkeletonGate: the category is not recovered). ──
        // Its character-1 are the IS form alone (SR12 b admits no 'E' beside a FOR phrase), which never floats, so its
        // rules are final here. §2023:13.18.40.4 GR14 'es' sizes them (EditingPositions).
        if (hasE && invalid is null && !hasN && !has1)
        {
            clause = clause with { Editing = PictureClauseIdentity.EditingText(editRules) };
            return FloatEditedPicture.AnalyzeFloatEdited(picture, expanded, usage, explicitUsage, edition, where, editRules, char1Extended,
                EditingPhraseAnalyzer.EditingPositions(expanded, editRules), decimalPointIsComma);
        }
        if (invalid is { } bad)
        {
            // Wording is exact about what IS checked HERE: symbol MEMBERSHIP in the SR2 inventory. SR2's
            // OTHER obligation — the §2023:13.18.40.6 allowable COMBINATION, i.e. symbol order and multiplicity
            // (`PIC 99.99.99`, `PIC 9ZZ`, `PIC N9`, `PIC NE`) — is PictureComposition, just below, and reports
            // COBOL1934 / COBOL1935 (data-model design D24).
            edition.Error(DiagnosticCatalog.PictureStringInvalid, $"invalid PICTURE symbol '{bad}' in PICTURE {picture} — {where} "
                + $"({edition.Edition.CiteRule("§1985:VI.5.9.3 SR2", "§2023:13.18.40.3 SR2",
                    y2002: "§2002:13.16.38.2 SR2",
                    y2014: "§2014:13.18.40.2 SR2")}: not an allowable picture symbol)");
            // Recovery representation ONLY: the compile has already FAILED above — this shape merely keeps the
            // doomed emit pass crash-free (CompilerDriver reports bind diagnostics after Emit completes).
            return PicInfo.Recovery(expanded.Length);
        }

        // ── The §2023:13.18.40.3 COMPOSITION rules + the §2023:13.18.40.6 Table 10 precedence (data-model
        // design D24). SR2 has TWO obligations and the loop above answered only the first: the symbols shall be
        // picture symbols, AND they shall form "an allowable combination", whose allowable combinations "are
        // specified in 13.18.40.6, Precedence rules". PictureComposition is that second half plus every
        // composition syntax rule of the clause; a violation is COBOL1934 / COBOL1935 and the item recovers
        // (the compile has already failed; the shape only keeps the doomed emit crash-free). It runs BEFORE the
        // geometry below because that derivation reads the symbol MULTISET and presumes a well-formed string —
        // e.g. the scale, the digit-position count and the floating-string detector all assume the P run, the
        // decimal point and the floating symbol are where the standard requires them.
        // ⛔ IT ALSO RUNS BEFORE THE CATEGORY ARMS, and that is the whole Table-10 question asked ONCE.
        // The national and boolean arms carry no hand-written copy of a Table-10
        // row — "'N' may be combined only with the insertion symbols B 0 /" — which the 24×24 matrix already
        // answers (row N admits only the 'B 0 /' and 'N' columns; row '1' only the '1' column; and only those
        // same rows admit their columns). A copy would spell a SET as a literal list and leave out the declared
        // EDITING character-1, so GR10's character-1 leg — `PIC NNTNN EDITING T IS N":"` — would be refused as an
        // invalid PICTURE. The matrix is transparent to character-1 by design (its own note says why), so routing
        // the question here is what makes the legal shape legal. N-with-1 is the blank cell at (row N, column 1)
        // and the walk names the offending pair better than a hand-written message would; a guard on it would also
        // hide a SILENT REJECTION, because an E-bearing picture that also held N or '1' (`PIC NE`, `PIC 1E`) would
        // match neither message and return Recovery with NO diagnostic at all: `01 W PIC NE.` would compile clean
        // as a 2-character item.
        // ⛔ The composition's resolved SHAPE is what the geometry below and the EDITING rules read: the
        // floating strings, the digit positions and the 'P' split are derived ONCE, there, never again here.
        if (PictureComposition.Validate(picture, expanded, cs, char1Set, char1Extended, blankWhenZero, decimalPointIsComma,
                edition, where) is not { } shape)
            return PicInfo.Recovery(expanded.Length);
        EditingPhraseAnalyzer.ResolveFloating(editRules, shape);
        clause = clause with { Editing = PictureClauseIdentity.EditingText(editRules) };

        // The composition is legal, so the mask can take the shape the runtime reads: one kind of insertion per
        // rule key (SeparateFixedFromFloating). GR14's size is asked of that mask.
        var separated = EditingPhraseAnalyzer.SeparateFixedFromFloating(expanded, editRules, shape, char1Set, char1Extended);
        if (!ReferenceEquals(separated.Mask, expanded)) runs = PictureSymbolRuns.Of(separated.Mask);
        (expanded, editRules) = separated;
        // §2023:13.18.40.4 GR14 'es' — the character-1 positions' size beyond the one position each occupies in
        // character-string-1, added at every category arm a character-1 can reach.
        int editingExtra = EditingPhraseAnalyzer.EditingPositions(expanded, editRules);

        // The edited character-string, complete: every category arm below reads it.
        var edited = new EditedString(expanded, runs, editRules, char1Set, editingExtra);
        if (hasN) return National(written, edited);
        if (has1) return Boolean(written, edited);

        bool signed = runs.Contains('S');
        bool hasV = runs.Contains('V');
        int digits = runs.Count(c => c is '9');
        int afterV = 0;
        if (hasV)
        {
            bool pastV = false;   // SR12 b leaves one 'V', so the '9's after it are those of the runs after its run
            foreach (var (symbol, count) in runs.Runs)
            {
                if (pastV && symbol == '9') afterV += count;
                pastV |= symbol == 'V';
            }
        }

        // PICTURE 'P' scaling positions (ISO §2023:13.18.40): each P holds no digit and no storage but shifts the implied
        // decimal point. TRAILING P (e.g. 99P) scales the stored digits UP → a NEGATIVE fraction scale (the value is
        // a multiple of 10^P). LEADING P (e.g. P(4)9) puts the point left of every digit → scale = leadingP + the
        // digit count (all 9s are fractional). The net SIGNED scale flows through the whole numeric pipeline; the
        // runtime Rescale handles a negative scale natively (Pow10 of the always-non-negative scale difference).
        // Whether the 'P's stand in the leftmost or the rightmost digit positions is the composition's answer
        // (PictureShape.LeadingP / TrailingP), classified against its ONE list of digit positions: 9, Z, *, 'P' and
        // every floating insertion string's occurrences (`PIC $$$$PP` has no 9/Z/* at all, and its
        // rightmost P run read as LEADING would put the scale at +2 where the value is a multiple of 10^2, scale −2). A
        // separate copy of that list in the analyzer could disagree with the composition's about an extended character-1's
        // floating string. The floating string's occurrences are rule 6's ADJACENCY property,
        // read from the same shape.
        int floatOcc = shape.FloatingString.Occurrences;
        int floatingExtra = floatOcc >= 2 ? floatOcc - 1 : 0;
        int leadingP = shape.LeadingP, trailingP = shape.TrailingP;
        int digitPositions = runs.Count(c => c is '9' or 'Z' or '*');
        int scale = trailingP > 0 ? -trailingP : leadingP > 0 ? leadingP + digitPositions + floatingExtra : afterV;

        // §2023:13.18.40.3 SR14 DIGIT-POSITION count for the 1–31 capacity cap: the 9/Z/* positions, every P (counted in the
        // maximum digit positions though it stores no digit, §2023:13.18.40.4), and the floating '+'/'-'/currency digit
        // positions — a floating string of a symbol appearing k≥2 times contributes k−1 (the leftmost is the
        // sign/currency, not a digit). Counting SYMBOL occurrences (not run length) naturally excludes embedded simple
        // insertions ($$,$$9 → 4 '$' → 3 digit positions). For a pure-numeric picture (no Z/*, no floating) this equals
        // Digits + P. (CA33 — the cap must NOT undercount to only the '9's, which let Z(35)/Z(11)9(8) slip past.)
        int digitPos = digitPositions + leadingP + trailingP + floatingExtra;   // floatingExtra hoisted above the P split

        bool anyAlpha = runs.Any(c => c is 'X' or 'A');
        // CR / DB are fixed-insertion editing symbols too (ISO §2023:13.18.40.4) — `PIC 9(5)CR` is NUMERIC-EDITED
        // (NC104A MOVE-TEST-F1-14), not pure numeric with stray letters. The program's currency symbol (ISO
        // §2023:12.3.7.4 GR13) is an editing symbol exactly like '$' — without it a `PIC WWWWW` would fall through to
        // "pure numeric, zero digits".
        bool anyEdit = runs.Any(c => c is 'Z' or '*' or '+' or '-' or ',' or '.' or '$' or 'B' or '0' or '/' || c == cs)
            || runs.Contains('C') || runs.Contains('D')   // the SR2 whitelist admits a 'C' / 'D' only opening CR / DB
            || char1Set.Count > 0;   // a PICTURE EDITING character-1 makes the item numeric-/alphanumeric-edited (ISO §2023:13.18.40.5 Table 7)

        // ── THE §2023:13.18.60.3 USAGE × PICTURE SCREEN over the picture's resolved CATEGORY (SR3 / SR5 / SR12) —
        // the SAME call the national and boolean early returns above make, and the same call the §2023:13.18.60.4 GR1
        // inheritance pass makes for a usage an elementary item acquires from its group. The category-national
        // and category-boolean pictures never reach here (both returned above), so what remains is
        // alphabetic/alphanumeric (anyAlpha), numeric-edited (anyEdit) and pure numeric.
        if (UsagePictureScreen.ScreenUsageAgainstPicture(
                anyAlpha ? PicCategory.Alphanumeric : anyEdit ? PicCategory.NumericEdited : PicCategory.Numeric,
                usage, explicitUsage, picture, edition, where,
                // SR28 of an item that takes its group's usage is asked of that usage, when it is applied (ApplyEffectiveUsage).
                acquiredUsage is null ? currencyClass : null) is not { } screenedUsage)
            return PicInfo.Recovery(expanded.Length);
        usage = screenedUsage;

        if (anyAlpha) return Alphanumeric(written with { Usage = usage }, edited);

        NumericSign signKind = PicInfo.SignKindFor(usage, signed, sign);

        // BLANK WHEN ZERO on a category-numeric picture DEFINES the item as numeric-edited (ISO §2023:13.18.8.4 GR2;
        // §2023:13.18.8.3 SR1 admits it only without 'S', SR2 only usage display/national) — NC108M's `PIC 9(9) BLANK
        // ZERO` holds SPACES after a zero store and compares as an alphanumeric item.
        // ⛔ BOTH USAGES SR2 NAMES, not just display. GR2 is written about the PICTURE
        // CHARACTER-STRING ("If the subject of the entry is described by its picture character-string as
        // category numeric…") and SR2 names the usages the clause may be written with — "display or usage
        // national" — so the display-only arm silently DROPPED the clause on `PIC 9(3) USAGE NATIONAL BLANK
        // WHEN ZERO`: measured storing 000 where GR1 requires spaces, once SR12's staging stopped hiding the
        // shape. The usage pair is asked of UsageFamilies.IsDisplayOrNational, the predicate SR2's own screen
        // (ClauseSubjectRules.BlankWhenZeroViolation) asks, so the screen and this promotion cannot name different usages
        // (BlankWhenZeroUsagePairDriftTests).
        // COBOL-85 has no bar on S beside the clause, and its GR2 is about the PICTURE alone: "When the BLANK WHEN ZERO clause
        // is used for an item whose PICTURE is numeric, the category of the item is considered to be numeric edited"
        // (§1985:VI.5.4.4 GR2), so a signed numeric picture is promoted there too. The S of such a picture
        // is no editing symbol ("The 'S' is not counted in determining the size", §1985:VI.5.9.4 GR8), and a numeric edited
        // item holds no operational sign, so it leaves the edit mask: PIC S9(4) BLANK WHEN ZERO edits as 9999, zero as
        // four spaces. (Validate refuses S beside any editing symbol, so only this arm brings an S here.)
        if (anyEdit || (blankWhenZero && digits > 0 && (!signed || edition.Edition.BlankWhenZeroAdmitsSignedPicture) && UsageFamilies.IsDisplayOrNational(usage)))
        {
            string mask = signed ? expanded.Replace("S", "", StringComparison.Ordinal) : expanded;
            // Numeric-edited: the .NET storage is the formatted display image (string); width = edited symbol
            // count. NOTE no digits>0 requirement — an all-symbol mask (PIC ****, $$$$) is numeric-edited too,
            // its digit positions being the Z/*/floating symbols themselves (§2023:13.18.40).
            // The S leaves the profile but not the PICTURE: the SIGN clause's subject rule still reads it, and a SEPARATE
            // sign keeps its own character position (PicInfo.BlankWhenZeroSigned, applied in Analyze).
            return new PicInfo(PicCategory.NumericEdited, usage,
                Length: PictureCharacterString.CharacterPositions(runs, currencyExtra, editingExtra), Digits: digits, Scale: scale, Signed: false)
            { SignKind = PicInfo.SignKindFor(usage, false, sign), EditMask = CanonicalCurrencyMask(mask, cs), EditingRules = editRules, DigitPositions = digitPos,
              CurrencyString = currencyString == "$" ? null : currencyString, CurrencyClass = currencyClass };
        }

        // ⛔ GR11's ANTECEDENT, at the arm that answers it. This arm is the FALL-THROUGH — it is
        // reached by exhaustion, by everything that is not national, boolean, alphabetic/alphanumeric or edited —
        // and for as long as no rule read symbol COMBINATION it had no precondition at all, so `PIC S`,
        // `PIC PPP`, `PIC SV` and `PIC SPPP` each bound a ZERO-LENGTH category-numeric item at every edition,
        // silently. §2023:13.18.40.4 GR11: "To define an item as fixed-point numeric, character-string-1 — shall
        // include at least one symbol '9', and — may contain a combination of symbols from the set 'P', 'S',
        // and 'V'." §2023:13.18.40.3 SR12 a says the same thing from the other side and PictureComposition now
        // rejects all four above, so this is the loud assertion of that agreement rather than a second gate —
        // the same shape the national and boolean arms carry. A character-string that defines NO category must
        // never reach a PicInfo.
        if (digits == 0)
        {
            edition.Error(DiagnosticCatalog.PictureStringInvalid, $"invalid PICTURE {picture} — {where} ({edition.Edition.CiteRule("§1985:VI.5.9.4 GR3", "§2023:13.18.40.4 GR11", y2002: "§2002:13.16.38.3 GR11", y2014: "§2014:13.18.40.3 GR11")}: to "
                + "define an item as numeric, character-string-1 shall include at least one symbol "
                + "'9'; a character-string of 'S', 'V' and 'P' alone defines no category)");
            return PicInfo.Recovery(expanded.Length);
        }

        // Pure numeric. The stored-digit count (Digits) and DISPLAY width (Length) are the '9' count — which is
        // GR4's count too, GR14 excluding exactly the 'S', 'V' and 'P' that are all this arm's alphabet holds
        // beside the '9's. P holds no storage; the implied decimal position lives entirely in the signed Scale.
        return new PicInfo(PicCategory.Numeric, usage, Length: PictureCharacterString.CharacterPositions(runs), Digits: digits, Scale: scale, Signed: signed)
        { SignKind = signKind, DigitPositions = digitPos };
    }

    /// <summary>A PICTURE clause as written, with the usage it stands beside and where a diagnostic about it points.</summary>
    private readonly record struct WrittenPicture(string Picture, Usage Usage, bool ExplicitUsage, EditionContext Edition, string Where);

    /// <summary>The expanded character-string after its composition is found legal: what each category arm builds the item from.</summary>
    /// <param name="Mask">The string, with one key for each kind of insertion (<see cref="EditingPhraseAnalyzer.SeparateFixedFromFloating"/>).</param>
    /// <param name="Runs">The runs of <paramref name="Mask"/>.</param>
    /// <param name="Rules">The render rules of the EDITING phrases.</param>
    /// <param name="Char1Set">Every character-1 of <paramref name="Rules"/>.</param>
    /// <param name="Extra">The positions a character-1 adds to its own (<see cref="EditingPhraseAnalyzer.EditingPositions"/>).</param>
    private readonly record struct EditedString(string Mask, PictureSymbolRuns Runs, CobolEdit.EditRule[]? Rules, HashSet<char> Char1Set, int Extra);

    /// <summary>Whether character-string-1 is no longer than the edition allows (ISO §2023:13.18.40.3 SR4), reported when it is not.</summary>
    private static bool WithinLengthBound(WrittenPicture written)
    {
        var (picture, _, _, edition, where) = written;
        // character-string-1 arrives as the lexer delimited it (CobolLexerBase.OnPictureString), which gives back a
        // ',' or ';' a space follows (a separator, ISO §2023:8.3.5 SR2) and the separator period. A ';' still in it is
        // therefore a character of the string, `PIC 99;.` included, and no picture symbol: SR2 refuses it below.
        // ── ISO §2023:13.18.40.3 SR4 ── "The maximum number of characters allowed in character-string-1 is 63."
        // That is the 2023 text's bound; the edition's own is MaxStringLength (50 at COBOL-2002, 30 at COBOL-85 —
        // the 2002 text's 13.16.38.2 SR4 and its Annex F.2 item 94), a length error below the edition that
        // relaxed it, so also under --permissive.
        // The count is over character-string-1 AS WRITTEN — SR6's second sentence ("the length of the integer,
        // not the length of the constant-name, is counted toward the maximum number of characters in
        // character-string-1") fixes that reading, and it is already the form that reaches here:
        // DataBinder.IntegerOperands.ExpandPicConstants has rewritten every `(constant-name)` to `(integer)` in the
        // SOURCE string before Analyze sees it. Measured on the WRITTEN string, not the expansion, because the
        // expanded reading would outlaw `PIC X(30000)` — four characters long. A space is not a
        // picture symbol (SR2), so the spaces ExpandRepeats skips are not characters OF character-string-1.
        int characters = picture.Count(c => c != ' ');
        int maxLength = PictureCharacterString.MaxStringLength(edition.DialectLevel);
        if (characters > maxLength)
        {
            edition.Error(DiagnosticCatalog.PictureStringTooLong, $"{where}: character-string-1 is {characters} "
                + $"characters long — the maximum is {maxLength}{PictureCharacterString.BoundProvenance(edition.DialectLevel)} "
                + $"({edition.Edition.CiteRuleByChain("§2023:13.18.40.3 SR4",
                    y2002: "§2002:13.16.38.2 SR4",
                    y2014: "§2014:13.18.40.2 SR4")}; the count is over character-string-1 as WRITTEN, so a repetition factor "
                + "counts as its own digits, not as the symbols it expands to)");
            return false;
        }
        return true;
    }

    /// <summary>The one currency symbol the picture uses, <c>'\0'</c> when it uses none, or null when it uses two (reported).</summary>
    private static char? CurrencySymbolOf(WrittenPicture written, PictureSymbolRuns runs, IReadOnlyDictionary<char, CurrencyDefinition> currencySet)
    {
        var (picture, _, _, edition, where) = written;
        char cs = '\0';
        foreach (var (up, _) in runs.Runs)
        {
            if (!currencySet.ContainsKey(up)) continue;
            if (cs == '\0') { cs = up; continue; }
            if (cs == up) continue;
            edition.Error(DiagnosticCatalog.PictureStringInvalid, $"invalid PICTURE character-string {picture} — {where}: it uses two "
                + $"different currency symbols ('{cs}' and '{up}'); a PICTURE character-string may contain one "
                + "currency symbol kind ("
                + edition.Edition.CiteRule("§1985:VI.5.9.3 SR2", "§2023:13.18.40.3 SR24 / r28",
                    y2002: "§2002:13.16.38.2 SR20 / §2002:13.16.38.2 SR25", y2014: "§2014:13.18.40.2 SR21 / §2014:13.18.40.2 SR26")
                + ")");
            return null;
        }
        return cs;
    }

    /// <summary>Which symbols that choose a category the picture holds, and its first character that is no picture symbol
    /// (ISO §2023:13.18.40.3 SR2).</summary>
    private static (bool HasN, bool Has1, bool HasE, char? Invalid) SymbolsOf(PictureSymbolRuns runs, char cs, HashSet<char> char1Declared,
        IReadOnlyDictionary<char, CurrencyDefinition> currencySet)
    {
        // ── The §2023:13.18.40.3 SR2 symbol whitelist (the W2 loud guard). The legal ISO 2023 Format-1 symbols are
        // A B E N P S V X Z 0 1 9 / , . + - * CR DB and the program's currency symbol (§2023:13.18.40.4 GR14;
        // ExpandRepeats has already uppercased, so the §2023:8.1.3.2 GR3 case equivalence is folded). 'N' (national,
        // §2023:8.5.2.10), '1' (boolean, §2023:8.5.2.5) and 'E' (external float, §2023:13.18.40.4 GR13b) are LEGAL 2002+
        // symbols with no implementation yet: each fires its ConstructRegistry introduction gate (0900 below
        // 2002) plus the not-implemented error at 2002+. Anything else is an invalid PICTURE. ──
        bool hasN = false, has1 = false, hasE = false;
        char? invalid = null;
        // Over the runs: a symbol's membership is its run's, and CR / DB is a 'C' / 'D' run of one followed by a run that
        // opens with 'R' / 'B', whose first character the pair takes (`pairTaken`).
        var symbolRuns = runs.Runs;
        int pairTaken = 0;
        for (int i = 0; i < symbolRuns.Count; i++)
        {
            char c = symbolRuns[i].Symbol;
            int remaining = symbolRuns[i].Count - pairTaken;
            pairTaken = 0;
            if (remaining == 0) continue;
            if (char1Declared.Contains(c)) continue;   // a declared PICTURE EDITING character-1 (ISO §2023:13.18.40.3 SR8) — not an invalid symbol
            // The program's currency symbol (ISO §2023:12.3.7.4 GR13), asked BEFORE the picture letters: no edition's
            // exclusion list admits a letter that is a picture symbol of that edition, but E and N are symbols only from
            // COBOL-2002, so at COBOL-85 `CURRENCY SIGN IS "E"` makes E the currency symbol (§1985:VI.4.5.4 GR11)
            // and the float and national arms below must not see it.
            if (c == cs) continue;
            switch (c)
            {
                // '$' is a currency picture symbol iff it is a member of the unit's CURRENCY SIGN SET —
                // §2023:12.3.7.3 SR25 IMPLIES `CURRENCY SIGN '$' PICTURE SYMBOL '$'` unless a clause names '$' as
                // literal-7 or literal-8, so `PIC $$,$$9.99` stays legal beside a declared '#' (AR-15.68.3-3: COBOL0808
                // would be a legal-source rejection); only a clause that TAKES '$' for another string retires it as a symbol.
                case '$' when currencySet.ContainsKey('$'):
                    break;
                case 'A' or 'B' or 'P' or 'S' or 'V' or 'X' or 'Z'
                    or '0' or '9' or '/' or ',' or '.' or '+' or '-' or '*':
                    break;
                case 'C' when remaining == 1 && i + 1 < symbolRuns.Count && symbolRuns[i + 1].Symbol == 'R':
                case 'D' when remaining == 1 && i + 1 < symbolRuns.Count && symbolRuns[i + 1].Symbol == 'B':
                    pairTaken = 1; break;   // CR / DB — each two-character pair is ONE symbol (§2023:13.18.40.3 SR12 NOTE 2)
                case 'N': hasN = true; break;
                case '1': has1 = true; break;
                case 'E': hasE = true; break;
                default:
                    invalid ??= c;        // 'C'/'D' not opening CR/DB land here too — no legal lone use
                    break;
            }
        }
        return (hasN, has1, hasE, invalid);
    }

    /// <summary>The item of a picture holding an <c>N</c>: national or national-edited (ISO §2023:13.18.40.4 GR9, GR10).</summary>
    private static PicInfo National(WrittenPicture written, EditedString edited)
    {
        var (picture, usage, explicitUsage, edition, where) = written;
        var (expanded, runs, editRules, char1Set, editingExtra) = edited;
        // ── Category national (§2023:8.5.2.10) / national-edited (§2023:8.5.2.11) / boolean (§2023:8.5.2.5) — LIVE. The
        // introduction gate stays at every entry point (COBOL0900 below 2002; the registry rows are silent at
        // 2002+), exactly the BINARY-CHAR/POINTER pattern. Usage resolution per §2023:13.18.60.4: SR13a — PIC N with
        // no USAGE clause implies NATIONAL; SR20 — PIC N admits ONLY usage NATIONAL; SR13b — PIC 1 with no usage
        // is DISPLAY; SR5 — usage BIT requires a boolean picture; SR12 national-form boolean (PIC 1 USAGE
        // NATIONAL) is spec-legal but STAGED (0899). ──
        // §2023:13.18.40.4 GR9 — "To define an item as national, character-string-1 shall contain only one or more
        // occurrences of the symbol 'N'" — and GR10 — "To define an item as national-edited, character-string-1
        // shall include — at least one symbol 'N', and — at least one instance of character-1 or one of the
        // symbols from the set 'B', '0', '/'". The GR10 insertion set is CobolEdit's ONE definition of it, the
        // same predicate the alphanumeric-edited arm below reads for the WORD-FOR-WORD IDENTICAL set GR7 names:
        // two arms spelling one set out is how this one lost character-1.
        // NationalData2002 / NationalEdited2002 (the introduction gates) fire on the RESOLVED item in the
        // VersionConformancePass GateData/GateReports enumerator (Step 14g.1 / 14g.5).
        bool nationalEdited = runs.Any(c => CobolEdit.IsEditedCategorySymbol(c, char1Set));
        if (runs.All(c => c is 'N' || CobolEdit.IsEditedCategorySymbol(c, char1Set)))
        {
            if (UsagePictureScreen.ScreenUsageAgainstPicture(PicCategory.National, usage, explicitUsage, picture, edition, where) is null)
                return PicInfo.Recovery(expanded.Length);
            // GR4 through the ONE count: every symbol of a national or national-edited
            // character-string is COUNTED in the size — each 'N' a national character position (GR1), each
            // 'B'/'0'/'/' an insertion position, and character-1 "the size of literal-1" (GR14's 'es'
            // entry), which the landable IS form fixes at one. None of 'P'/'S'/'V' may stand beside an 'N'
            // (Table 10), so the exclusion takes nothing away here — that agreement is the point of asking
            // ONE function rather than writing `expanded.Length` as a second reading of the same rule.
            return new PicInfo(PicCategory.National, Usage.National,
                Length: PictureCharacterString.CharacterPositions(runs, editingExtra: editingExtra), Digits: 0, Scale: 0, Signed: false)
            { EditMask = nationalEdited ? expanded : null, EditingRules = nationalEdited ? editRules : null };
        }
        // Unreachable while Table 10 and GR9/GR10 agree — the matrix admits nothing else beside an 'N'. It
        // stands as the loud assertion of that agreement: a picture that reaches here holds an 'N' and some
        // symbol no category-defining rule admits, so it defines NO category and must never fall through to
        // the numeric geometry below.
        edition.Error(DiagnosticCatalog.PictureStringInvalid, $"invalid PICTURE {picture} — {where} ({edition.Edition.CiteRuleFrom2002("§2002:13.16.38.3 GR9 / §2002:13.16.38.3 GR10", "§2023:13.18.40.4 GR9 / §2023:13.18.40.4 GR10", y2014: "§2014:13.18.40.3 GR9 / §2014:13.18.40.3 GR10")}: a "
            + "character-string containing the symbol 'N' defines an item only when it is all 'N' (national) "
            + "or 'N' with the insertion symbols character-1 / B 0 / (national-edited))");
        return PicInfo.Recovery(expanded.Length);
    }

    /// <summary>The item of a picture holding a <c>1</c>: boolean (ISO §2023:13.18.40.4 GR8).</summary>
    private static PicInfo Boolean(WrittenPicture written, EditedString edited)
    {
        var (picture, usage, explicitUsage, edition, where) = written;
        var (expanded, runs, _, _, _) = edited;
        if (runs.All(c => c is '1'))
        {
            // BooleanData2002 (the introduction gate) fires on the RESOLVED item in the VersionConformancePass
            // GateData enumerator (keyed on Pic.Category Boolean); Step 14g.1.
            if (UsagePictureScreen.ScreenUsageAgainstPicture(PicCategory.Boolean, usage, explicitUsage, picture, edition, where) is not { } booleanUsage)
                return PicInfo.Recovery(expanded.Length);
            usage = booleanUsage;
            // GR4 through the ONE count: GR14's '1' entry — "Each symbol '1' represents a boolean position
            // … Each symbol '1' is counted in the size of the item" — is the "boolean positions" half of
            // GR4's own sentence.
            return new PicInfo(PicCategory.Boolean, usage,
                Length: PictureCharacterString.CharacterPositions(runs), Digits: 0, Scale: 0, Signed: false);
        }
        // REACHABLE, and the citation is the one that governs: §2023:13.18.40.4 GR8 admits ONLY the symbol '1',
        // while Table 10 is transparent to a declared EDITING character-1 — so `PIC 11T EDITING T IS ":"`
        // passes the matrix and still defines no category. There is no boolean-edited category (Table 7 gives
        // category boolean "None").
        edition.Error(DiagnosticCatalog.PictureStringInvalid, $"invalid PICTURE {picture} — {where} ({edition.Edition.CiteRuleFrom2002("§2002:13.16.38.3 GR8", "§2023:13.18.40.4 GR8", y2014: "§2014:13.18.40.3 GR8")}: to define "
            + "an item as boolean, character-string-1 shall contain only occurrences of the symbol '1'; "
            + $"{edition.Edition.CiteFrom2002("§2002:13.16.38.4 Table 8", "§2023:13.18.40.5 Table 7", y2014: "§2014:13.18.40.4 Table 8")} "
            + "gives category boolean no editing)");
        return PicInfo.Recovery(expanded.Length);
    }

    /// <summary>The item of a picture holding an <c>A</c> or an <c>X</c>: alphabetic, alphanumeric or alphanumeric-edited
    /// (ISO §2023:13.18.40.4 GR5–GR7). Its usage is screened already.</summary>
    private static PicInfo Alphanumeric(WrittenPicture written, EditedString edited)
    {
        var (picture, usage, _, edition, where) = written;
        var (expanded, runs, editRules, char1Set, editingExtra) = edited;
        // ALPHANUMERIC-EDITED (ISO §2023:13.18.40.4 GR7 — "at least one symbol 'A' or one symbol 'X', and at least
        // one instance of character-1 or one of the symbols from the set 'B', '0', '/'"): every position counts
        // in the length, and the mask drives MOVE editing. A plain alphanumeric has no insertion symbols and no
        // editing character-1. ⛔ The insertion SET is CobolEdit's one definition of it — the SAME predicate
        // the national arm above reads, because GR7 and GR10 name the same set word for word.
        bool hasInsertion = runs.Any(c => CobolEdit.IsEditedCategorySymbol(c, char1Set));
        // GR5 / GR6 / GR7's ANTECEDENT, stated at the arm that answers it — the same loud assertion the
        // national (GR9/GR10) and boolean (GR8) arms above carry, and for the same reason.
        // GR6 admits "a combination of symbols from the set 'A', 'X', and '9'" and GR7 adds character-1 and
        // 'B'/'0'/'/' to it; GR5's alphabetic is the all-'A' case of the same alphabet. Unreachable while
        // Table 10 and GR5–GR7 agree — the matrix admits nothing else beside an 'A' or an 'X' — but the
        // predicate that GETS here is "contains an 'A' or an 'X'", which is not GR6's antecedent, and the
        // gap between the two is exactly what bound `PIC XX,XX`, `PIC AAZZ`, `PIC XXCR` and `PIC ZZ9AA` as
        // silently SHORT alphanumeric items for as long as no rule read symbol COMBINATION.
        if (!runs.All(c => c is 'A' or 'X' or '9' || CobolEdit.IsEditedCategorySymbol(c, char1Set)))
        {
            edition.Error(DiagnosticCatalog.PictureStringInvalid, $"invalid PICTURE {picture} — {where} ({edition.Edition.CiteRule("§1985:VI.5.9.4 GR4 / §1985:VI.5.9.4 GR5", "§2023:13.18.40.4 GR6 / §2023:13.18.40.4 GR7", y2002: "§2002:13.16.38.3 GR6 / §2002:13.16.38.3 GR7", y2014: "§2014:13.18.40.3 GR6 / §2014:13.18.40.3 GR7")}: a "
                + "character-string containing the symbol 'A' or 'X' defines an item only when its symbols "
                + "come from the set 'A', 'X', '9' (alphanumeric), optionally with character-1 or the "
                + "insertion symbols B 0 / (alphanumeric-edited))");
            // A recovery width is NOT a GR4 size — the compile has already failed and this shape only keeps
            // the doomed emit crash-free — so it stays the neighbours' plain symbol count.
            return PicInfo.Recovery(expanded.Length);
        }
        return new PicInfo(PicCategory.Alphanumeric, usage,
            // GR4 through the ONE count: a WHITELIST of the symbols this arm expects
            // would answer every other symbol by dropping it from the size.
            Length: PictureCharacterString.CharacterPositions(runs, editingExtra: editingExtra),
            Digits: 0, Scale: 0, Signed: false)
        { EditMask = hasInsertion ? expanded : null, IsAlphabetic = runs.All(c => c is 'A'),
          EditingRules = editRules };
    }

    /// <summary>The runtime mask: the picture's currency symbol <paramref name="cs"/> canonicalized to <c>$</c>
    /// (position-preserving, so <see cref="PicInfo.EditingRules"/>'s indexes still hold), so <c>CobolEdit</c>
    /// sees ONE currency symbol and the string rides beside it (<see cref="PicInfo.CurrencyString"/>).</summary>
    private static string CanonicalCurrencyMask(string expanded, char cs)
    {
        if (cs == '$') return expanded;
        var a = expanded.ToCharArray();
        for (int i = 0; i < a.Length; i++)
            if (a[i] == cs) a[i] = '$';   // the mask is the case-folded expansion, and cs a folded key
        return new string(a);
    }
}
