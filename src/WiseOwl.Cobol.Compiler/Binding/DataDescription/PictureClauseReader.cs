// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The phrases of a PICTURE clause (ISO §2023:13.18.40.2): the LOCALE phrase of format 2 and the EDITING phrases of format 1, read for every
/// entry that writes a PICTURE clause. The character-string is <see cref="PictureAnalyzer"/>'s.
/// </summary>
internal sealed class PictureClauseReader(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>PICTURE Format 2 (locale), `LOCALE [IS locale-name-1] SIZE IS integer-1` (§2023:13.18.40.2), decoded ONCE for a data
    /// description entry and a report group entry (§2023:13.15.4 GR2 makes the report entry's PICTURE clause the same clause):
    /// the locale (SR37 through the ONE undeclared-locale-name path, COBOL1664; absent ⇒ the current locale at each edit,
    /// §2023:13.18.40.5 GR11) and SIZE integer-1 (§2023:13.18.40.4 GR17, the item's length). integer-1 is an integer-n, so a
    /// constant-name may stand for it (§2023:13.10.3 SR2) and the ONE reader asks the value the §2023:5.5 SR1 questions: a ZERO or
    /// over-limit literal is reported pre-bind by the one integer-n screen (Validation/IntegerOperandPass, COBOL2386), a
    /// constant is judged here. The analysis is AnalyzeLocaleEdited's (SR33–SR36 + Table 11 →
    /// COBOL1673). Null when the clause carries no LOCALE phrase. <paramref name="where"/> names the entry.</summary>
    internal LocaleEditSpec? PictureLocaleOf(Core.PictureClauseContext? pic, string where)
    {
        if (pic?.pictureLocalePhrase() is not { } lp) return null;
        var localeName = lp.cobolWord();   // locale-name-1 when written; LOCALE itself is the formatWord
        var locale = LocaleRef.Current;
        if (localeName is not null
            && _d.SpecialNames.ResolveLocaleName(localeName, localeName.GetText(), $"{where} PICTURE … LOCALE {WrittenSource.Of(localeName)}",
                Edition.Edition.CiteRuleFrom2002("§2002:13.16.38.2 SR31", "§2023:13.18.40.3 SR37", y2014: "§2014:13.18.40.2 SR34")
                + " — locale-name-1 shall be specified in the LOCALE clause in the SPECIAL-NAMES paragraph") is { } sym)
            locale = new LocaleRef(sym);
        int size = _d.IntegerOperands.IntegerOperandValue(lp.integerOperand(), $"{where} PICTURE … LOCALE SIZE") ?? IntegerOperandConstants.RecoveredIntegerOperand;
        return new LocaleEditSpec(locale, Math.Max(1, size), "");
    }

    /// <summary>Build the <see cref="EditingPhraseSpec"/> list for a PICTURE clause's EDITING phrases
    /// (ISO §2023:13.18.40.2 Format 1) — character-1 + DECODED literal text, handed to <see cref="PictureAnalyzer"/>
    /// for SR8–SR12 validation and render-rule construction. Null when the clause carries no EDITING phrase.
    /// <para>⛔ character-1 is the BARE word the printed general format writes. The quoted
    /// spelling still parses, so that it can be REFUSED BY NAME (COBOL2149)
    /// instead of as an ANTLR syntax error; which spelling was written also decides where literal-1 sits in the
    /// phrase's literal list, so the two are read in one place.</para></summary>
    internal List<EditingPhraseSpec>? BuildEditingSpecs(Core.PictureClauseContext? pic, string where)
    {
        var phrases = pic?.editingPhrase();
        if (phrases is null || phrases.Length == 0) return null;
        var list = new List<EditingPhraseSpec>(phrases.Length);
        foreach (var ph in phrases)
        {
            string char1;
            if (ph.cobolWord() is { } word)
                char1 = word.GetText();
            else
            {
                var quoted = ph.literal();
                char1 = quoted is null ? "" : CobolLiteral.Decode(quoted.GetText());
                Edition.Error(DiagnosticCatalog.PictureEditingChar1NotALiteral, $"{where}: the PICTURE EDITING "
                    + $"phrase's character-1 is written as a quoted literal ({WrittenSource.Of(quoted, "\"\"")}) "
                    + "— the general format writes it BARE, as a picture symbol: `EDITING character-1 { IS "
                    + "literal-1 | FOR … }` (ISO §2023:13.18.40.2 Format 1; §2023:13.18.40.3 SR8 types character-1 as a basic "
                    + $"letter, and SR9 types only literal-1/-2/-3 as literals). Write EDITING {char1.ToUpperInvariant()} instead");
            }
            if (ph.editingForPhrase() is { } forp)
            {
                // FOR (extended sign control): map the literals to NEGATIVE / POSITIVE by keyword position (either
                // order is legal — §2023:13.18.40.2 choice indicators). The keyword that appears first owns literal[0].
                var flits = forp.editingLiteral();
                var neg = forp.NEGATIVE();
                var pos = forp.POSITIVE();
                bool negFirst = neg is not null && (pos is null || neg.Symbol.TokenIndex < pos.Symbol.TokenIndex);
                EditLiteral? negLit, posLit;
                if (negFirst)
                {
                    negLit = DecodeEditLiteral(flits.Length > 0 ? flits[0] : null, where);
                    posLit = pos is not null && flits.Length > 1 ? DecodeEditLiteral(flits[1], where) : null;
                }
                else
                {
                    posLit = DecodeEditLiteral(flits.Length > 0 ? flits[0] : null, where);
                    negLit = neg is not null && flits.Length > 1 ? DecodeEditLiteral(flits[1], where) : null;
                }
                list.Add(new EditingPhraseSpec(char1, Simple: null, Neg: negLit, Pos: posLit, IsForForm: true));
            }
            else
            {
                // IS (simple insertion): literal-1 is the phrase's editingLiteral — a node of its own, never
                // counted out of a shared literal list alongside a (refused) quoted character-1.
                list.Add(new EditingPhraseSpec(char1, Simple: DecodeEditLiteral(ph.editingLiteral(), where),
                    Neg: null, Pos: null, IsForForm: false));
            }
        }
        return list;
    }

    /// <summary>Decode a PICTURE EDITING literal operand — literal-1, literal-2 or literal-3 of ISO §2023:13.18.40.2
    /// Format 1 — to its content AND the literal CLASS it was written in, which §2023:13.18.40.3 SR9's first sentence
    /// is a rule about ("… shall be national literals. Otherwise … shall be alphanumeric literals").
    /// Null when the operand is absent or is no literal at all (already reported).
    /// <para>⛔ THE OPERAND IS A LITERAL POSITION, so it goes through THE literal-position
    /// chokepoint the VALUE clause uses — <see cref="ValueOperandReader.RawValueOperandText"/> — never a second copy of its screen or
    /// its substitutions: a constant-name (§2023:13.10.3 SR2 admits it, §2023:13.10.4 GR1 substitutes its literal), a
    /// symbolic-character and ALL literal-1 arrive as the literal they stand for, a concatenation expression as
    /// its folded literal (§2023:8.8.3.3 GR3), and anything else is refused by name there. A KEYWORD figurative constant
    /// (§2023:8.3.3.6.3 SR1) is ONE character in this context (§2023:8.3.3.6.4 GR3b — the EDITING rules specify no length)
    /// whose class is the subject's (GR1), so it travels in both representations and the analyzer picks one. A
    /// numeric or boolean literal — or NULL, which has no character value — is carried as
    /// <see cref="EditLiteralClass.NotAlphanumericOrNational"/> for SR9 to refuse. The narrow
    /// <c>literal</c> rule would refuse a constant-name at PARSE time, and the figuratives and concatenations it did
    /// admit would reach the edited item as their SOURCE TEXT (<c>EDITING T IS SPACE</c> would insert "SPACE").</para></summary>
    private EditLiteral? DecodeEditLiteral(Core.EditingLiteralContext? lit, string where)
    {
        if (lit?.valueClauseOperand() is not { } op) return null;
        if (op.nonNumericLiteral()?.figurativeConstant() is { } fig && fig.allLiteral() is null && fig.cobolWord() is null)
            return ConcatFolder.FigurativeChar(fig, PicCategory.Alphanumeric, _d.LiteralEnv) is { } alnum
                ? new EditLiteral(alnum.ToString(), EditLiteralClass.Figurative,
                    ConcatFolder.FigurativeChar(fig, PicCategory.National, _d.LiteralEnv)?.ToString())
                : new EditLiteral(fig.GetText(), EditLiteralClass.NotAlphanumericOrNational);
        if (_d.ValueOperands.RawValueOperandText(op, where, LiteralPosition.Editing) is not { } raw) return null;
        string written = CobolLiteral.AllLiteralRaw(raw) ?? raw;   // ALL literal-1 / symbolic-character: literal-1 (GR3c)
        return CobolLiteral.ClassOf(written) switch
        {
            LiteralClass.Alphanumeric => new EditLiteral(CobolLiteral.Decode(written), EditLiteralClass.Alphanumeric),
            LiteralClass.National => new EditLiteral(CobolLiteral.Decode(written), EditLiteralClass.National),
            _ => new EditLiteral(raw, EditLiteralClass.NotAlphanumericOrNational),
        };
    }
}
