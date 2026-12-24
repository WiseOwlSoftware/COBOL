// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using DialectBehavior = WiseOwl.Cobol.Runtime.DialectBehavior;
using DialectBehaviors = WiseOwl.Cobol.Runtime.DialectBehaviors;

/// <summary>The CURRENCY SIGN clause and the unit's currency-sign set (ISO §2023:12.3.7.2; §2023:12.3.7.3 SR18-SR28; §2023:12.3.7.4 GR13).
/// A partial of <see cref="SpecialNamesBinder"/>.</summary>
public sealed partial class SpecialNamesBinder
{
    /// <summary>⛔ THE SYNTAX RULES A CURRENCY SIGN LITERAL IS HELD TO, as data — one value per operand, the way
    /// <see cref="LiteralPhraseRules"/> does it for the ALPHABET / CLASS clauses (not a
    /// <c>rule</c> number glued onto one message, which could not say that the two operands carry DIFFERENT
    /// restrictions). §2023:12.3.7.3 SR18 — "<i>Literal-7 shall be an alphanumeric or national literal that is not a
    /// figurative constant</i>" — and SR26 — "<i>Literal-8 shall be an alphanumeric or national literal consisting of
    /// a single character from the computer's compile-time coded character set. It shall be neither a figurative
    /// constant nor a hexadecimal literal</i>" (the one-character half is a LENGTH rule, asked of the decoded
    /// characters by <see cref="SwitchBindCurrency"/>; everything here is about what the operand IS as written).</summary>
    /// <param name="Name">The standard's name for the operand.</param>
    /// <param name="Rule">The syntax rule, "SR18" / "SR26".</param>
    /// <param name="Rule1985">The COBOL-85 rule that states the same requirement (§1985:VI.4.5.3 SR12 for literal-6, the one
    /// literal the 1985 clause has), or null for an operand the 1985 clause does not have: literal-8 is COBOL-2002's PICTURE
    /// SYMBOL phrase, so below 2002 it is an edition gate and cites where it begins (kb/Work PB4950).</param>
    /// <param name="Requirement">The rule's own words, for the diagnostic.</param>
    /// <param name="RefusesHexadecimal">True when a literal in hexadecimal format is refused outright (SR26, from the 2014 text). A
    /// hexadecimal literal-7 is the opposite: SR19 REQUIRES the PICTURE SYMBOL phrase for it and NOTE 1 exempts its
    /// content from the compile-time currency-string limitations.</param>
    private sealed record CurrencyOperand(string Name, string Rule, string Rule2002, string Rule2014, string Requirement,
        bool RefusesHexadecimal, string? Rule1985 = null, string? Requirement2002 = null, string? Name1985 = null,
        string? Requirement1985 = null)
    {
        /// <summary>The operand's name in the general format of the edition in force: the one literal of the 1985 clause is literal-6.</summary>
        public string NameAt(EditionInfo edition) => edition.Choose(Name1985 ?? Name, Name);

        /// <summary>The rule's citation in the edition in force, without the "ISO " lead-in: §2023:12.3.7.3, §2014:12.3.6.2 or
        /// §2002:12.2.6.2 under that text's own number, and the 1985 rule where 1985 has one (the 2002 rule stands for a
        /// literal-8 that COBOL-85 lacks, P2.3a(a)).</summary>
        public string CitationAt(EditionInfo edition) =>
            edition.Cite(Rule1985 ?? $"§2002:12.2.6.2 {Rule2002}", $"§2023:12.3.7.3 {Rule}",
                y2002: $"§2002:12.2.6.2 {Rule2002}", y2014: $"§2014:12.3.6.2 {Rule2014}");

        /// <summary>What the rule asks of the operand, in the edition in force's words.</summary>
        public string RequirementAt(EditionInfo edition) => edition.Choose(Requirement1985 ?? Requirement2002 ?? Requirement, Requirement, y2002: Requirement2002);

        public static CurrencyOperand Literal7 { get; } = new("literal-7", "SR18", "SR18", "SR18",
            "an alphanumeric or national literal that is not a figurative constant", RefusesHexadecimal: false,
            Rule1985: "§1985:VI.4.5.3 SR12", Name1985: "literal-6", Requirement1985: "a nonnumeric literal that is not a figurative constant");

        // §2002:12.2.6.2 SR22: "Literal-8 shall be an alphanumeric literal consisting of a single character. It shall not be a
        // figurative constant."
        public static CurrencyOperand Literal8 { get; } = new("literal-8", "SR26", "SR22", "SR26",
            "an alphanumeric or national literal that is neither a figurative constant nor a hexadecimal literal",
            RefusesHexadecimal: true,
            Requirement2002: "an alphanumeric literal consisting of a single character that is not a figurative constant");
    }

    /// <summary>One CURRENCY SIGN clause operand as the rules read it: its characters, whether it is WRITTEN in
    /// hexadecimal format (§2023:12.3.7.3 SR19 / SR26 and NOTE 1 ask the form, never the decoded characters) and its class
    /// (SR28's input — alphanumeric or national; every other class was refused).</summary>
    private readonly record struct CurrencyLiteral(string Text, bool Hexadecimal, LiteralClass Class);

    /// <summary>A CURRENCY SIGN clause operand, or null when it is not a literal the operand's rule admits
    /// (<see cref="CurrencyOperand"/>): a NUMERIC literal (⛔ refused: reading it through
    /// the CLASS clause's ordinal helper would make <c>CURRENCY SIGN IS 65</c> the currency symbol 'A'), a BOOLEAN one, a
    /// FIGURATIVE constant (SR18 for literal-7 and SR26 for literal-8 — ⛔ refused, because a
    /// screen by class alone would let <c>LiteralCharsOf</c> decode a figurative constant as its own SPELLING:
    /// <c>CURRENCY SIGN IS SPACE PICTURE SYMBOL "#"</c> would bind the currency string "SPACE"), the predefined NULL (an
    /// identifier, §2023:8.4.3.10.3 SR1 — never a literal), and, for literal-8, a hexadecimal literal (SR26, whatever it
    /// decodes to). The decision is made from the operand as WRITTEN, never from the decoded characters — for a
    /// constant-name, from literal-1 of its entry, which §2023:13.10.4 GR1 substitutes "as if literal-1 …
    /// were written where constant-name-1 is written" (<see cref="DataBinder.SpecialNamesConstant"/>).</summary>
    private CurrencyLiteral? CurrencyOperandOf(Core.SpecialNamesLiteralContext operand, CurrencyOperand op)
    {
        string? what;
        string spelling;
        CurrencyLiteral? value = null;
        // ⛔ Literal-8's hexadecimal refusal first appears in the 2014 text (§2014:12.3.6.2 SR26); §2002:12.2.6.2 SR22 asks an
        // alphanumeric literal of one character that is no figurative constant, and names no hexadecimal form.
        bool refuseHexadecimal = op.RefusesHexadecimal && DialectBehaviors.IsActive(DialectBehavior.CurrencyHexadecimalLiteralRules, Edition.DialectLevel);
        if (operand.literal() is { } lit)
        {
            var nn = lit.nonNumericLiteral();
            if (nn?.predefinedNull() is not null)
            {
                PredefinedNullRule.Report(Edition, $"the {op.NameAt(Edition.Edition)} of a CURRENCY SIGN clause — {op.RequirementAt(Edition.Edition)} "
                    + $"({EditionInfo.Designated(op.CitationAt(Edition.Edition))})");
                return null;
            }
            // The literal's CLASS is the grammar's answer (§2023:8.3.3.3.1: "Numeric literals are of the class and category
            // numeric" — the lexer's numeric-literal rule decides it), never a C# parse of its text:
            // `int.TryParse || decimal.TryParse` answered "not numeric" for a 30- or 31-digit numeric literal (beyond
            // decimal's range), which then fell into the alphanumeric path and was refused under the wrong rule. A
            // §2023:8.8.3 concatenation expression is "equivalent to a literal" (§2023:8.8.3.3 GR3), never one in hexadecimal format.
            // A literal whose format the edition lacks is refused once, by its format gate, and has no class a rule of the
            // clause may judge (kb/Work PB7431): the clause names no currency string.
            if (!LiteralScreen.EditionHasFormat(lit.GetText(), Edition.Edition)) return null;
            bool hex = nn?.concatenationExpression() is null && CobolLiteral.IsHexadecimalFormat(lit.GetText());
            var cls = OperandLiteralClass(lit);
            what = nn?.figurativeConstant() is not null ? "a figurative constant"
                : lit.numericLiteral() is not null ? "a numeric literal"
                : refuseHexadecimal && hex ? "a hexadecimal literal"
                : cls is LiteralClass.Boolean ? "a boolean literal"
                : null;
            spelling = ConcatFolder.Spelling(lit);
            // CURRENCY: no NATIONAL phrase; SR11 names no literal-7/-8.
            if (what is null)
                value = new(LiteralCharsOf(lit, sr11: false), hex,
                    cls is LiteralClass.National ? LiteralClass.National : LiteralClass.Alphanumeric);
        }
        else
        {
            var word = operand.cobolWord();
            // A symbolic-character name reaches here as a word, and it is a figurative constant (§2023:8.3.3.6.2 Format 7;
            // §1985:IV.4.2.2.2.3 GR7), so it breaks the operand's FIGURATIVE rule (SR18 for literal-7, SR26 for literal-8) —
            // not "names no constant entry" (the kb/Work PB7392 sweep; TryClauseTextLiteral asks the same of literal-4/-9).
            if (IsSymbolicCharacterName(word.GetText()))
            {
                Report($"CURRENCY SIGN {word.GetText()}: {op.NameAt(Edition.Edition)} shall be {op.RequirementAt(Edition.Edition)} — this is a figurative constant, "
                    + $"the symbolic-character '{word.GetText()}' ({EditionInfo.Designated(op.CitationAt(Edition.Edition))})");
                return null;
            }
            if (_host.SpecialNamesConstant(word, Report, $"CURRENCY SIGN {word.GetText()}", op.NameAt(Edition.Edition)) is not { } k)
                return null;
            // A constant's literal-1 is never a figurative constant (§2023:13.10.3 SR6), so its class and its form remain;
            // the form is literal-1 as written (ConstantDef.WrittenLiteral: through a constant-name written AS another,
            // or a FROM compilation variable, §2023:13.10.4 GR1), never the entry's specification, which for AS KX is
            // the word KX.
            bool hex = k.WrittenLiteral is { } written && CobolLiteral.IsHexadecimalFormat(written);
            what = k.Category switch
            {
                PicCategory.Numeric => "a numeric literal",
                PicCategory.Boolean => "a boolean literal",
                _ when refuseHexadecimal && hex => "a hexadecimal literal",
                _ => null,
            };
            spelling = $"{word.GetText()} (the constant-name for {k.StandsFor})";
            if (what is null)
                value = new(k.Text, hex, k.Category is PicCategory.National ? LiteralClass.National : LiteralClass.Alphanumeric);
        }
        // §2002:12.2.6.2 SR22 asks literal-8 an ALPHANUMERIC literal; the national form is §2014:12.3.6.2 SR26's.
        if (value is { Class: LiteralClass.National } && op == CurrencyOperand.Literal8
            && !DialectBehaviors.IsActive(DialectBehavior.CurrencyPictureSymbolLiteralAlphanumericAndUnique, Edition.DialectLevel))
        {
            Report($"CURRENCY SIGN {spelling}: {op.NameAt(Edition.Edition)} shall be an alphanumeric literal consisting of a single character — this is a national literal "
                + $"({EditionInfo.Designated("§2002:12.2.6.2 SR22")})");
            // The symbol is still named: binding it keeps a later PIC U... from cascading behind the clause's one diagnostic.
        }
        if (value is not null) return value;
        // At COBOL-85 a numeric literal-6 breaks GR11 ("The literal must be nonnumeric"); SR12 names only the figurative
        // constant (kb/Work PB4950).
        string rule = what == "a numeric literal" ? Edition.Edition.Choose("§1985:VI.4.5.4 GR11", op.CitationAt(Edition.Edition))
            : op.CitationAt(Edition.Edition);
        Report($"CURRENCY SIGN {spelling}: {op.NameAt(Edition.Edition)} shall be {op.RequirementAt(Edition.Edition)} — this is {what} ({EditionInfo.Designated(rule)})");
        return null;

        // The clause's one report: the pre-catalog COBOL0892 band of CURRENCY SIGN operand rules.
        void Report(string message) => Edition.Error(DiagnosticCatalog.CurrencySignClauseForm, message);
    }

    /// <summary>Bind <c>CURRENCY [SIGN] [IS] literal-7 [WITH PICTURE SYMBOL literal-8]</c> (ISO §2023:12.3.7.3
    /// r18–r27) into the currency SET. Bare form: literal-7 is both currency string and symbol — a single
    /// character outside the r22 forbidden set. PICTURE SYMBOL form (2002+ — the 85 standard had only the
    /// single-character form): literal-7 is the currency string ("may have any length", r23 — at least one
    /// non-space character, none of <c>0-9 + - , . *</c>), literal-8 the one-character symbol (r26/r27; a
    /// hexadecimal literal-7 requires this form, r19). r21: two clauses may not give equivalent symbols
    /// different strings. r25's implied '$' is added by <see cref="FinalizeCurrencySigns"/>.
    /// <para>⛔ A CLAUSE REFUSED FOR ITS CURRENCY STRING STILL NAMES ITS PICTURE SYMBOL. In the PICTURE
    /// SYMBOL form the symbol is literal-8 and the string literal-7, two operands with rules of their own: each is
    /// judged, and a valid literal-8 is registered even when literal-7 broke SR18, SR23 a) or SR23 b)
    /// (<see cref="CurrencyDefinition.OfRefusedClause"/>), so a later <c>PIC #9.99</c> is not a cascade of COBOL0808 /
    /// COBOL0819 behind the clause's one diagnostic. In the bare form literal-7 IS the symbol, so a refused literal-7
    /// names none.</para></summary>
    private void SwitchBindCurrency(Core.CurrencySignClauseContext cur)
    {
        var operands = cur.specialNamesLiteral();
        if (operands.Length == 0) return;
        var operand7 = CurrencyOperandOf(operands[0], CurrencyOperand.Literal7);
        if (cur.PIC() is not null)
        {
            // currency-picture-symbol-2002 (§2023:12.3.7): the pass owns the edition gate (Exec Step E).
            // PICMODE exploit: the word between PICTURE and literal-8 arrives as a PIC_STRING token — it must be
            // the keyword SYMBOL (the grammar cannot distinguish; semantic check per the grammar's own note). SYMBOL is a
            // §2023:8.10 context-sensitive word the lexer does not tokenize, so it is asked through the group's
            // >>COBOL-WORDS map: a synonym of it is the word (§2023:7.3.10.4 GR2).
            // A SYMBOL a directive of the group withdrew (UNDEFINE, SUBSTITUTE) is not the word the phrase requires
            // (GR3, GR4): the refusal names that cause, not an "expected SYMBOL" the same sentence's reader cannot satisfy.
            //
            if (cur.PIC_STRING()?.GetText() is { } sym && !_host.CobolWords.Is(sym, "SYMBOL"))
                Edition.Error(DiagnosticCatalog.CurrencySignClauseForm, _host.CobolWords.RemovedBy("SYMBOL") is { } withdrawn
                    ? $"CURRENCY SIGN: PICTURE {sym}: " + WithdrawnWordNote.OfSyntax(withdrawn, "the WITH PICTURE SYMBOL phrase", "SYMBOL")
                    : $"CURRENCY SIGN: expected 'WITH PICTURE SYMBOL', found 'PICTURE {sym}' (ISO §2023:12.3.7)");
            // The currency string and its class (SR28's input), or null when literal-7 was refused.
            CurrencyDefinition? stringDefinition = operand7 is { } literal7 && CurrencyStringAdmitted(literal7)
                ? new CurrencyDefinition(literal7.Text, literal7.Class) : null;
            string? literal8 = operands.Length > 1 ? CurrencyOperandOf(operands[1], CurrencyOperand.Literal8)?.Text : "";
            if (literal8 is null) return;
            if (literal8.Length != 1)
            {
                Edition.Error(DiagnosticCatalog.CurrencySignClauseForm, "CURRENCY SIGN: the PICTURE SYMBOL literal shall be a single "
                    + $"character ({Edition.Edition.CiteRuleFrom2002("§2002:12.2.6.2 SR22", "§2023:12.3.7.3 SR26", y2014: "§2014:12.3.6.2 SR26")})");
                return;
            }
            // §2002:12.2.6.2 SR22: "No two occurrences of literal-8 may be the same value" — dropped from the 2014 text, whose SR21
            // lets two clauses give the same symbol the identical string.
            if (!Cfg.PictureSymbolLiterals.Add(literal8[0])
                && !DialectBehaviors.IsActive(DialectBehavior.CurrencyPictureSymbolLiteralAlphanumericAndUnique, Edition.DialectLevel))
            {
                Edition.Error(DiagnosticCatalog.CurrencySymbolRule, $"CURRENCY SIGN: the PICTURE SYMBOL literal '{literal8[0]}' is already "
                    + $"the literal-8 of an earlier clause ({EditionInfo.Designated("§2002:12.2.6.2 SR22")})");
                return;
            }
            ValidateCurrencyChar(literal8[0], "PICTURE SYMBOL literal");   // r27 — same forbidden set as r22
            RegisterCurrency(literal8[0], stringDefinition);
            return;
        }
        // Bare form (the COBOL-85 surface): r22 — one character, both string and symbol.
        if (operand7 is not { } bare) return;
        // SR19: a hexadecimal literal-7 (X"…" / NX"…") requires the PICTURE SYMBOL phrase. Detected on the operand's
        // WRITTEN form (the decoded characters cannot tell the forms apart), by CurrencyOperandOf. ⛔ The rule first appears
        // in the 2014 text (§2014:12.3.6.2 SR19); §2002:12.2.6.2 has no rule naming a hexadecimal literal-7,
        // so at COBOL-2002 a single-character X"40" is the one-character literal its SR19 asks, and below 2002 the
        // literal's own introduction gate refuses it.
        if (bare.Hexadecimal && DialectBehaviors.IsActive(DialectBehavior.CurrencyHexadecimalLiteralRules, Edition.DialectLevel))
            Edition.Error(DiagnosticCatalog.CurrencySignLiteralRule, "CURRENCY SIGN: a hexadecimal currency literal requires the PICTURE "
                + "SYMBOL phrase (" + EditionInfo.Designated(HexadecimalCurrencyRule) + ")");
        if (bare.Text.Length != 1)
        {
            Edition.Error(DiagnosticCatalog.CurrencySignLiteralRule, $"CURRENCY SIGN \"{bare.Text}\": without PICTURE SYMBOL the literal "
                + "shall consist of a single character (" + Edition.Edition.CiteRuleByChain("§2023:12.3.7.3 SR22",
                    y2002: "§2002:12.2.6.2 SR19",
                    y2014: "§2014:12.3.6.2 SR22") + ")");
            return;
        }
        ValidateCurrencyChar(bare.Text[0], "CURRENCY SIGN literal");
        RegisterCurrency(bare.Text[0], new CurrencyDefinition(bare.Text, bare.Class));
    }

    /// <summary>§2023:12.3.7.3 SR23 a)/b) — the content of a PICTURE SYMBOL form's currency STRING (its length is free);
    /// reported here, true when it is admitted.</summary>
    private bool CurrencyStringAdmitted(CurrencyLiteral literal7)
    {
        if (literal7.Text.Trim().Length == 0)
        {
            Edition.Error(DiagnosticCatalog.CurrencySignLiteralRule, "CURRENCY SIGN: the currency string shall contain at least one "
                + "non-space character (" + Edition.Edition.CiteRuleFrom2002("§2002:12.2.6.2 SR20a", "§2023:12.3.7.3 SR23a", y2014: "§2014:12.3.6.2 SR23a") + ")");
            return false;
        }
        // SR23 b is a compile-time limitation on the characters of a currency string, which SR19's NOTE 1 says
        // does not reach "the alphanumeric or national characters represented by hexadecimal literals used as
        // currency strings" — their content is the runtime coded character set's, used exactly as written. ⛔ That NOTE
        // first appears in the 2014 text (§2014:12.3.6.2 SR19); §2002:12.2.6.2 SR20b has no such exemption and refuses
        // the digits and + - , . * of a literal-7 whatever its form, so below 2014 a hexadecimal
        // literal's decoded characters are checked like any other's.
        bool exempt = literal7.Hexadecimal && DialectBehaviors.IsActive(DialectBehavior.CurrencyHexadecimalLiteralRules, Edition.DialectLevel);
        if (!exempt && literal7.Text.Any(c => char.IsAsciiDigit(c) || c is '+' or '-' or ',' or '.' or '*'))
        {
            Edition.Error(DiagnosticCatalog.CurrencySignLiteralRule, $"CURRENCY SIGN \"{literal7.Text}\": a currency string may not contain the "
                + "digits 0 through 9 or the characters '+' '-' ',' '.' '*' ("
                + EditionInfo.Designated(CurrencyStringRule) + ")");
            return false;
        }
        return true;
    }

    /// <summary>Bind <paramref name="symbol"/> into the currency set: to <paramref name="definition"/>, or — null — as
    /// the symbol of a clause refused for its currency string (<see cref="CurrencyDefinition.OfRefusedClause"/>),
    /// which neither meets nor makes a §2023:12.3.7.3 SR21 conflict and adds no string to §2023:15.68.3 AR3's count.</summary>
    private void RegisterCurrency(char symbol, CurrencyDefinition? definition)
    {
        // Two equivalent symbols have one key (§2023:12.3.7.3 SR20 and SR21).
        char key = CurrencySymbolEquivalence.Fold(symbol, Edition.DialectLevel);
        if (key == '$') Cfg.DollarSpecified = true;   // r25 — a clause named '$' as literal-8: no implied clause
        bool isBound = Cfg.DeclaredCurrencySigns.TryGetValue(key, out var bound);
        if (definition is not { } defined)
        {
            if (!isBound) Cfg.DeclaredCurrencySigns[key] = CurrencyDefinition.OfRefusedClause(symbol);
            return;
        }
        // §2023:12.3.7.3 SR28's input: the CLASS of literal-7 — alphanumeric (a plain or X"…" literal) or national (N"…" /
        // NX"…", a §2023:8.8.3.3 concatenation folding to national, or a constant-name of either). Boolean and every other
        // shape were refused by CurrencyOperandOf.
        // r21: no two clauses may bind equivalent symbols to different strings — and a string of the other CLASS is
        // not the identical string (SR28 would then confine the one symbol to display AND to national items). A refused
        // clause's placeholder states no string, so it neither conflicts nor survives a clause that does.
        if (isBound && !bound.ClauseRefused && bound != defined)
        {
            Edition.Error(DiagnosticCatalog.CurrencySymbolRule, $"CURRENCY SIGN: the symbol '{symbol}' is already bound to "
                + $"{(bound.LiteralClass is LiteralClass.National ? "national " : "")}\"{bound.Text}\" "
                // COBOL-2002 has no SR21; its uniqueness rule is literal-8's (§2002:12.2.6.2 SR22) beside SR24's class rule.
                + $"({Edition.Edition.CiteRuleFrom2002("§2002:12.2.6.2 SR22; SR24", "§2023:12.3.7.3 SR21; SR28", y2014: "§2014:12.3.6.2 SR21; SR28")})");
            return;
        }
        Cfg.DeclaredCurrencySigns[key] = defined;
        Cfg.ExplicitCurrencyStrings.Add(defined.Text);
        if (defined.Text == "$") Cfg.DollarSpecified = true;   // r25 — a clause named '$' as literal-7
    }

    /// <summary>Report <paramref name="c"/> when the edition's forbidden currency-symbol set holds it
    /// (<see cref="CurrencySymbolExclusion.For"/>, the one home of each edition's list).</summary>
    private void ValidateCurrencyChar(char c, string what)
    {
        var exclusion = CurrencySymbolExclusion.For(Edition.DialectLevel);
        if (exclusion.Excludes(c))
            Edition.Error(DiagnosticCatalog.CurrencySymbolRule, $"{what} '{c}': not a valid currency symbol — digits, "
                + $"{exclusion.LetterText}, space, and + - , . * / ; ( ) \" = are excluded ({exclusion.Citation})");
    }

    /// <summary>The PICTURE SYMBOL rule for a hexadecimal currency literal: §2014:12.3.6.2 SR19 below 2023 (asked from 2014 only),
    /// §2023:12.3.7.3 SR19 at 2023 (kb/Work PB4950).</summary>
    private string HexadecimalCurrencyRule
    {
        get
        {
            const string y2014 = "§2014:12.3.6.2 SR19";
            return Edition.Edition.Cite(y2014, "§2023:12.3.7.3 SR19", y2014, y2014: "§2014:12.3.6.2 SR19");
        }
    }

    /// <summary>The rule of the characters a currency string may not contain: 2002's SR20b (read at 85 too), 2014's and 2023's r23b.</summary>
    private string CurrencyStringRule
    {
        get
        {
            const string y2002 = "§2002:12.2.6.2 SR20b", from2014 = "§2023:12.3.7.3 SR23b";
            return Edition.Edition.Cite(y2002, from2014, y2002, from2014);
        }
    }
}

/// <summary>⛔ THE FORBIDDEN CURRENCY-SYMBOL SET OF EACH EDITION, HELD ONCE. Two lists exist:
/// <list type="bullet">
///   <item>COBOL-85, §1985:VI.4.5.4 GR11: the digits; "the uppercase letters A, B, C, D, P, R, S, V, X, Z; the lowercase
///     letters a through z; or the space"; and <c>* + - , . ; ( ) " =</c> and <c>/</c>. E and N are not picture symbols of
///     the 1985 PICTURE clause, so they are legal currency symbols, and every lowercase letter is excluded.</item>
///   <item>COBOL-2002 onward, §2002:12.2.6.2 SR19 and SR23, §2014:12.3.6.2 SR22 and SR27, §2023:12.3.7.3 SR22 and SR27
///     (one list): the digits; "A, B, C, D, E, N, P, R, S, V, X, Z, or their lowercase equivalents; or the space"; and the
///     same special characters.</item>
/// </list>
/// ⛔ "THEIR LOWERCASE EQUIVALENTS" ARE BASIC LETTERS: every excluded letter is a basic letter, and no edition's case mapping
/// (Annex D of 2002, Annex C of 2014 and 2023) pairs one of them with any character but its own small letter; <c>ſ</c>
/// (U+017F) is in no pair. No character outside the edition's COBOL character repertoire is equivalent to one of them either
/// (<see cref="CurrencySymbolEquivalence"/>), and WiseOwl COBOL prohibits no "additional characters" (§2014:8.1.1,
/// §2023:8.1.2; Annex A.1 item 44 of 2023; docs/CONFORMANCE.md DOC-A.1-44), so the list is all that is excluded.
/// <c>CurrencySymbolExclusionDriftTests</c> pins each row's letters to its rule's text.</summary>
internal sealed record CurrencySymbolExclusion(string UppercaseLetters, bool EveryLowercaseLetter, int Year, string Citation)
{
    /// <summary>The excluded special characters, the space among them: the same set in every edition.</summary>
    internal const string SpecialCharacters = " +-,.*/;()\"=";

    internal static readonly CurrencySymbolExclusion Cobol85 =
        new("ABCDPRSVXZ", EveryLowercaseLetter: true, Year: 85, "§1985:VI.4.5.4 GR11");

    internal static readonly CurrencySymbolExclusion Cobol2002 =
        new("ABCDENPRSVXZ", EveryLowercaseLetter: false, Year: 2002, "ISO §2002:12.2.6.2 SR19/SR23");

    internal static readonly CurrencySymbolExclusion Cobol2014 =
        Cobol2002 with { Year = 2014, Citation = "ISO §2014:12.3.6.2 SR22/SR27" };

    internal static readonly CurrencySymbolExclusion Cobol2023 =
        Cobol2014 with { Year = 2023, Citation = "ISO §2023:12.3.7.3 SR22/SR27" };

    /// <summary>The row of the edition <paramref name="year"/>.</summary>
    internal static CurrencySymbolExclusion For(int year) => EditionInfo.Of(year).Choose(Cobol85, Cobol2023, y2002: Cobol2002, y2014: Cobol2014);

    internal bool Excludes(char c) =>
        char.IsAsciiDigit(c)
        || SpecialCharacters.Contains(c)
        || UppercaseLetters.Contains(CurrencySymbolEquivalence.Fold(c, Year))
        || EveryLowercaseLetter && char.IsAsciiLetterLower(c);

    /// <summary>The letters of the row as its diagnostic names them.</summary>
    internal string LetterText => EveryLowercaseLetter
        ? $"the uppercase letters {string.Join(' ', UppercaseLetters.ToCharArray())}, the lowercase letters a through z"
        : $"the picture letters {string.Join(' ', UppercaseLetters.ToCharArray())} (either case)";
}

/// <summary>⛔ THE CASE EQUIVALENCE OF A CURRENCY SYMBOL, HELD ONCE: the key of the unit's currency set, the fold
/// of a PICTURE character-string and the exclusion list's letter test all ask it, so they cannot disagree. Two characters are
/// equivalent exactly when they have one key.
/// <list type="bullet">
///   <item>A CHARACTER OF THE EDITION'S COBOL CHARACTER REPERTOIRE, a basic letter or an extended letter, folds by the
///     edition's own case mapping and by nothing else. From 2014 the text sends it there: "In all other cases, compile-time
///     equivalence to that currency symbol is determined as specified in" the general rules of the repertoire
///     (§2014:12.3.6.2 SR20 over §2014:8.1.2.1 GR3 and GR4c; §2023:12.3.7.3 SR20 over §2023:8.1.3.2 GR3 and GR4b; Annex C of
///     each). COBOL-2002 says "If the currency symbol is a lowercase letter, it is treated as its uppercase equivalent"
///     (§2002:12.2.6.3 GR13) and "All lowercase letters in character-string-1 are equivalent to their corresponding
///     uppercase representations" (§2002:13.16.38.2 SR3); a letter is there "A basic letter or an extended letter"
///     (§2002:4), and the correspondence is Annex D's. So <c>é</c> is <c>É</c> at all three, and <c>ſ</c>, which no Annex
///     maps, is only itself. The pairs of an extended letter with a basic one are not applied, as in a word
///     (<see cref="CobolNames"/>).</item>
///   <item>A CHARACTER OUTSIDE THE REPERTOIRE is the implementor's from 2014 (the first sentence of SR20; Annex A.1 item 43 of
///     2023, docs/CONFORMANCE.md DOC-A.1-43, which changes with this code): it is equivalent to the other characters outside
///     the repertoire that have the same invariant-culture upper case. It is equivalent to a letter of the repertoire only
///     where the edition's Annex C maps that letter to it (2014's (04C0,04CF)); a wider equivalence would contradict SR20's
///     second sentence, which settles that letter's equivalences.</item>
///   <item>Below 2014 no rule gives a character outside the repertoire an equivalent, so it is only itself; at COBOL-85, which
///     has no extended letters, that is every character but the basic ones (§1985:VI.5.9.3 SR3).</item>
/// </list></summary>
internal static class CurrencySymbolEquivalence
{
    internal static char Fold(char c, int dialectLevel)
    {
        if (char.IsAscii(c)) return char.ToUpperInvariant(c);
        // A BMP letter's Annex mapping is a BMP letter (AnnexBCDriftTests).
        if (!CobolCharacterRepertoire.IsOutsideRepertoire(c, dialectLevel)) return (char)CobolNames.Fold(c, dialectLevel);
        if (!EditionInfo.Of(dialectLevel).CurrencySymbolOutsideRepertoireHasEquivalents) return c;
        char upper = char.ToUpperInvariant(c);
        return CobolCharacterRepertoire.IsOutsideRepertoire(upper, dialectLevel) ? upper : c;
    }
}
