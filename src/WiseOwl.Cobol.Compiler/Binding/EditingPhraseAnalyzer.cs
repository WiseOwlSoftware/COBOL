// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The EDITING phrases of a PICTURE clause (ISO §2023:13.18.40.2 Format 1, COBOL-2023): their syntax rules (SR8–SR12), and the
/// render rule of each character-1 with its kind of insertion (§2023:13.18.40.5 rules 3 and 6) and its size (§2023:13.18.40.4 GR14).</summary>
internal static class EditingPhraseAnalyzer
{
    /// <summary>⛔ ISO §2023:13.18.40.4 GR14's 'es' entry — the PICTURE EDITING character-1's contribution to the
    /// item's SIZE, which is the literal's width and not the one character position the symbol occupies in
    /// character-string-1. <see cref="PictureCharacterString.CharacterPositions"/> has already counted each occurrence once, so this is
    /// the REMAINDER, exactly as <c>currencyExtra</c> is for the currency string:
    /// <list type="bullet">
    ///   <item>"If character-1 is a simple insertion symbol or a fixed insertion symbol, the size of literal-1 is
    ///     counted in the size of the item" — the IS form, at EVERY occurrence;</item>
    ///   <item>"For extended editing sign control symbols with fixed insertion, each occurrence of the
    ///     character(s) specified in the associated literal are counted in the size of the item" — the FOR form
    ///     with FIXED occurrences, one or several (<c>PIC L999L</c>: two fixed occurrences, the literal at each);</item>
    ///   <item>"For floating inserting, one occurrence of literal-2 or literal-3 is counted in the size of the
    ///     item plus one character for each repetition of character-1" — the FOR form's FLOATING string (two or
    ///     more ADJACENT, <see cref="CobolEdit.EditRule.Floating"/>), where exactly ONE occurrence is literal-wide
    ///     and the rest are one character apiece.</item>
    /// </list>
    /// <para>Annex D.24 states the arithmetic for the floating case outright: <c>PIC LLLL9,88 EDITING "L" FOR
    /// NEGATIVE IS "DEBIT "</c> "would result in an item size of 13 characters: 6 for the first 'L', 3 for the
    /// next three, and 4 for the numbers". A bare occurrence count would give
    /// <c>PIC NNTNN EDITING T IS N"::"</c> LENGTH 5 where GR14 gives 6.</para></summary>
    internal static int EditingPositions(string expanded, IReadOnlyList<CobolEdit.EditRule>? rules)
    {
        // Every rule here is ONE kind: a letter holding both a floating string and a fixed occurrence has been
        // split by SeparateFixedFromFloating before this is asked.
        if (rules is null) return 0;
        int extra = 0;
        foreach (var r in rules)
        {
            if (r.Width == 1) continue;
            char c1 = char.ToUpperInvariant(r.Char1);
            int occ = 0;
            foreach (char c in expanded) if (char.ToUpperInvariant(c) == c1) occ++;
            if (occ == 0) continue;
            // ONE fixed/floating decision: a FLOATING string (EditRule.Floating, rule 6's adjacency
            // test, PictureShape.IsFloating) is one literal-wide occurrence plus one character per
            // repetition; every other rule — the IS form and a FOR form with FIXED occurrences, PIC L999L —
            // counts the literal's width at EACH occurrence.
            extra += (r.Floating ? 1 : occ) * (r.Width - 1);
        }
        return extra;
    }

    /// <summary>Set each extended (FOR-form) character-1's <see cref="CobolEdit.EditRule.Floating"/> from the composition's
    /// resolved <paramref name="shape"/>: §2023:13.18.40.5 GR6 lists "the extended editing sign control symbols, if
    /// specified" among the floating insertion symbols, and whether a letter forms such a string is the ADJACENCY test
    /// <see cref="PictureShape.IsFloating"/> answers over the whole string and every character-1. An IS-form character-1 is simple insertion (rule 3) and never floats.</summary>
    internal static void ResolveFloating(CobolEdit.EditRule[]? rules, PictureShape shape)
    {
        if (rules is null) return;
        for (int k = 0; k < rules.Length; k++)
            if (!rules[k].SimpleInsertion) rules[k] = rules[k] with { Floating = shape.IsFloating(rules[k].Char1) };
    }

    /// <summary>⛔ ONE EDITING RULE IS ONE KIND OF INSERTION. SR24 counts "extended editing sign
    /// control symbols" as OCCURRENCES — a FLOATING string of one character-1 is a single symbol (rule 6) and each
    /// FIXED occurrence another — so <c>PIC LL9L EDITING L FOR NEGATIVE IS "DB "</c> holds a floating string and a
    /// fixed insertion of the SAME letter, which §2023:13.18.40.6 allows (the extended symbol's order against another
    /// currency-like symbol is SR25's, and the floating string stays outside Table 10), and GR14's 'es' sizes
    /// them differently: "one occurrence of literal-2 or literal-3 is counted in the size of the item plus one
    /// character for each repetition" for the floating string, "each occurrence of the character(s) specified in
    /// the associated literal" for the fixed one. The rule table is keyed by the mask character, and
    /// <see cref="CobolEdit.EditRule.Floating"/> is one flag per key, so the mask the runtime reads gives the
    /// fixed occurrences of such a letter a KEY OF THEIR OWN: a private-use character (never a picture symbol,
    /// never a declared character-1, which SR8 limits to basic letters) with a twin rule that differs only in
    /// <c>Floating: false</c>. Everything downstream — GR14's size, the digit-position anchors, the renderer, the
    /// de-editor — then reads one kind per key, with no second fixed-or-floating decision anywhere.</summary>
    /// <returns>The mask to emit and the rules for it; both unchanged when no letter holds both kinds.</returns>
    internal static (string Mask, CobolEdit.EditRule[]? Rules) SeparateFixedFromFloating(string expanded,
        CobolEdit.EditRule[]? rules, PictureShape shape, HashSet<char> char1Set, HashSet<char> char1Extended)
    {
        if (rules is null) return (expanded, rules);
        bool[]? marks = null;
        char[]? mask = null;
        List<CobolEdit.EditRule>? twins = null;
        foreach (var r in rules)
        {
            if (r.SimpleInsertion || !r.Floating) continue;
            char c1 = char.ToUpperInvariant(r.Char1);
            marks ??= shape.FloatingMarks();
            char twin = '\0';
            for (int i = 0; i < expanded.Length; i++)
            {
                if (marks[i] || char.ToUpperInvariant(expanded[i]) != c1) continue;
                if (twin == '\0')
                {
                    twin = (char)(0xE000 + (twins?.Count ?? 0));
                    (twins ??= []).Add(r with { Char1 = twin, Floating = false });
                }
                (mask ??= expanded.ToCharArray())[i] = twin;
            }
        }
        if (twins is null) return (expanded, rules);
        foreach (var t in twins) { char1Set.Add(t.Char1); char1Extended.Add(t.Char1); }
        return (new string(mask!), [.. rules, .. twins]);
    }

    /// <summary>Validate the PICTURE EDITING phrases (ISO §2023:13.18.40.3 SR8–SR12; COBOL-2023) and build the render
    /// rules. Emits the SR diagnostics (COBOL1591–1596, COBOL1955). Every legal shape produces a rule: a
    /// literal of any width (SR9 allows 50 characters) and a floating character-1 (the same character-1 appearing
    /// ≥2 times under a FOR phrase, §2023:13.18.40.5 GR6) are rendered by <c>CobolEdit</c>'s variable-width
    /// materialization, not staged. <paramref name="char1Set"/> (uppercased) collects every
    /// accepted character-1 so the SR2 whitelist admits them; <paramref name="char1Extended"/> is the subset
    /// declared with the FOR phrase, which SR12 makes EXTENDED editing sign control symbols and rule 6 therefore
    /// lists among the FLOATING insertion symbols — the one fact <c>PictureComposition</c>'s floating-string
    /// detector cannot derive from the character-string alone. Returns null when there are no phrases or an SR
    /// error.
    /// <para><paramref name="usage"/> is the subject's usage as the entry resolved it, and it is here for SR9's
    /// first condition alone — "If USAGE IS NATIONAL is specified for the subject of the entry OR if
    /// character-string-1 contains the symbol 'N' …".</para></summary>
    internal static CobolEdit.EditRule[]? ValidateEditing(
        IReadOnlyList<EditingPhraseSpec>? editing, string expanded, Usage usage, EditionContext edition,
        string where, char cs, bool decimalPointIsComma, out HashSet<char> char1Set, out HashSet<char> char1Extended,
        out HashSet<char> char1Declared)
    {
        char1Set = [];
        char1Extended = [];
        char1Declared = [];
        if (editing is null || editing.Count == 0) return null;

        // ── ISO §2023:13.18.40.3 SR9, first sentence — the LITERAL CLASS the phrase's literals shall be written in.
        // Both halves bind: a national subject takes national literals, any other subject takes alphanumeric
        // ones. The subject is national when the entry says USAGE IS NATIONAL or the character-string holds an
        // 'N' — which is also exactly the pair of ways §2023:13.18.40.4 GR9/GR10 make a category-national item, so the
        // condition needs no category and can be asked here, before the category is decided.
        bool nationalSubject = usage is Usage.National || expanded.Contains('N');

        // Pre-scan every phrase's character-1. SR12b's "only character-1 and 9 . cs P V Z" names the FOR phrase's own
        // symbol, and SR25 admits two extended editing sign control symbols in one character-string ("the first
        // occurrence of the EDITING phrase shall be for the leftmost symbol ... and the second ... for the rightmost
        // symbol"), so the test admits the character-1 of EVERY FOR phrase (forChar1) — and no fixed editing sign control
        // symbol (a literal-1 phrase's character-1, SR12's first sentence), which is on neither list.
        var forChar1 = new HashSet<char>();
        foreach (var ph0 in editing)
            if (ph0.IsForForm && (ph0.Char1Text ?? "") is { Length: 1 } f0 && CobolCharacterRepertoire.IsLetter(f0[0])) forChar1.Add(char.ToUpperInvariant(f0[0]));
        // The pre-scan records every single LETTER a phrase NAMES as character-1 — an extended letter included, and a
        // letter SR8 is about to refuse — in <paramref name="char1Declared"/>: SR8 (basic letters only) is asked ONCE,
        // in the loop below, and the SR2 symbol whitelist beside it reads the DECLARED set, so a refused letter does
        // not draw a second "not an allowable picture symbol" for the same fault. char1Set, by
        // contrast, holds only the character-1 that passed SR8-SR11.
        foreach (var ph0 in editing)
            if ((ph0.Char1Text ?? "") is { Length: 1 } t0 && CobolCharacterRepertoire.IsLetter(t0[0])) char1Declared.Add(PictureCharacterString.FoldPictureCase(t0[0], edition.DialectLevel));

        var rules = new List<CobolEdit.EditRule>();
        bool error = false;
        // The character-1 of the EXTENDED (FOR-phrase) editing sign control symbols in PHRASE ORDER — the fact SR25's
        // second sentence is stated over. It is a property of the phrase LIST, not of any one phrase, so it is asked
        // once after this loop.
        var extended = new List<char>(2);

        foreach (var ph in editing)
        {
            // character-1 (§2023:13.18.40.3 SR8): a single basic letter, not a CURRENCY-SIGN letter and not one of
            // A B C D E N P R S V X Z. "Basic" is §2023:8.1.3.1 Table 1's row — the Latin letters A-Z and a-z — and an
            // extended letter (Annex B) is a DIFFERENT row, so the question is CobolCharacterRepertoire.IsBasicLetter,
            // never char.IsLetter, which admits every Unicode letter.
            string c1 = ph.Char1Text ?? "";
            if (c1.Length != 1 || !CobolCharacterRepertoire.IsBasicLetter(c1[0]))
            {
                edition.Error(DiagnosticCatalog.PictureEditingCharacterInvalid, $"{where}: PICTURE EDITING character-1 must be a single basic letter "
                    + $"(A-Z or a-z; an extended letter is not one — ISO §2023:13.18.40.3 SR8; ISO §2023:8.1.3.1 Table 1; got \"{c1}\")");
                error = true; continue;
            }
            char char1 = char.ToUpperInvariant(c1[0]);
            if (char1 == cs || "ABCDENPRSVXZ".IndexOf(char1) >= 0)
            {
                edition.Error(DiagnosticCatalog.PictureEditingCharacterInvalid, $"{where}: PICTURE EDITING character-1 '{c1}' must be a basic letter "
                    + "other than A B C D E N P R S V X Z or a CURRENCY-SIGN letter (ISO §2023:13.18.40.3 SR8)");
                error = true; continue;
            }
            // SR11: distinct character-1 across phrases.
            if (!char1Set.Add(char1))
            {
                edition.Error(DiagnosticCatalog.PictureEditingCharacterRepeated, $"{where}: PICTURE EDITING character-1 '{c1}' is specified in more than "
                    + "one EDITING phrase (ISO §2023:13.18.40.3 SR11 — each character-1 shall be distinct)");
                error = true; continue;
            }
            // SR10: character-1 shall appear at least once in the character-string.
            int occ = 0;
            for (int i = 0; i < expanded.Length; i++)
                if (char.ToUpperInvariant(expanded[i]) == char1) occ++;
            if (occ == 0)
            {
                edition.Error(DiagnosticCatalog.PictureEditingCharacterAbsent, $"{where}: PICTURE EDITING character-1 '{c1}' does not appear in the "
                    + "PICTURE character-string (ISO §2023:13.18.40.3 SR10)");
                error = true; continue;
            }
            // SR9, second sentence: "The total number of characters in literal-1, literal-2, or literal-3 shall
            // not exceed 50." And SR9's FIRST sentence — the literal CLASS — screened against the subject in the
            // same walk, because they are one rule: a national subject (USAGE IS NATIONAL, or an 'N' in
            // character-string-1) takes NATIONAL literals and every other subject takes ALPHANUMERIC ones. Both
            // halves were unenforced while national-edited could not be defined at all: the
            // decoded literal reached here as a bare string with its class discarded, so `PIC NNTNN EDITING T
            // IS ":"` and `PIC XXTXX EDITING T IS N":"` each bound silently.
            // A figurative operand takes the subject's class here (§2023:8.3.3.6.4 GR1), before either sentence is asked.
            EditLiteral? simpleLit = ph.Simple?.InContext(nationalSubject);
            EditLiteral? negLitSpec = ph.Neg?.InContext(nationalSubject);
            EditLiteral? posLitSpec = ph.Pos?.InContext(nationalSubject);
            foreach (var (lit, name) in new (EditLiteral?, string)[] { (simpleLit, "literal-1"), (negLitSpec, "literal-2"), (posLitSpec, "literal-3") })
            {
                if (lit is not { } l) continue;
                if (l.Class is EditLiteralClass.NotAlphanumericOrNational)
                {
                    edition.Error(DiagnosticCatalog.PictureEditingLiteralClass, $"{where}: the PICTURE EDITING "
                        + $"{name} '{l.Text}' is not an alphanumeric or a national literal — "
                        + $"{(nationalSubject ? "USAGE IS NATIONAL is specified or character-string-1 contains the symbol 'N', so literal-1, literal-2 and literal-3 shall be national literals" : "literal-1, literal-2 and literal-3 shall be alphanumeric literals")} "
                        + "(ISO §2023:13.18.40.3 SR9)");
                    error = true;
                    continue;
                }
                if (l.Text.Length > 50)
                {
                    edition.Error(DiagnosticCatalog.PictureEditingLiteralTooLong, $"{where}: a PICTURE EDITING literal exceeds 50 characters "
                        + "(ISO §2023:13.18.40.3 SR9)");
                    error = true;
                }
                bool national = l.Class is EditLiteralClass.National;
                if (national != nationalSubject)
                {
                    edition.Error(DiagnosticCatalog.PictureEditingLiteralClass, $"{where}: the PICTURE EDITING "
                        + $"{name} is {(national ? "a national literal (N\"…\")" : "an alphanumeric literal")} but the "
                        + $"subject of the entry is {(nationalSubject ? "national" : "not national")} — "
                        + $"{(nationalSubject ? "USAGE IS NATIONAL is specified or character-string-1 contains the symbol 'N', so literal-1, literal-2 and literal-3 shall be national literals" : "literal-1, literal-2 and literal-3 shall be alphanumeric literals")} "
                        + "(ISO §2023:13.18.40.3 SR9)");
                    error = true;
                }
            }

            if (ph.IsForForm)
            {
                // SR12: "If the FOR phrase is specified, character-1 is an EXTENDED editing sign control symbol"
                // — so this phrase, and only this form, is one of the two SR25's second sentence orders.
                extended.Add(char1);
                char1Extended.Add(char1);
                // SR12b: a FOR (extended sign-control) picture may contain only character-1 (an extended symbol; SR25's
                // second one included, forChar1) and 9 . cs P V Z — where
                // "the symbol period" is the DECIMAL separator, which DECIMAL-POINT IS COMMA makes the comma
                // (SR13: "The rules for the symbol period apply to the symbol comma, and the rules for the symbol
                // comma apply to the symbol period"). The grouping separator is NOT in the list.
                char pointSymbol = PictureComposition.DecimalSeparator(decimalPointIsComma);
                foreach (char mc in expanded)
                {
                    char mu = char.ToUpperInvariant(mc);
                    if (mc == cs || forChar1.Contains(mu) || mu is '9' or 'P' or 'V' or 'Z' || mu == pointSymbol || mu == cs) continue;
                    edition.Error(DiagnosticCatalog.PictureEditingForSymbols, $"{where}: with a FOR (extended editing sign control) EDITING "
                        + $"phrase the PICTURE character-string may contain only character-1 and 9 {pointSymbol} {cs} P V Z "
                        + $"(ISO §2023:13.18.40.3 SR12b{(decimalPointIsComma ? "; SR13 — DECIMAL-POINT IS COMMA makes the comma the decimal point" : "")}; found '{mc}')");
                    error = true; break;
                }
                // SR12a: the NEGATIVE and POSITIVE literals (when both present) occupy the same number of positions.
                if (negLitSpec is { } n2 && posLitSpec is { } p3 && n2.Text.Length != p3.Text.Length)
                {
                    edition.Error(DiagnosticCatalog.PictureEditingSignLiteralsDiffer, $"{where}: the NEGATIVE and POSITIVE literals of a FOR EDITING "
                        + "phrase shall occupy the same number of character positions (ISO §2023:13.18.40.3 SR12a)");
                    error = true; continue;
                }
                // SR12c: "If only POSITIVE is specified, the default character for the unspecified phrase is the
                // space character repeated for the number of characters in literal-2. If only NEGATIVE is
                // specified, the default character for the unspecified phrase is the space character repeated
                // the number of characters in literal-3." SR12a has already made the two widths agree when both
                // are written, so the specified one's width is the item's either way.
                int width = (negLitSpec ?? posLitSpec)?.Text.Length ?? 0;
                string negLit = negLitSpec?.Text ?? new string(' ', width);
                string posLit = posLitSpec?.Text ?? new string(' ', width);
                // FOR = an EXTENDED editing sign control symbol. A FIXED occurrence is rule 5 (Table 8); a STRING of at
                // least two identical symbols is a FLOATING insertion string — rule 6's first sentence lists "the
                // extended editing sign control symbols, if specified" among the floating insertion symbols and its
                // second sentence is the ≥2 test, with Table 9 for the result. Which one a letter is depends on the
                // WHOLE character-string and the full set of character-1 (an IS-form letter embedded in the string is
                // part of it), so the flag is decided once the composition has resolved the string, from its
                // PictureShape (ResolveFloating). A literal wider than one character is no GAP
                // either: §2023:13.18.40.4 GR14's 'es' entry gives the item the literal's width and CobolEdit
                // materializes it (Annex D.24 demonstrates both shapes, so both are legal source).
                rules.Add(new CobolEdit.EditRule(char1, negLit, posLit, SimpleInsertion: false, Floating: false));
            }
            else
            {
                // IS (simple insertion) form — sign-independent (ISO §2023:13.18.40.5 editing rule 3): character-1
                // inserts literal-1 at every occurrence, immune to sign, at literal-1's own width (GR14 'es').
                string lit = simpleLit?.Text ?? "";
                // IS = SIMPLE insertion (rule 3), so this character-1 joins any zero-suppression or floating
                // string it is embedded in or immediately right of (rules 6 and 7) — CobolEdit.TrySimpleInsertion.
                rules.Add(new CobolEdit.EditRule(char1, lit, lit, SimpleInsertion: true, Floating: false));
            }
        }

        // ── SR25's SECOND sentence over the EXTENDED editing sign control symbols as a SET (ISO §2023:13.18.40.3). It is
        // not askable inside the phrase loop: it is stated over the WHOLE phrase list. (SR24's second sentence, the
        // bound of one or two symbols, is asked over the PICTURE by PictureComposition.Validate: a count of EDITING
        // phrases misses a repeated fixed occurrence.)
        // SR25: "When extended editing sign control symbols are used and two are specified, the first occurrence of
        // the EDITING phrase shall be for the leftmost symbol in character-string-1 and the second occurrence shall
        // be for the rightmost symbol in character-string-1."
        // ⛔ DETERMINATION: the sentence is read AS WRITTEN — the first phrase's
        // character-1 IS character-string-1's leftmost symbol and the second's IS its rightmost. Reading "the
        // leftmost symbol" as the leftmost OF THE TWO would constrain only the phrase ORDER, on the premise that
        // §2023:13.18.40.6's sentence giving 'es' the precedence of 'cs' "cannot be applied literally": Table 10's blank
        // leading-currency-before-trailing-currency cell would refuse Annex D.24's `PIC IS L9999.99F`. That premise
        // is true of the cell and false of the reading — PictureComposition.Precedence applies the sentence to
        // every symbol BUT another currency-like one, whose order SR25 and SR26 own — so the stricter reading
        // does not reject the standard's own example, and the weaker one would leave `PIC LF$999` (two extended symbols
        // ahead of the currency symbol) and `PIC 9L9F` legal against the words of the rule.
        if (extended.Count == 2
            && (char.ToUpperInvariant(expanded[0]) != extended[0] || char.ToUpperInvariant(expanded[^1]) != extended[1]))
        {
            edition.Error(DiagnosticCatalog.PictureEditingPhraseOrder, $"{where}: with two extended editing sign "
                + "control symbols the FIRST EDITING phrase shall be for the LEFTMOST symbol of character-string-1 "
                + $"and the SECOND for the RIGHTMOST, but the first phrase is for '{extended[0]}' and the "
                + $"second for '{extended[1]}', while the string begins with '{expanded[0]}' and ends with "
                + $"'{expanded[^1]}' (ISO §2023:13.18.40.3 SR25)");
            error = true;
        }

        // An SR error → no rule set is applied (the item still binds numeric-edited; under the doomed emit
        // character-1 renders verbatim — harmless, the compile has already failed). There is no STAGED
        // arm: a literal wider than one character and a floating (repeated) character-1 under a FOR phrase are both
        // rendered, so no legal EDITING phrase is refused.
        return error || rules.Count == 0 ? null : rules.ToArray();
    }
}
