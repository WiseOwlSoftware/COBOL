// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The literal-operand screens every SPECIAL-NAMES clause shares (ISO §2023:12.3.7.3 SR11, SR14; §2023:12.3.7.4 GR10): the one decoder of an alphabet or class operand, the zero-length test and the figurative-constant mapping.
/// A partial of <see cref="SpecialNamesBinder"/>.</summary>
public sealed partial class SpecialNamesBinder
{
    /// <summary>The ONE rule for a SPECIAL-NAMES clause's TEXT literal (ISO §2023:12.3.7.3 SR10 — "shall be alphanumeric or
    /// national"; SR11 — "shall specify neither a symbolic-character figurative constant nor a zero-length literal"),
    /// shared by the ORDER TABLE clause's literal-9 and the LOCALE clause's literal-4: decodes the literal (a
    /// concatenation expression folds first — §2023:8.8.3.3 GR3 makes it usable anywhere a literal of its class is),
    /// reporting COBOL0898 and returning false on a violation. <paramref name="what"/> names the clause for the
    /// message; <paramref name="operand"/> the literal's role ("literal-9").
    /// <para>⛔ SR11 bars ONE kind of figurative constant — the symbolic-character one — and §2023:8.3.3.6.3 SR1 admits every
    /// other as a literal of its class, so <c>ORDER TABLE T1 IS SPACE</c> and <c>LOCALE LA IS SPACE</c> are legal:
    /// SPACE then names an ordering table / a locale this implementation does not provide, which is the RUN-TIME
    /// answer (the COBOL1662 advice and EC-ORDER-NOT-SUPPORTED / EC-LOCALE-MISSING), not a syntax error. This screen
    /// refuses the symbolic-character figurative constant the rule quotes, and NULL, which is not a figurative constant at
    /// all (§2023:8.4.3.10.3 SR1); refusing every figurative constant would reject legal source.</para>
    /// <para>A WORD at the position is a constant-name (§2023:13.10.3 SR2 — <see cref="DataBinder.SpecialNamesConstant"/>):
    /// its literal-1 meets the same two rules.</para></summary>
    private bool TryClauseTextLiteral(Antlr4.Runtime.Tree.IParseTree written, string what, string operand, out string text)
    {
        text = "";
        if (written is Core.CobolWordContext word)
        {
            // SR11's FIRST half: a symbolic-character name reaches here as a word, and it is THAT rule it breaks — not
            // "names no constant entry" (kb/Work PB7392). The literal-phrase operands ask the same question
            // (LiteralPhraseOperand), as does a figurative written ALL symbolic-character (SpecialNamesFigurative).
            if (IsSymbolicCharacterName(word.GetText()))
            {
                ReportEmpty($"{what}: {operand} shall specify neither a symbolic-character figurative constant nor a "
                    + $"zero-length literal ({EditionInfo.Designated(SymbolicBarRule())}); '{word.GetText()}' is a "
                    + "symbolic-character");
                return false;
            }
            if (_host.SpecialNamesConstant(word, ReportClass, what, operand) is not { } constant) return false;
            if (constant.Category is not (PicCategory.Alphanumeric or PicCategory.National))
            {
                ReportClass($"{what}: {operand} shall be an alphanumeric or national literal (ISO "
                    + $"§2023:12.3.7.3 SR10); the constant-name '{word.GetText()}' stands for {constant.StandsFor}, of "
                    + $"category {ItemCategory.CategoryName(constant.Category)} (§2023:13.10.4 GR1/GR2)");
                return false;
            }
            text = constant.Text;
            return Sr11ZeroLength(IsZeroLengthConstant(constant));
        }
        var lit = (Core.LiteralContext)written;
        var nn = lit.nonNumericLiteral();
        if (nn?.predefinedNull() is not null)
        {
            PredefinedNullRule.Report(Edition, $"{what}: {operand} — an alphanumeric or national literal "
                + $"({EditionInfo.Designated(TextLiteralClassRule())})");
            return false;
        }
        if (nn?.figurativeConstant() is { } fig)
        {
            var slot = new FigurativeSlot(what, DiagnosticCatalog.SpecialNamesLiteralClass, DiagnosticCatalog.SpecialNamesLiteralEmpty,
                $"{operand} shall be an alphanumeric or national literal", TextLiteralClassRule(),
                category => category is PicCategory.Alphanumeric or PicCategory.National,
                $"{operand} shall specify neither a symbolic-character figurative constant nor a zero-length literal",
                TextLiteralBarRule());
            if (SpecialNamesFigurative(fig, slot) is not { } figurative) return false;
            text = figurative;
            return Sr11ZeroLength(text.Length == 0);
        }
        // §2023:8.8.3.3 GR3 makes a concatenation expression "equivalent to a literal of the same class and value,
        // [usable] anywhere a literal of that class may be used", so `IS "ISO " & "14651_2020_TABLE1"` is legal
        // here and folds to the one literal SR10 then classes. Refusing it would reject conforming source.
        // ⛔ THE ONE DECODE: the literal's class is OperandLiteralClass's (a concatenation's by the
        // §2023:8.8.3.3 GR1 fold, a plain literal's by its prefix) and its characters LiteralCharsOf's — the pair the
        // ALPHABET / CLASS operands decode through — where this screen kept an inline copy of both. A figurative
        // HIGH-/LOW-VALUE written INSIDE SPECIAL-NAMES takes the NATIVE extremes (§2023:12.3.7.4 GR10 — one pair for both
        // classes, owner R52) and SR11 forbids a symbolic-character operand in literal-9 (the posture this screen
        // gives literal-4 as well). SR10: CobolLiteral.ClassOf answers from the PREFIX, so a plain literal admits both
        // quoting forms and both hexadecimal spellings (X"…" is one FORM of an alphanumeric literal, §2023:8.3.3.2) and
        // refuses a boolean one; a NUMERIC literal is not a quoted literal and lands here too.
        // A literal whose format the edition lacks is refused once, by its format gate, and has no class SR10 may judge
        // (kb/Work PB7431).
        if (!LiteralScreen.EditionHasFormat(lit.GetText(), Edition.Edition)) return false;
        var literalClass = OperandLiteralClass(lit);
        if (literalClass is not (LiteralClass.Alphanumeric or LiteralClass.National))
        {
            ReportClass($"{what}: {operand} shall be an alphanumeric or national literal ({EditionInfo.Designated(TextLiteralClassRule())})"
                + (nn?.concatenationExpression() is not null
                    ? $"; this concatenation expression is class {literalClass} (§2023:8.8.3.3 GR1/GR3)" : ""));
            return false;
        }
        text = LiteralCharsOf(lit, sr11: true);
        return Sr11ZeroLength(IsZeroLengthOperand(lit));

        // SR11's SECOND half, asked of the answer the ONE predicate gives (IsZeroLengthOperand / IsZeroLengthConstant).
        bool Sr11ZeroLength(bool zeroLength)
        {
            if (!zeroLength) return true;
            ReportEmpty($"{what}: {operand} shall specify neither a "
                + $"symbolic-character figurative constant nor a zero-length literal ({EditionInfo.Designated(TextLiteralBarRule())})");
            return false;
        }

        // The clause's two reports, one per rule: SR10 (the operand's class) and SR11 (not symbolic-character, not empty).
        void ReportClass(string message) => Edition.Error(DiagnosticCatalog.SpecialNamesLiteralClass, message);
        void ReportEmpty(string message) => Edition.Error(DiagnosticCatalog.SpecialNamesLiteralEmpty, message);
    }

    /// <summary>One decoded operand of a literal phrase: the characters it stands for AND the parse node it was
    /// WRITTEN as. The SYNTAX RULES that speak of "each alphanumeric / national LITERAL" (§2023:12.3.7.3 SR14 b3/c3,
    /// SR17 b4/c4 — one character under THROUGH) are asked of the operand as written, never of the decoded characters:
    /// a NUMERIC literal is an ordinal (SR14 b1/c1, SR17 b2/c2), names one character of its set by construction, and
    /// is no national literal (a numeric ordinal naming a supplementary
    /// character decodes to a two-code-unit surrogate pair, which c4 would refuse).</summary>
    /// <param name="Members">How many CHARACTERS of a coded set the operand names — more than one only for a numeric
    /// ordinal under a CLASS clause's IN phrase that lands on an ALSO group (§2023:12.3.7.4 GR7 k6). It is a
    /// count of characters, never of code units, so a supplementary character (two code units) is still one member.</param>
    /// <param name="IsOrdinal">True when the operand is an ORDINAL: written as a numeric literal that is an integer, or a
    /// constant-name standing for an integer (§2023:13.10.3 SR2) — decided where the operand is decoded.</param>
    private readonly record struct PhraseOperand(
        Antlr4.Runtime.Tree.IParseTree Node, string Characters, int Members = 1, bool IsOrdinal = false)
    {
        /// <summary>The operand as the source spelled it, for a diagnostic.</summary>
        public string Spelling => Node.GetText();
    }

    /// <summary>⛔ THE SYNTAX RULES A SPECIAL-NAMES CLAUSE HOLDS ITS LITERAL OPERANDS TO — one value per clause, so
    /// <see cref="LiteralPhraseOperand"/> can never report one clause's rule under another's name (a general helper
    /// with OPTIONAL arguments would default every caller to the CLASS clause's identity).
    /// §2023:12.3.7.3 states the same four operand rules twice, once per clause, under different item numbers:
    /// <list type="bullet">
    /// <item>SR14 (ALPHABET literal-phrase) — b1/c1 the numeric-literal ordinal, b2/c2 the noninteger literal's
    /// class, b3/c3 one character "when a THROUGH or ALSO phrase is specified", b4/c4 the count;</item>
    /// <item>SR17 (CLASS) — b2/c2 the ordinal (in the native set "or, when the IN phrase is specified, … the
    /// character set referenced by alphabet-name-4"), b3/c3 the class, b4/c4 one character "when a THROUGH phrase
    /// is specified", b5/c5 the count.</item>
    /// </list>
    /// The b-arm applies when the ALPHANUMERIC phrase is specified or implied, the c-arm under NATIONAL.</summary>
    private sealed record LiteralPhraseRules(
        string What, bool National, DiagnosticDescriptor Code, string RuleNumber,
        char OrdinalItem, char ClassItem, char LengthItem, string LengthPhrases,
        CodedCharacterSet? InSet, string Rule1985Numeric, string Rule1985Length)
    {
        /// <summary>"SR14 b1" / "SR17 c3" — the sub-rule of THIS clause, in THIS class.</summary>
        public string Rule(char item) => $"{RuleNumber} {(National ? 'c' : 'b')}{item}";

        /// <summary>⛔ THE CITATION OF ONE OF THIS CLAUSE'S LITERAL-OPERAND RULES in the edition in force (kb/Work PB4950): the
        /// 2002 text and later state them as <c>SR14 b1</c> and kin, the 1985 text in its paragraphs 4a and 4b (ALPHABET) or
        /// 11a and 11b (CLASS) — the numeric ordinal and the noninteger literal are both "if numeric, must be
        /// unsigned integers", the one-character rule is the nonnumeric one. An item the 1985 text has no counterpart of (the
        /// CLASS IN phrase's count) cites the 2002 text that introduced it (P2.3a(a)). §2002:12.2.6.2 and §2014:12.3.6.2 number and
        /// letter the items as §2023:12.3.7.3 does.</summary>
        public string Citation(EditionInfo edition, char item) => edition.Cite(
            item == LengthItem ? Rule1985Length : item == OrdinalItem || item == ClassItem ? Rule1985Numeric : $"§2002:12.2.6.2 {Rule(item)}",
            $"§2023:12.3.7.3 {Rule(item)}", y2002: $"§2002:12.2.6.2 {Rule(item)}", y2014: $"§2014:12.3.6.2 {Rule(item)}");

        /// <summary><see cref="Citation"/> as a message prints it, the standard named by <see cref="EditionInfo.Designated"/>.</summary>
        public string DesignatedCitation(EditionInfo edition, char item) => EditionInfo.Designated(Citation(edition, item));

        /// <summary>The class every noninteger operand shall be (SR14 b2/c2, SR17 b3/c3).</summary>
        public LiteralClass LiteralClass => National ? LiteralClass.National : LiteralClass.Alphanumeric;

        public static LiteralPhraseRules Alphabet(string name, bool national) => new(
            $"ALPHABET {name}{(national ? " FOR NATIONAL" : "")}", national, DiagnosticCatalog.AlphabetClauseViolation,
            "SR14", '1', '2', '3', "a THROUGH or ALSO phrase", InSet: null,
            Rule1985Numeric: "§1985:VI.4.5.3 SR4a", Rule1985Length: "§1985:VI.4.5.3 SR4b");

        public static LiteralPhraseRules Class(string name, bool national, CodedCharacterSet? inSet) => new(
            $"CLASS {name}{(national ? " FOR NATIONAL" : "")}", national, DiagnosticCatalog.ClassClauseViolation,
            "SR17", '2', '3', '4', "a THROUGH phrase", inSet,
            Rule1985Numeric: "§1985:VI.4.5.3 SR11a", Rule1985Length: "§1985:VI.4.5.3 SR11b");
    }

    /// <summary>⛔ THE ONE SPECIAL-NAMES literal-operand decoder (ISO §2023:12.3.7.3 SR14 b/c for the ALPHABET clause,
    /// SR17 b/c for the CLASS clause — see <see cref="LiteralPhraseRules"/>): the characters one operand stands
    /// for, or null when it violates its clause's rule (the diagnostic is already reported).</summary>
    /// <remarks>The ordinal rule — "<i>Each numeric literal shall be an unsigned integer and shall have a value
    /// within the range of one through the maximum number of characters in the native … character set</i>" — is
    /// 1-based, so it names code unit <c>ordinal − 1</c> of the 65,536-character repertoire (§2023:12.3.7.4 GR7 k1a),
    /// or, for a CLASS clause with an IN phrase, the character at that ordinal of alphabet-name-4's set (GR12 a).
    /// The class rule — "<i>Each noninteger literal shall be an alphanumeric / a national literal</i>" — is decided
    /// by the literal's own prefix. GR10 — the figurative words written inside SPECIAL-NAMES are the NATIVE
    /// extremes/values of the clause's class.
    /// <para>⛔ A numeric ordinal under <c>IN</c> names EVERY character at that ordinal of alphabet-name-4's set —
    /// an ALSO group has several (GR7 k6; <see cref="CodedCharacterSet.CharactersAt"/>) — and the
    /// operand carries how many, because a THROUGH phrase needs exactly one (<see cref="OneCharacterOperands"/>).</para></remarks>
    private PhraseOperand? LiteralPhraseOperand(Antlr4.Runtime.Tree.IParseTree operand, LiteralPhraseRules r)
    {
        PhraseOperand? Of(string? characters, int members = 1, bool ordinal = false) =>
            characters is null ? null : new PhraseOperand(operand, characters, members, ordinal);
        switch (operand)
        {
            // ⛔ A FIGURATIVE CONSTANT IS A LITERAL, not a word: `nonNumericLiteral : figurativeConstant | …`, so
            // SPACE / LOW-VALUE / QUOTE reach here through the literal arm whenever the spelling is a lexer token —
            // which is every ordinary spelling. The cobolWord arm below is the non-tokenized route (a >>COBOL-WORDS
            // synonym). Both call the ONE GR10 mapping. (A figurative constant is never decoded as
            // its own SPELLING: `CLASS C IS SPACE` is not the class {S, P, A, C, E}.)
            case Core.LiteralContext figLit when figLit.nonNumericLiteral()?.figurativeConstant() is { } fig:
                return Of(SpecialNamesFigurative(fig, FigurativeSlotOf(r)));
            case Core.LiteralContext lit:
                string text = lit.GetText();
                // The predefined NULL is no literal and no figurative constant (§2023:8.4.3.10.3 SR1): the one refusal.
                if (lit.nonNumericLiteral()?.predefinedNull() is not null)
                {
                    PredefinedNullRule.Report(Edition, $"{r.What}: an operand of the literal phrase — each operand is a "
                        + $"numeric literal, {(r.National ? "a NATIONAL" : "an alphanumeric")} literal or a figurative "
                        + $"constant ({r.DesignatedCitation(Edition.Edition, r.ClassItem)})");
                    return null;
                }
                // §2023:12.3.7.3 SR11 — literal-1 … literal-6 "shall specify neither a symbolic-character figurative
                // constant nor a zero-length literal" (a symbolic character is no literal token here, so only the
                // second half can be written). Asked of the literal AS DECODED (IsZeroLengthOperand): a
                // concatenation of zero-length literals IS one (§2023:8.8.3.3 GR2) though its tokens are not.
                if (IsZeroLengthOperand(lit))
                {
                    Edition.Error(r.Code, $"{r.What}: {ConcatFolder.Spelling(lit)} — an operand shall not be a zero-length "
                        + $"literal ({EditionInfo.Designated(ZeroLengthBarRule(r.National))})");
                    return null;
                }
                // ⛔ WHICH RULE is decided by the literal's FORM — an integer literal is held to the ordinal rule
                // whatever its value — never by whether its text fits an `int`:
                // `int.TryParse` fails on an 11-digit ordinal and would send it to the CLASS rule below, which would report
                // "each noninteger literal shall be an alphanumeric literal" for a literal that is an integer. A
                // NONINTEGER numeric literal (1.5) is not an integer, so it is the class rule's noninteger literal and
                // falls through to it.
                if (lit.numericLiteral() is { } numeric && IntegerLiteralDigits(numeric) is ({ } digits, var signed))
                    return Ordinal(digits, signed, text);
                if (OperandLiteralClass(lit) == r.LiteralClass)
                    return Of(LiteralCharsOf(lit, sr11: true));
                // A literal whose format the edition lacks is refused once, by its format gate, and has no class the rule
                // may judge (kb/Work PB7431): its characters, unreported.
                if (!LiteralScreen.EditionHasFormat(text, Edition.Edition)) return Of(CobolLiteral.Decode(text));
                // The class rule. A noninteger literal of the wrong class: name the rule, then RECOVER with the
                // literal's characters when it is a string at all, so one bad operand does not cascade.
                ClassRule(text);
                return Of(CobolLiteral.IsStringLiteral(text) ? CobolLiteral.Decode(text) : null);
            case Core.CobolWordContext w when _host.Symbols.Constants.NamesConstant(w):
                // A CONSTANT-NAME (§2023:13.10.3 SR2): "as if literal-1 … were written where constant-name-1
                // is written" (§2023:13.10.4 GR1), so its literal-1 meets every rule above — the ordinal rule for an integer
                // (GR3's integer forms included), the class rule otherwise, SR11's zero-length half. Its literal-1 is
                // never a figurative constant (§2023:13.10.3 SR6).
                if (_host.SpecialNamesConstant(w, m => Edition.Error(r.Code, m), r.What, "a literal-phrase operand") is not { } k) return null;
                string spec = $"{w.GetText()} (the constant-name for {k.StandsFor})";
                if (k.Category is PicCategory.Numeric && k.IntegerText is { } integer)
                    return Ordinal(integer.TrimStart('-'), k.Text.StartsWith('+') || k.Text.StartsWith('-'), spec);
                if (IsZeroLengthConstant(k))
                {
                    Edition.Error(r.Code, $"{r.What}: {spec} — an operand shall not be a zero-length literal "
                        + $"({EditionInfo.Designated(ZeroLengthBarRule(r.National))})");
                    return null;
                }
                LiteralClass? constantClass = k.Category switch
                {
                    PicCategory.Alphanumeric => LiteralClass.Alphanumeric,
                    PicCategory.National => LiteralClass.National,
                    PicCategory.Boolean => LiteralClass.Boolean,
                    _ => null,   // a noninteger numeric literal
                };
                if (constantClass == r.LiteralClass) return Of(k.Text);
                ClassRule(spec);
                return Of(constantClass is null ? null : k.Text);
            case Core.CobolWordContext w:
                // GR10: the NATIVE extremes/values of the clause's class. ⛔ There is NO `_ => t` fallback: an
                // unrecognized word is code-name-1/-2, which AlphabetCodeName has already resolved or refused for
                // the only shape it can legally take, and inside a multi-operand phrase it is a class-rule
                // violation — never the characters of its own spelling.
                if (AlphabetFigurative(w.GetText()) is { } wordValue) return Of(wordValue);
                // §2023:12.3.7.3 SR11 — literal-1 … literal-6 "shall specify neither a symbolic-character figurative
                // constant nor a zero-length literal": a symbolic-character name reaches here as a word, and it is
                // THAT rule it breaks, not the class rule below.
                if (IsSymbolicCharacterName(w.GetText()))
                {
                    Edition.Error(r.Code, $"{r.What}: {w.GetText()} — an operand shall not be a symbolic-character "
                        + $"figurative constant ({EditionInfo.Designated(SymbolicBarRule())})");
                    return null;
                }
                Edition.Error(r.Code, $"{r.What}: {w.GetText()} is not a literal — each operand shall be a numeric "
                    + $"literal, {(r.National ? "a NATIONAL" : "an alphanumeric")} literal, a figurative constant or a "
                    + $"constant-name standing for a literal ({r.DesignatedCitation(Edition.Edition, r.ClassItem)}; "
                    + $"{Edition.Edition.CiteFrom2002("§2002:12.2.6.3 GR10", "§2023:12.3.7.4 GR10", y2014: "§2014:12.3.6.3 GR10")}; "
                    + $"{Edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2")})");
                return null;
        }
        return null;

        // The ordinal rule, BOTH halves of one sentence: "shall be an UNSIGNED INTEGER **and** shall have a value
        // within the range …" — of an integer literal as written, or of the integer a constant-name stands for.
        PhraseOperand? Ordinal(string digits, bool signed, string spelling)
        {
            if (signed)
            {
                Edition.Error(r.Code, $"{r.What}: {spelling} — each numeric literal shall be an UNSIGNED integer "
                    + $"({r.DesignatedCitation(Edition.Edition, r.OrdinalItem)})");
                return null;
            }
            int ordinal = WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.HostValue(digits);
            if (r.InSet is { } inSet)
            {
                // GR12 a — the ordinal names every character at that position of the IN set (an ALSO group's
                // members, GR7 k6); the SYMBOLIC CHARACTERS clause alone takes literal-1 (SwitchBindSymbolic).
                if (inSet.CharactersAt(ordinal) is { } named) return Of(string.Concat(named), named.Count, ordinal: true);
                Edition.Error(r.Code, $"{r.What}: the ordinal {spelling} does not exist in the character set "
                    + $"referenced by the IN alphabet ({inSet.Phrase}, {inSet.OrdinalCount} characters) — "
                    + r.DesignatedCitation(Edition.Edition, r.OrdinalItem));
                return null;
            }
            if (ordinal is >= 1 and <= CollatingTable.Repertoire) return Of(((char)(ordinal - 1)).ToString(), ordinal: true);
            Edition.Error(r.Code, $"{r.What}: the ordinal {spelling} does not exist in the native "
                + $"{(r.National ? "national" : "alphanumeric")} character set ({CollatingTable.Repertoire} "
                + "characters) — each numeric literal shall be an unsigned integer with a value from one "
                + $"through the maximum number of characters in that set ({r.DesignatedCitation(Edition.Edition, r.OrdinalItem)})");
            return null;
        }

        // The class rule, for a noninteger literal of the wrong class.
        void ClassRule(string spelling) =>
            Edition.Error(r.Code, $"{r.What}: {spelling} — each noninteger literal shall be "
                + $"{(r.National ? "a NATIONAL literal (N\"…\")" : "an alphanumeric literal")} "
                + $"({r.DesignatedCitation(Edition.Edition, r.ClassItem)})");
    }

    /// <summary>The digits and sign of a numeric literal that is an INTEGER — a fixed-point integer core with an
    /// optional sign (§2023:8.3.3.3.2) — or null for a noninteger one (decimal, floating-point). The SPECIAL-NAMES
    /// ordinal rule (ISO §2023:12.3.7.3 SR14 b1/c1, SR17 b2/c2) is asked of the PARSE, not of the text:
    /// <c>int.TryParse</c> accepts a sign and FAILS on an integer too long for an <c>int</c>, so it answers
    /// "is this an integer?" and "what is its value?" as one question and gets the first wrong whenever the second
    /// overflows. The VALUE is read by THE one ordinal reader, <c>IntegerOperandRules.HostValue</c> — the same one
    /// SYMBOLIC CHARACTERS integer-1 (SR16 e/f) is read by, so the three ordinal sites of this paragraph (ALPHABET,
    /// CLASS, SYMBOLIC CHARACTERS) cannot disagree about an integer too long for an <c>int</c>:
    /// it saturates, and a saturated ordinal is out of range of every character set exactly when
    /// the literal is.</summary>
    private static (string Digits, bool Signed)? IntegerLiteralDigits(Core.NumericLiteralContext numeric)
    {
        if (numeric.signedNumericLiteral() is not { } s || s.numericLiteralCore() is not { ChildCount: 1 } core)
            return null;
        bool separateSign = s.PLUS() is not null || s.MINUS() is not null;
        if (core.INTEGERLIT() is [{ } unsigned]) return (unsigned.GetText(), separateSign);
        // A sign-adjacent literal (a FUNCTION-argument lexer region) is one token whose first character is the sign.
        if (core.SIGNED_INTEGERLIT() is { } adjacent) return (adjacent.GetText()[1..], true);
        return null;
    }

    /// <summary>⛔ WHERE A FIGURATIVE CONSTANT STANDS IN A SPECIAL-NAMES LITERAL SLOT, as data — what the slot is
    /// called, how it reports a refusal, what class it demands of an <c>ALL literal-1</c> operand and how it phrases
    /// the §2023:12.3.7.3 SR11 symbolic-character bar. One value per CLAUSE KIND: the ALPHABET / CLASS
    /// operands (<see cref="FigurativeSlotOf"/>) and the ORDER TABLE / LOCALE text literals
    /// (<see cref="TryClauseTextLiteral"/>) read their figurative constants through the ONE
    /// <see cref="SpecialNamesFigurative"/>, which had been written only for the first two — the third screen refused
    /// EVERY figurative constant under a rule that bars only one kind of them.</summary>
    /// <param name="What">The clause, for the message ("ALPHABET AL", "ORDER TABLE T1 IS SPACE").</param>
    /// <param name="ClassCode">The diagnostic of a refusal of the operand's class or character (§2023:12.3.7.3 SR10 / the clause's class rule).</param>
    /// <param name="SymbolicCode">The diagnostic of the SR11 symbolic-character refusal.</param>
    /// <param name="ClassClause">The slot's class rule in its own words (appended to the operand).</param>
    /// <param name="ClassCitation">The syntax rule it is, cited in the edition in force, e.g. "§2023:12.3.7.3 SR14 b2".</param>
    /// <param name="SymbolicCitation">The rule that bars a symbolic-character operand, cited in the edition in force.</param>
    /// <param name="Admits">Whether an <c>ALL literal-1</c> of that category is admitted.</param>
    /// <param name="SymbolicClause">The SR11 sentence for a symbolic-character operand.</param>
    private readonly record struct FigurativeSlot(string What, DiagnosticDescriptor ClassCode, DiagnosticDescriptor SymbolicCode, string ClassClause,
        string ClassCitation, Func<PicCategory, bool> Admits, string SymbolicClause, string SymbolicCitation);

    /// <summary>The ALPHABET / CLASS clause's figurative slot (§2023:12.3.7.3 SR14 b2/c2, SR17 b3/c3, SR11).</summary>
    private FigurativeSlot FigurativeSlotOf(LiteralPhraseRules r) => new(r.What, r.Code, r.Code,
        $"each noninteger literal shall be {(r.National ? "a NATIONAL literal (N\"…\")" : "an alphanumeric literal")}",
        r.Citation(Edition.Edition, r.ClassItem),
        category => category == (r.National ? PicCategory.National : PicCategory.Alphanumeric),
        "an operand shall not be a symbolic-character figurative constant", SymbolicBarRule());

    /// <summary>The rule that the literal of an ORDER TABLE or LOCALE clause is alphanumeric or national, at the edition
    /// in force.</summary>
    private string TextLiteralClassRule() => Edition.Edition.CiteFrom2002(
        "§2002:12.2.6.2 SR10", "§2023:12.3.7.3 SR10", y2014: "§2014:12.3.6.2 SR10");

    /// <summary>The rule that bars a symbolic-character figurative constant and a zero-length literal from that literal.
    /// COBOL-2002's SR11 names the symbolic character alone; a zero-length literal is refused by its own format's rule.</summary>
    private string TextLiteralBarRule() => Edition.Edition.CiteFrom2002(
        "§2002:12.2.6.2 SR11; §2002:8.3.1.2.1.2 SR1", "§2023:12.3.7.3 SR11", y2014: "§2014:12.3.6.2 SR11");

    /// <summary>The rule that bars a zero-length literal from an ALPHABET or CLASS literal operand: SR11 of §2023:12.3.7.3.
    /// COBOL-2002's SR11 (§2002:12.2.6.2) names the symbolic character alone, so there the literal's own rule refuses it, the
    /// national literal's for a national operand; COBOL-85 has no such sentence, only the length of a nonnumeric literal, "1
    /// through 160 characters" (§1985:IV.4.2.2.2.1).</summary>
    private string ZeroLengthBarRule(bool national) => national
        ? Edition.Edition.Cite("§1985:IV.4.2.2.2.1", "§2023:12.3.7.3 SR11",
            y2002: "§2002:8.3.1.2.4.2 SR1",
            y2014: "§2014:12.3.6.2 SR11")
        : Edition.Edition.Cite("§1985:IV.4.2.2.2.1", "§2023:12.3.7.3 SR11",
            y2002: "§2002:8.3.1.2.1.2 SR1",
            y2014: "§2014:12.3.6.2 SR11");

    /// <summary>The rule that bars a symbolic-character figurative constant from an ALPHABET or CLASS literal operand: SR11 of
    /// §2023:12.3.7.3, SR5 of §1985:VI.4.5.3.</summary>
    private string SymbolicBarRule() => Edition.Edition.CiteByChain("§2023:12.3.7.3 SR11",
        y2002: "§2002:12.2.6.2 SR11",
        y2014: "§2014:12.3.6.2 SR11");

    /// <summary>⛔ THE ONE DECODING of a figurative constant written in a SPECIAL-NAMES literal slot (ISO §2023:12.3.7.4
    /// GR10; §2023:8.3.3.6.3 SR1 — "<i>A figurative constant may be used whenever 'literal' appears in a format</i>"): the
    /// characters it stands for, or null after a refusal. SPACE, QUOTE and ZERO are their §2023:8.3.3.6.4 GR1 characters;
    /// HIGH-VALUE and LOW-VALUE are the NATIVE extremes (GR10); <c>ALL literal-1</c> is literal-1 itself (§2023:8.3.3.6.4
    /// GR3 c, "<i>the length of the string is the length of literal-1</i>"), <c>ALL SPACE</c> and its kin one
    /// character (GR3 b). The ONE refusal the slots share is SR11's "<i>neither a symbolic-character figurative
    /// constant nor a zero-length literal</i>": <c>ALL symbolic-character-1</c> is the symbolic-character figurative
    /// constant a literal-slot can still spell (Format 7), and draws that SR11 refusal, not a "not a character"
    /// report — a real rule answering a different question.</summary>
    private string? SpecialNamesFigurative(Core.FigurativeConstantContext fig, FigurativeSlot slot)
    {
        if (fig.ALL() is null) return AlphabetFigurative(fig.GetText()) ?? FigurativeNotACharacter(fig, slot);
        if (fig.cobolWord() is { } word && IsSymbolicCharacterName(word.GetText()))
        {
            Edition.Error(slot.SymbolicCode, $"{slot.What}: {ConcatFolder.Spelling(fig)} — {slot.SymbolicClause} ({EditionInfo.Designated(slot.SymbolicCitation)})");
            return null;
        }
        return ConcatFolder.FoldAllLiteral(fig, LiteralEnvironment.SpecialNames(_host, refusesSymbolicCharacters: true),
                Edition) is { } literal1 ? AllLiteralCharacters(fig, literal1, slot)
            : AlphabetFigurative(fig.GetChild(1).GetText()) is { } oneChar ? oneChar
            : FigurativeNotACharacter(fig, slot);
    }

    /// <summary>A figurative constant that names no character (<c>ALL</c> over a word that is neither a literal nor
    /// a constant) — never an operand of these clauses: §2023:12.3.7.4 GR10 maps HIGH-VALUE and LOW-VALUE, §2023:8.3.3.6.4 GR1
    /// SPACE, QUOTE and ZERO, and nothing maps the rest. (The predefined NULL is no figurative constant at all —
    /// §2023:8.4.3.10.3 SR1, <see cref="PredefinedNullRule"/>.)</summary>
    private string? FigurativeNotACharacter(Core.FigurativeConstantContext fig, FigurativeSlot slot)
    {
        Edition.Error(slot.ClassCode, $"{slot.What}: {ConcatFolder.Spelling(fig)} — the figurative constant is not a character of the native "
            + "character set, so it cannot be an operand of this clause (ISO §2023:12.3.7.4 GR10 names HIGH-VALUE and "
            + "LOW-VALUE; §2023:8.3.3.6.4 GR1 SPACE, QUOTE and ZERO)");
        return null;
    }

    /// <summary>The characters of an <c>ALL literal-1</c> operand: literal-1 itself (§2023:8.3.3.6.4 GR3 c, "the length
    /// of the string is the length of literal-1"), folded by the ONE Format 6 reader
    /// (<see cref="ConcatFolder.FoldAllLiteral"/> — a quoted literal, a concatenation expression classed by the
    /// pairwise §2023:8.8.3.3 GR1 fold, or a constant-name) and held to the slot's class rule as ONE literal: a
    /// concatenation expression is "equivalent to a literal of the same class and value" (§2023:8.8.3.3 GR3).</summary>
    private string? AllLiteralCharacters(Core.FigurativeConstantContext fig, ConcatFolder.Folded literal1,
        FigurativeSlot slot)
    {
        if (slot.Admits(literal1.Category)) return literal1.Value;
        Edition.Error(slot.ClassCode, $"{slot.What}: {ConcatFolder.Spelling(fig)} — {slot.ClassClause} ({EditionInfo.Designated(slot.ClassCitation)})");
        return null;
    }

    /// <summary>The CLASS of a noninteger literal operand — alphanumeric (§2023:8.3.3.2, incl. the hexadecimal format
    /// X"hh…"), national (§2023:8.3.3.5 — N"…" / NX"…") or boolean — as §2023:12.3.7.3 SR14 b2/c2 and SR17 b3/c3 ask it; null for a
    /// word that is no quoted literal. ⛔ ONE classifier, <see cref="CobolLiteral.ClassOf"/>, keyed on the parsed
    /// PREFIX: the former alphanumeric test asked <c>CobolLiteral.IsStringLiteral</c>, which answers true for EVERY
    /// prefixed quoted literal, so N"A" and B"1" passed as alphanumeric and <c>ALPHABET A IS N"A"</c> /
    /// <c>CLASS C IS N"0" THRU N"9"</c> compiled clean. A §2023:8.8.3.3 concatenation expression is of
    /// the class §2023:8.8.3.3 GR1 folds pairwise — THE ConcatFolder answer, never the leading operand's prefix, which
    /// called <c>SPACE &amp; N"A"</c> alphanumeric.</summary>
    internal LiteralClass? OperandLiteralClass(Core.LiteralContext lit)
    {
        if (lit.nonNumericLiteral()?.concatenationExpression() is { } ce)
            return ConcatFolder.ClassOf(ce, LiteralEnvironment.SpecialNames(_host, refusesSymbolicCharacters: true)) switch
            {
                PicCategory.National => LiteralClass.National,
                PicCategory.Boolean => LiteralClass.Boolean,
                _ => LiteralClass.Alphanumeric,
            };
        return CobolLiteral.ClassOf(lit.GetText());
    }

    /// <summary>⛔ THE ONE QUESTION "IS THIS SPECIAL-NAMES LITERAL OPERAND ZERO-LENGTH?" (ISO §2023:12.3.7.3 SR11 — literal-1
    /// … literal-6 and literal-9 "shall specify neither a symbolic-character figurative constant nor a zero-length
    /// literal"). It is asked of the literal AS DECODED, never of its tokens: §2023:8.8.3.3 GR2 makes a
    /// concatenation of zero-length literals a zero-length literal, and GR3 makes any concatenation expression usable
    /// "anywhere a literal of that class may be used", so <c>"" &amp; ""</c> is the zero-length literal SR11 bars. The
    /// ALPHABET / CLASS operands (<see cref="LiteralPhraseOperand"/>) would test the raw token (not zero-length as written)
    /// while the LOCALE / ORDER TABLE literals (<see cref="TryClauseTextLiteral"/>) test the folded value, so
    /// <c>ALPHABET AZ IS "" &amp; ""</c> would compile clean beside the LOCALE clause's refusal of the same operand. A plain
    /// token is asked structurally (<see cref="CobolLiteral.IsZeroLength"/> — a malformed hexadecimal literal decodes to
    /// nothing too and is LiteralScreen's COBOL1635, not SR11), a concatenation through the fold's diagnostic-free
    /// walk (the reporting fold is <see cref="LiteralCharsOf"/>'s).</summary>
    private bool IsZeroLengthOperand(Core.LiteralContext lit) =>
        lit.nonNumericLiteral()?.concatenationExpression() is { } ce
            ? ConcatFolder.Peek(ce, LiteralEnvironment.SpecialNames(_host, refusesSymbolicCharacters: true)).Value.Length == 0
            : CobolLiteral.IsZeroLength(lit.GetText());

    /// <summary>The constant-name arm of <see cref="IsZeroLengthOperand"/>: a constant-name is "as if literal-1 … were
    /// written" (§2023:13.10.4 GR1), so a nonnumeric constant whose literal-1 is zero-length is the zero-length literal SR11
    /// bars. The same structural test <c>ConcatFolder</c> takes of a constant operand (its re-quoted
    /// <see cref="ConstantDef.RawText"/>).</summary>
    private static bool IsZeroLengthConstant(ConstantDef constant) =>
        constant.Category is not PicCategory.Numeric && CobolLiteral.IsZeroLength(constant.RawText);

    /// <summary>Whether <paramref name="word"/> is a symbolic-character name of this paragraph — declared by any
    /// SYMBOLIC CHARACTERS clause, read syntactically because the clauses are order-free, or already
    /// bound. The ONE recognition §2023:12.3.7.3 SR11 asks, of a bare operand and of a concatenation operand alike.</summary>
    internal bool IsSymbolicCharacterName(string word) =>
        _host.Symbols.Configuration.IsSymbolicCharacterName(word);

    /// <summary>The characters of an alphabet-entry string literal: a §2023:8.8.3.3 GR3 concatenation folded first — in
    /// the SPECIAL-NAMES environment (§2023:12.3.7.4 GR10's native extremes), with §2023:12.3.7.3 SR11's
    /// symbolic-character prohibition when <paramref name="sr11"/> —, the §2023:8.3.3.2 hexadecimal format decoded
    /// pairwise, otherwise the literal's own characters. ⛔ It never resolves an ORDINAL — that is SR14 b1/c1's job
    /// and it lives in <see cref="AlphabetOperands"/>, so the ALPHABET path cannot inherit the CLASS clause's
    /// descriptor, message and rule number.
    /// <para>⛔ A word that is not a literal is not a literal: this does not END with <c>return text</c>,
    /// the SPELLING of whatever it is handed, which would make <c>ALPHABET X IS SPACE</c> position S, P, A, C, E
    /// and <c>CURRENCY SIGN IS SPACE PICTURE SYMBOL "#"</c> bind the currency string "SPACE"
    /// (the other caller). Both callers screen the operand's class first (<see cref="LiteralPhraseOperand"/>,
    /// <see cref="CurrencyOperandOf"/>), so what reaches here is a quoted literal — hexadecimal included, which
    /// <see cref="CobolLiteral.Decode"/> decodes itself — or a concatenation expression, and anything else is a caller
    /// that skipped its screen: a defect to find at once, never a value to invent.</para></summary>
    internal string LiteralCharsOf(Core.LiteralContext lit, bool sr11)
    {
        if (lit.nonNumericLiteral()?.concatenationExpression() is { } ce)
            return ConcatFolder.Fold(ce, Edition, LiteralEnvironment.SpecialNames(_host, sr11)).Value;
        string text = lit.GetText();
        string textWritten = WrittenSource.Of(lit);
        if (CobolLiteral.IsStringLiteral(text)) return CobolLiteral.Decode(text);
        throw new InvalidOperationException($"'{textWritten}' is neither a quoted literal nor a concatenation expression — "
            + "the caller shall refuse an operand of any other form before decoding it (kb/Work PB791)");
    }

    /// <summary>The one-character rule a THROUGH (or, in an alphabet, ALSO) phrase imposes on its operands —
    /// §2023:12.3.7.3 SR14 b3/c3 for the ALPHABET clause, SR17 b4/c4 for the CLASS clause, one check for both. False,
    /// with each offending operand reported, when any is not exactly one character.
    /// <para>⛔ The syntax rule governs "each alphanumeric / national LITERAL", so it is asked of the operand AS WRITTEN
    /// (<see cref="PhraseOperand.IsOrdinal"/>): a NUMERIC literal is an ordinal, names exactly one character of its set,
    /// and is held to the ordinal rule instead (SR14 b1/c1, SR17 b2/c2). What a THROUGH phrase then needs of that
    /// character is a POSITION in the native set: §2023:12.3.7.4 GR12 (CLASS) expands "the contiguous characters in the native
    /// character set" between the bounds and GR7 k5 (ALPHABET) "the set of consecutive characters in the native character
    /// set", and the native national set is the 65,536 UTF-16 code units (DOC-A.1-188; docs/CONFORMANCE.md) — so a
    /// numeric ordinal under <c>IN</c> UCS-4 / UTF-8 that names a SUPPLEMENTARY character (two code units) is a character
    /// with no position in that run, and is refused under the rule that says so, not under c4. An ALSO
    /// phrase (ALPHABET only, GR7 k6: the operands share ONE ordinal position) asks the same of each operand.</para></summary>
    /// <param name="through">True for a THROUGH phrase, false for an ALSO phrase — the rule the supplementary-character
    /// refusal names.</param>
    private bool OneCharacterOperands(IReadOnlyList<PhraseOperand> operands, LiteralPhraseRules r, bool through)
    {
        bool ok = true;
        foreach (var op in operands)
        {
            if (op.IsOrdinal)
            {
                if (op.Characters.Length == 1) continue;
                if (op.Members > 1)
                {
                    // An ordinal that lands on an ALSO group (GR7 k6) names SEVERAL characters, and a THROUGH bound
                    // is ONE character: the specification defines no run that begins at, or ends at, a group.
                    // ⚠ No COBOL-85 program reaches this rule: an ordinal is read here only against the CLASS clause's IN
                    // alphabet-name, which 1985 does not have, so at 85 the edition gate class-clause-in-alphabet-2002 has already
                    // refused the program and this line follows it (refusal pb1095-class-in-also-group-through). Its 1985 arm names
                    // the 1985 ALPHABET rule that gives ALSO characters one ordinal position, §1985:VI.4.5.4 GR4d.6 (kb/Work PB4950).
                    Edition.Error(r.Code, $"{r.What}: the ordinal {op.Spelling} names {op.Members} characters of the "
                        + "character set referenced by the IN alphabet (an ALSO group shares one ordinal position, "
                        + $"{Edition.Edition.CiteRule("§1985:VI.4.5.4 GR4d.6", "§2023:12.3.7.4 GR7 k6",
                            y2002: "§2002:12.2.6.3 GR7 k6",
                            y2014: "§2014:12.3.6.3 GR7 k6")}), "
                        + "so it is no single character to begin or end the run of native "
                        + $"characters a THROUGH phrase expands ({Edition.Edition.CiteRuleByChain("§2023:12.3.7.4 GR12",
                            y2002: "§2002:12.2.6.3 GR12",
                            y2014: "§2014:12.3.6.3 GR12")})");
                    ok = false;
                    continue;
                }
                Edition.Error(r.Code, $"{r.What}: the ordinal {op.Spelling} names a character outside the native "
                    + $"{(r.National ? "national" : "alphanumeric")} character set (it needs {op.Characters.Length} of its "
                    + "16-bit code units), so it has no position in "
                    + (through
                        ? "the run of native characters a THROUGH phrase expands "
                          + "(" + (r.RuleNumber == "SR17"
                              ? Edition.Edition.CiteRuleFrom2002("§2002:12.2.6.3 GR12", "§2023:12.3.7.4 GR12", y2014: "§2014:12.3.6.3 GR12")
                              : Edition.Edition.CiteRuleFrom2002("§2002:12.2.6.3 GR7k.5", "§2023:12.3.7.4 GR7k.5", y2014: "§2014:12.3.6.3 GR7k.5"))
                        : "the native character set whose characters an ALSO phrase gives one shared ordinal position "
                          + "(" + Edition.Edition.CiteRuleFrom2002("§2002:12.2.6.3 GR7k.6", "§2023:12.3.7.4 GR7k.6", y2014: "§2014:12.3.6.3 GR7k.6"))
                    + "; the native set is the 65,536 UTF-16 code units — WiseOwl COBOL's conformance statement, DOC-A.1-188)");
                ok = false;
                continue;
            }
            string chars = op.Characters;
            if (chars.Length != 1)
            {
                Edition.Error(r.Code, $"{r.What}: the operand '{chars}' is {chars.Length} characters — each "
                    + $"{(r.National ? "national" : "alphanumeric")} literal, when {r.LengthPhrases} is specified, shall "
                    + $"be one character in length ({r.DesignatedCitation(Edition.Edition, r.LengthItem)})");
                ok = false;
            }
        }
        return ok;
    }
}
