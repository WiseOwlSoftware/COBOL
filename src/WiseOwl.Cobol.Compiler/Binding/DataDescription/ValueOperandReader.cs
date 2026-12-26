// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The one reader of an operand that stands where a general format writes a literal: whether it is one, the raw text it folds to, and the
/// report of one that is none. The VALUE clause, the PICTURE clause's EDITING phrase and the SUPPRESS WHEN phrase write such operands
/// (<see cref="LiteralPosition"/>).
/// </summary>
internal sealed class ValueOperandReader(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>The RAW single-literal text of a VALUE operand — the data path's currency (decoded at emit
    /// time): a §2023:8.8.3 concatenation expression folds to its equivalent literal's raw text (§2023:8.8.3.3 GR3); a
    /// constant-name substitutes its literal's raw text (§2023:13.10.3 SR2 / §2023:13.10.4 GR1 — a VALUE operand is a
    /// literal position); any other operand keeps its source text, numeric literals normalized to dot-decimal
    /// (ISO §2023:12.3.7.4 GR14a).
    /// <para>NULL when the operand is NOT a literal position at all (<see cref="IsLiteralValueOperand"/> said
    /// so and <see cref="ReportNonLiteralValueOperand"/> has reported it) — the caller stores no value, so the
    /// unreadable operand never reaches the emitter. A last arm of an
    /// unconditional <c>op.GetText()</c> would promote an UNDEFINED WORD to an alphanumeric literal of its
    /// own spelling (a silent wrong answer on an alphanumeric subject) or hand the C# backend an identifier
    /// that does not exist (CS0103, exit 70, on a numeric one).</para></summary>
    internal string? RawValueOperandText(Core.ValueClauseOperandContext op, string where,
        LiteralPosition? position = null)
    {
        // THE literal-position screen (§2023:13.18.63.2 — every format writes literal-n), asked BEFORE any folding so
        // a rejected operand draws exactly one diagnostic and the ConcatFolder is never entered for it.
        if (!IsLiteralValueOperand(op)) { ReportNonLiteralValueOperand(op, where, position); return null; }
        string text = op.nonNumericLiteral()?.concatenationExpression() is { } ce
            ? ConcatFolder.Fold(ce, Edition, _d.LiteralEnv).RawText
            // ALL literal-1 (§2023:8.3.3.6.3 SR2): `ALL` + literal-1 folded by the ONE Format 6
            // reader (a quoted literal, a concatenation expression, or a constant-name) and re-quoted, so the
            // raw-text ALL reader (CobolLiteral.AllLiteralRaw) sees ONE literal of the right class.
            : op.nonNumericLiteral()?.figurativeConstant() is { } allFig
              && ConcatFolder.FoldAllLiteral(allFig, _d.LiteralEnv, Edition) is { } literal1
            ? "ALL" + literal1.RawText
            // [ALL] symbolic-character-1 (§2023:8.3.3.6.2 Format 7; §2023:12.3.7.4 GR11): the figurative's ONE
            // character as an ALL literal of its class — GR2's fill in a VALUE association, exactly like ALL "c".
            : op.nonNumericLiteral()?.figurativeConstant()?.cobolWord() is { } symAll && SymbolicRaw(symAll) is { } rawAll
            ? rawAll
            // A constant-name substitutes its literal AS WRITTEN and that literal then takes the path the written
            // literal takes (§2023:13.10.4 GR1 "as if literal-1 … were written"): `VALUE K` where
            // `K CONSTANT AS 1,5` under DECIMAL-POINT IS COMMA normalizes exactly as `VALUE 1,5` does. Asked BEFORE
            // the symbolic-character, as every other literal-position reader asks it (ConcatFolder.FoldTerm,
            // LiteralOperandBinder.LiteralAliasOf): a symbolic-character a CONTAINING element declares yields to the
            // element's own constant-name of the spelling (§2023:8.4.6.1), and its resolution records
            // a §2023:8.3.2.2 use. In one element the two cannot coexist (COBOL2692), so the order decides nothing there.
            : ConstantValueRawText(op) is { } constantRaw ? _d.SpecialNames.NormalizeIfNumericLiteral(constantRaw)
            : SymbolicValueRawText(op) is { } rawBare ? rawBare
            : _d.SpecialNames.NormalizeIfNumericLiteral(op.GetText());
        _d.Demand.ReadValueOperand(op, text);
        return text;
    }

    /// <summary>THE literal-position predicate for a VALUE operand, PURE — no folding, no
    /// diagnostics, so a caller may ask about an operand it will not read.
    /// <para>Every format of the VALUE clause writes <i>literal-n</i> in every operand position (ISO
    /// §2023:13.18.63.2, verified against the printed general-format figures: Format 1 <c>literal-1</c>, Format 2
    /// <c>{literal-1}…</c>, Format 3 <c>literal-2 [THROUGH literal-3]</c>, Format 4 <c>{literal-1}…</c>,
    /// Format 5 <c>literal-5 [THROUGH literal-6]</c> — no format admits an identifier, a data-name or an
    /// expression). The spellings a literal position accepts are therefore exactly: a literal; a figurative
    /// constant (§2023:8.3.3.6.3 SR1 — "A figurative constant may be used whenever 'literal' appears in a format");
    /// the ALL symbolic-character-1 figurative, whose word §2023:8.3.3.6.3 SR4 requires to be a SYMBOLIC CHARACTERS
    /// name; a bare symbolic-character; and a constant-name (§2023:13.10.3 SR2 — "constant-name-1 may be used
    /// anywhere that a format specifies a literal"). Anything else is a word — or a shape — that names no
    /// literal.</para>
    /// <para>The <c>valueClauseOperand : unaryExpression | nonNumericLiteral</c> grammar is a deliberate
    /// superset (a constant-name and a symbolic-character are spelled as ordinary words, and only the symbol
    /// tables tell them from a data-name), so this is a BIND rule, never a grammar screen.</para></summary>
    internal bool IsLiteralValueOperand(Core.ValueClauseOperandContext op)
    {
        if (op.nonNumericLiteral() is { } nn)
            // ALL cobolWord is the ONE word-bearing figurative alternative: Format 7 (§2023:8.3.3.6.2), whose word SR4
            // requires to be declared in SYMBOLIC CHARACTERS, or Format 6 over a constant-name literal-1 (§2023:13.10.3
            // SR2). Every other alternative — a quotedLiteral, a concatenation
            // expression, ALL literal-1, and the keyword figuratives ZERO / SPACE / HIGH-VALUE / LOW-VALUE / QUOTE —
            // is a literal by shape. The predefined NULL is NOT: it is an identifier (§2023:8.4.3.1.2 Format 8), and
            // §2023:8.4.3.10.3 SR1 names no VALUE clause among the places it may be written: counting it a literal here would store LOW-VALUE for `PIC X VALUE NULL`.
            return nn.predefinedNull() is null
                && (nn.figurativeConstant()?.cobolWord()?.GetText() is not { } symWord
                || _d.SpecialNames.NamesSymbolic(symWord) || Symbols.Identify(nn.figurativeConstant().cobolWord(), NameClasses.Constant, report: false) is not null);
        // §2023:8.3.3.3.2 SR2 makes a written sign part of the numeric literal — ONE sign, as its leftmost
        // character — so `VALUE -9999` is literal-1, while `--5`, `+-5` and `- 5` are no literal at all (stripping ANY number of signs would let `VALUE --5` reach the C# backend as a
        // decrement operator, CS1059). THE ONE §2023:8.3.3.3.2 reading, SoleOperand.NumericLiteral, decides it. The
        // figurative ZERO is a literal only UNSIGNED: a sign belongs to a numeric literal, never to a figurative.
        var u = op.unaryExpression();
        if (WiseOwl.Cobol.Frontend.Expressions.SoleOperand.NumericLiteral(u) is not null
            || u?.addOp() is null && u?.primaryExpression()?.ZERO_ARITH() is not null) return true;
        // A word: the only names a literal position admits are a constant-name (§2023:13.10.3 SR2) and a
        // symbolic-character (§2023:8.3.3.6.2 Format 7). ⛔ The lookup takes the operand through
        // BareValueOperandWord — the SAME accessor the two substituting readers use — so the predicate and the
        // readers cannot diverge. That is load-bearing for the SIGNED shape: rule 2's sign belongs to a NUMERIC
        // LITERAL, so `VALUE -K` (K a constant-name) is a sign applied to a NAME and is no literal at all; a
        // sign-stripping lookup here would have called it a literal while ConstantValueRawText, which does not
        // strip, still falls through — re-opening the very sink the screen closes, on `-K` instead of `K`.
        return BareValueOperandWord(op) is { } dref
            && (_d.Constants.ConstantOf(dref) is not null || _d.SpecialNames.NamesSymbolic(dref));
    }

    /// <summary>The BARE (unqualified, unsubscripted, UNSIGNED) word reference a VALUE operand reduces to, or
    /// null — the ONE accessor for "which word does this operand name", shared by
    /// <see cref="IsLiteralValueOperand"/>, <see cref="ReportNonLiteralValueOperand"/>,
    /// <see cref="SymbolicValueRawText"/> and <c>ConstantValueRawText</c> (one sole-child walk, not one per reader). Any operator or suffix on the way down makes the operand a
    /// non-constant, non-symbolic shape, which is exactly what a null says.
    /// <para>An operand whose trailing <c>IN alphabet-name-1</c> the parser took as a qualifier answers with the
    /// reference WITHOUT that suffix (<see cref="_alphabetPeeledOperands"/>), so every reader sees
    /// the word the symbol decided.</para></summary>
    internal Core.DataReferenceContext? BareValueOperandWord(Core.ValueClauseOperandContext op) =>
        _alphabetPeeledOperands.TryGetValue(op, out var peeled) ? peeled : WrittenValueOperandWord(op);

    /// <summary>The sole-child walk <see cref="BareValueOperandWord"/> answers with when no phrase was peeled.</summary>
    private static Core.DataReferenceContext? WrittenValueOperandWord(Core.ValueClauseOperandContext op)
    {
        Antlr4.Runtime.Tree.IParseTree? n = op.unaryExpression();
        while (n is not null and not Core.DataReferenceContext)
            n = n.ChildCount == 1 ? n.GetChild(0) : null;
        return n as Core.DataReferenceContext;
    }

    /// <summary>VALUE operands whose written reference ended in the <c>IN alphabet-name-1</c> phrase that the
    /// greedy qualification loop claimed (<c>VALUE "M" THRU K IN AL</c>, K a constant-name) → the reference with
    /// that suffix cut off (<see cref="ReferenceResolver.WithoutTrailingSuffix"/>). Filled only by
    /// <see cref="RangeAlphabetPhraseOf"/>.</summary>
    private readonly Dictionary<Core.ValueClauseOperandContext, Core.DataReferenceContext> _alphabetPeeledOperands = [];

    /// <summary>The VALUE operands this binder has already diagnosed — one report per source operand even when
    /// two callers read the same node (<see cref="ValueClauseReader.ExtractValue"/> screens a THRU range or a glued literal list
    /// that <see cref="RawValueOperandText"/> may also visit). The <see cref="ReferenceReports"/>
    /// shape.</summary>
    private readonly HashSet<Core.ValueClauseOperandContext> _valueOperandDiagnosed = [];

    /// <summary>THE <c>[ IN alphabet-name-1 ]</c> phrase of a condition-name VALUE clause (ISO §2023:13.18.63.2 formats
    /// 3 and 5), as (the alphabet-name written, the operand node that spelled it) — or (null, null) when the clause
    /// has none. The operand is non-null only for the IN-OMITTED spelling, which the caller must then skip as a
    /// literal.
    /// <para>⛔ <c>IN</c> IS AN OPTIONAL WORD. Neither format underlines it (PDF p546 / folio 516), so §2023:5.2.3
    /// makes <c>88 MID VALUE "A" THRU "Z" AL</c> conforming. The grammar cannot see that spelling: §2023:13.10.3 SR2
    /// lets a constant-name stand wherever a format writes a literal, so a bare trailing word is by POSITION one
    /// more literal-2, and the operand loop takes it. The SYMBOL decides it — ISO §2023:8.3.2.2 ("a given
    /// user-defined word may be used as only one type of user-defined word"; its exceptions pair constant-names
    /// with data-names, never with alphabet-names), so a LAST operand that is a bare word naming a declared
    /// alphabet IS the phrase, and any other word keeps its literal-position reading (and its COBOL1639 when
    /// it names nothing). The EVALUATE range-expression prints the same phrase, and there the grammar CAN decide
    /// it by position (<c>valueRange</c>); <c>TrailingInPhraseDriftTests</c> pins the two together.</para>
    /// <para>A lone operand is never peeled: the clause needs a literal-2 before the phrase.</para>
    /// <para>⛔ AND THE IN SPELLING HAS THE SAME AMBIGUITY THE EVALUATE ARM HAS: over a
    /// constant-name operand — <c>VALUE "M" THRU K IN AL</c> — the greedy qualification loop takes <c>IN AL</c> as
    /// a qualifier of K, and the clause's own <c>IN</c> is never parsed. A trailing <c>IN word</c> suffix naming a
    /// declared alphabet is the phrase by the same §2023:8.3.2.2 argument; the operand is registered in
    /// <see cref="_alphabetPeeledOperands"/> so every literal-position reader sees K alone.</para></summary>
    internal (Antlr4.Runtime.ParserRuleContext? Word, Core.ValueClauseOperandContext? Operand) RangeAlphabetPhraseOf(Core.ValueClauseContext value)
    {
        if (value.IN() is not null) return (value.cobolWord(), null);
        var items = value.valueItem();
        if (items.Length == 0) return (null, null);
        var ops = items[^1].valueClauseOperand();
        var last = items[^1].valueClauseRange() is { } range ? range.valueClauseOperand(1) : ops.LastOrDefault();
        if (last is null || WrittenValueOperandWord(last) is not { } dref) return (null, null);
        // The IN spelling, claimed as a qualifier.
        if (dref.dataReferenceSuffix() is { Length: > 0 } suffixes)
        {
            if (suffixes[^1].qualification() is { } q && q.IN() is not null && q.ChildCount == 2
                && q.cobolWord().GetText() is var qualWord && _d.SpecialNames.IsAlphabetName(qualWord))
            {
                _alphabetPeeledOperands[last] = ReferenceResolver.WithoutTrailingSuffix(dref);
                return (q.cobolWord(), null);
            }
            return (null, null);
        }
        // The IN-omitted spelling: a bare last operand, after at least one literal-2.
        if (items[^1].valueClauseRange() is not null || (items.Length == 1 && ops.Length == 1)) return (null, null);
        // The §2023:8.3.2.2 argument holds within ONE source element: a contained program or a method also sees its
        // container's alphabet-names, and "a source element's reference to such a name, even when it is a
        // different type of user-defined word, is to the item which that source element describes" (§2023:8.4.6.1),
        // so the element's own constant-name of the spelling keeps its literal-2 reading.
        return WrittenSource.Of(dref) is var word && _d.SpecialNames.IsAlphabetName(word) && _d.Constants.ConstantOf(dref) is null
            ? (dref, last) : (null, null);
    }

    /// <summary>THE report for a VALUE operand that occupies a literal position and is not a literal —
    /// the data-division arm of the R30 "a word that names nothing" chokepoint, which
    /// <c>ReferenceResolver.Resolve</c> closes for the PROCEDURE DIVISION and which the VALUE clause never
    /// entered because it resolves its own operands.
    /// <list type="bullet">
    /// <item>A BARE word (including the <c>ALL symbolic-character-1</c> figurative) draws
    /// <c>COBOL1639</c>: the position admits a constant-name or a symbolic-character, and the word is
    /// neither, so "a statement shall contain a reference that uniquely identifies that resource" (ISO
    /// §2023:8.4.2.1) is violated.</item>
    /// <item>Any other non-literal shape — a qualified / subscripted / reference-modified reference, a
    /// function-identifier, a parenthesized arithmetic expression — draws <c>COBOL1902</c>: nothing is
    /// undefined, the general format simply writes literal-n (ISO §2023:13.18.63.2).</item>
    /// </list>
    /// §2023:4.2.2 is the obligation to indicate both ("An implementation shall provide a warning mechanism …
    /// to indicate violations of the general formats and the explicit syntax rules of standard COBOL").</summary>
    internal void ReportNonLiteralValueOperand(Core.ValueClauseOperandContext op, string where,
        LiteralPosition? position = null)
    {
        if (!_valueOperandDiagnosed.Add(op)) return;
        position ??= LiteralPosition.Value;
        using var _ = Edition.At(op);
        if (op.nonNumericLiteral()?.predefinedNull() is not null)
        {
            PredefinedNullRule.Report(Edition, $"{position.Operand} of {where}, where {position.Format(Edition.Edition)},");
            return;
        }
        if (op.nonNumericLiteral()?.figurativeConstant()?.cobolWord() is { } symWord)
        {
            string noSymbol = "names no symbolic character and no constant-name — symbolic-character-1 shall be specified in the SYMBOLIC CHARACTERS clause of the "
                + "SPECIAL-NAMES paragraph (";
            const string orConstant = "), and the only other word ALL may precede is a constant-name standing for literal-1 (";
            Edition.Error(DiagnosticCatalog.UndefinedReference, $"{where}: {position.Operand} 'ALL {symWord.GetText()}' " + Edition.Edition.Cite(
                    "names no symbolic-character of the SYMBOLIC CHARACTERS clause of the SPECIAL-NAMES paragraph, the one word ALL may precede (§1985:IV.4.2.2.2.3 GR7",
                    noSymbol + "ISO §2023:8.3.3.6.3 SR4" + orConstant + "§2023:13.10.3 SR2",
                    y2002: noSymbol + "ISO §2002:8.3.1.2.5.2 SR4" + orConstant + "§2002:13.9.2 SR2",
                    y2014: noSymbol + "ISO §2014:8.3.1.2.5.2 SR4" + orConstant + "§2014:13.10.2 SR2")
                + $"), so the operand identifies no resource ({EditionInfo.Designated(Edition.Edition.Citation())}).");
            return;
        }
        // Signs in front of a numeric literal that do not make ONE literal (`--5`, `+-5`, `- 5`, a sign at the end
        // of a line and its digits on the next): §2023:8.3.3.3.2 SR2 is the rule broken, so it is the rule named
        // — the same code LiteralScreen reports for a separated sign in every other literal slot.
        if (op.unaryExpression() is { } signedShape
            && WiseOwl.Cobol.Frontend.Expressions.ArithmeticFormationRules.SignedLiteralViolation(signedShape) is { } why)
        {
            Edition.Error(DiagnosticCatalog.SignedLiteralSignNotAdjacent, $"{where}: {position.Operand} "
                + $"'{WrittenSource.Of(op)}' is not a literal — {why}: "
                + WiseOwl.Cobol.Frontend.Expressions.ArithmeticFormationRules.SignRuleQuote(Edition.Edition)
                + $"; and {position.Format(Edition.Edition)}, which admits no arithmetic expression.");
            return;
        }
        // The BARE-word arm only (the SAME accessor the predicate used): a SIGNED or suffixed operand is not a
        // word in a literal position at all — §2023:8.3.3.3.2 SR2's sign belongs to a numeric literal — so it
        // falls to the general-format verdict below, which quotes the operand as written.
        if (BareValueOperandWord(op) is { } dref && dref.dataReferenceSuffix().Length == 0
            && dref.cobolWord()?.GetText() is { } word)
        {
            // A constant entry refused where it is written declares no constant: the operand is that refusal's cascade.
            if (Symbols.Constants.IsRefusedConstantName(word) && Edition.NoteCauseReportedAtEntry(Symbols.Constants.DeclaredEntriesOf(word))) return;
            // A POSITIVE hint only: ByName carries the data items bound SO FAR, so its silence is not evidence
            // that the name is undeclared (a later sibling is not registered yet) — the verdict above never
            // depends on it (feedback_verdict_evidence_invariant).
            string hint = Symbols.DataNames.HasBoundDataName(word)
                ? $" ('{word}' is declared as a data item; a data item is not a literal.)" : "";
            Edition.Error(DiagnosticCatalog.UndefinedReference, $"{where}: {position.Operand} '{word}' is not a "
                + $"literal — {position.Format(Edition.Edition)}, and the only " + Edition.Edition.Cite(
                    $"word a literal position admits is a symbolic-character (§1985:IV.4.2.2.2.3 GR7). '{word}' is not one",
                    $"words a literal position admits are a constant-name (ISO §2023:13.10.3 SR2) and a symbolic-character (ISO §2023:8.3.3.6.2 Format 7). '{word}' is neither",
                    y2002: $"words a literal position admits are a constant-name (ISO §2002:13.9.2 SR2) and a symbolic-character (ISO §2002:8.3.1.2.5.1 Format 7). '{word}' is neither",
                    y2014: $"words a literal position admits are a constant-name (ISO §2014:13.10.2 SR2) and a symbolic-character (ISO §2014:8.3.1.2.5.1 Format 7). '{word}' is neither")
                + ", so the operand "
                + $"identifies no resource ({Edition.Edition.Quoted()}). Check the spelling{Edition.Edition.Choose("", ", or define the constant")}.{hint}");
            return;
        }
        Edition.Error(DiagnosticCatalog.ValueOperandNotALiteral, $"{where}: {position.Operand} "
            + $"'{WrittenSource.Of(op)}' is not a literal — {position.Format(Edition.Edition)}. " + Edition.Edition.Cite(
                "A figurative constant, the symbolic-characters among them (§1985:IV.4.2.2.2.3: \"A figurative constant may be used "
                    + "whenever 'literal' appears in a format\"), stands where a literal stands, written ",
                "A figurative constant (ISO §2023:8.3.3.6.3 SR1), a constant-name (ISO " + Edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2") + ") "
                    + "and a symbolic-character (ISO §2023:8.3.3.6.2 Format 7) stand where a literal stands, each written ",
                y2002: "A figurative constant (ISO §2002:8.3.1.2.5.2 SR1), a constant-name (ISO §2002:13.9.2 SR2) "
                    + "and a symbolic-character (ISO §2002:8.3.1.2.5.1 Format 7) stand where a literal stands, each written ",
                y2014: "A figurative constant (ISO §2014:8.3.1.2.5.2 SR1), a constant-name (ISO §2014:13.10.2 SR2) "
                    + "and a symbolic-character (ISO §2014:8.3.1.2.5.1 Format 7) stand where a literal stands, each written ")
            + "as a BARE word; an arithmetic expression, a function-identifier and a qualified, subscripted or "
            + "reference-modified reference do not.");
    }

    /// <summary>The RAW literal text a VALUE-clause constant-name operand substitutes (§2023:13.10.3 SR2 — a VALUE
    /// operand is a literal position; §2023:13.10.4 GR1 — "as if [the] literal were written"), or null when the
    /// operand is not a bare constant-name reference. The raw-text form feeds the existing VALUE data path
    /// (ValidateValueCategory → FieldEmitter → ValueInitializer), which stores raw literal text and decodes at
    /// emit time — the ConcatFolder RawText precedent.</summary>
    private string? ConstantValueRawText(Core.ValueClauseOperandContext op) =>
        // A word operand parses through the unaryExpression spine to a bare dataReference —
        // BareValueOperandWord is the ONE walk (any operator or suffix makes the operand a
        // non-constant shape, and returns null); it is the SAME accessor IsLiteralValueOperand's word arm
        // consults, so the screen and this substitution cannot disagree.
        BareValueOperandWord(op) is { } dref ? _d.Constants.ConstantOf(dref)?.RawText : null;

    /// <summary>The raw <c>ALL"c"</c> text a symbolic-character VALUE operand substitutes (bare-word form), or
    /// null when the operand names no symbolic character (the <see cref="ConstantValueRawText"/> shape).</summary>
    private string? SymbolicValueRawText(Core.ValueClauseOperandContext op) =>
        BareValueOperandWord(op) is { } dref ? SymbolicRaw(dref) : null;

    /// <summary>The raw ALL-literal text of the symbolic character named <paramref name="word"/>, or null: the
    /// class-prefixed re-quoted one-character literal (embedded delimiters doubled per §2023:8.3.3.2.3 SR3). A
    /// resolution of the written word, recorded as a use (§2023:8.3.2.2).</summary>
    private string? SymbolicRaw(Antlr4.Runtime.ParserRuleContext word) =>
        _d.SpecialNames.SymbolicOf(word) is not { } sym ? null
        : "ALL" + (sym.National ? "N" : "") + "\"" + sym.Value.Replace("\"", "\"\"") + "\"";
}
