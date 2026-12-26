// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>The literal operands (ISO §2023:8.3.3): the numeric, alphanumeric, national and boolean literal, the figurative constant, the
/// concatenation and the predefined NULL, and the word that is written where a literal may stand: a constant-name (§2023:13.10.3 SR2) or a
/// symbolic-character.</summary>
internal sealed class LiteralOperandBinder(BinderContext ctx)
{
    // ── Operands & expressions ─────────────────────────────────────────────────────────────────────────────

    /// <summary>⛔ THE ONE <c>nonNumericLiteral</c> → <see cref="BoundOperand"/> MAPPING (ISO §2023:8.3.3). Returns
    /// <see langword="null"/> when the node is absent or is not a non-numeric literal, so each caller supplies its
    /// own fallback — a numeric literal for <see cref="LiteralOperand"/>, a named error for an intrinsic argument,
    /// the expression path for a comparison operand.
    /// <para>
    /// ⛔ WHY THIS IS EXTRACTED. This chain existed in THREE hand-maintained copies — here, in
    /// <c>IntrinsicArgumentBinder.NonNumericOperand</c>, and inline in <c>ConditionBinder</c>'s comparison-operand binder —
    /// and that duplication IS the defect DA3 reported. A hexadecimal-alphanumeric literal was simply MISSING from
    /// one copy, so <c>IF G = X"6162"</c> (conforming source) staged loud as a "comparison operand" at run time
    /// while the same literal worked in a MOVE. Three copies of one dispatch guarantee that the next literal form
    /// added will be wired into two of them; one copy makes the next form a one-line change.
    /// </para></summary>
    public BoundOperand? NonNumericLiteralOperand(Core.NonNumericLiteralContext? nn)
    {
        if (nn is null) return null;
        using var _ = ctx.Edition.At(nn);   // a refusal of this literal stands at the literal
        // A concatenation expression folds to its equivalent single literal at COMPILE time (ISO §2023:8.8.3.3
        // GR3 — "equivalent to a literal of the same class and value"): no BoundConcat node, no emitter leg;
        // the folded value rides the same operand shapes the plain literals produce (P10 Step 14).
        if (nn.concatenationExpression() is { } ce) return ConcatOperand(ce);
        if (nn.figurativeConstant() is { } fig) return FigurativeOperand(fig);
        // ⛔ DA3 — X"…" is an ALPHANUMERIC literal, not a separate species: §2023:8.3.3.2 Format 2 IS the
        // hexadecimal-alphanumeric FORMAT of the alphanumeric literal, and §2023:8.3.3.2.1 makes every format of it "of
        // the class and category alphanumeric" (both cite.py-verified). So it belongs wherever an alphanumeric
        // literal belongs — a relation condition (§2023:8.8.4.2.1 constrains only that not BOTH operands be
        // literals, so a literal on one side is admitted; there is no "§8.8.4.1.1" in the standard
        // (cite.py --check); the both-literals half is
        // RelationConditionRules.CheckRelationHasNonLiteralOperand's), MOVE, STRING, an
        // intrinsic argument. CobolLiteral.DecodeHex is the ONE hex codec (landed by DA1 for the §2023:12.3.7 ALPHABET
        // path); the one QuotedLiteral reader decodes through it.
        // National N"…" (§2023:8.3.3.5) / boolean B"…" (§2023:8.3.3.4) literals — LIVE (Phase 4a): the introduction
        // gate rides every occurrence (0900 below 2002); the length rule (COBOL0814) is LiteralScreen's, for
        // every class and position. The lexer already restricts a BOOLLIT's content to [01]+ (CobolLexer.g4).
        if (QuotedLiteral.In(nn) is { } literal) return QuotedLiteralOperand(literal, ctx.Edition);
        if (nn.predefinedNull() is { } pn) return RefusePredefinedNull(pn);
        return null;
    }

    /// <summary>The operand a non-numeric literal reads as WITHOUT reporting anything: the diagnostic-free twin of
    /// <see cref="NonNumericLiteralOperand"/> for a reader that only needs the value of an alphanumeric or national literal -- the
    /// callee name of a statement-funnel question that is not the literal's reporting site. A concatenation expression is the pure fold
    /// (<see cref="ConcatFolder.Peek"/>), and a figurative constant is the operand it always is; a boolean literal and NULL are null,
    /// which is what they are to such a reader (neither names a program).</summary>
    internal BoundOperand? PeekNonNumericLiteralOperand(Core.NonNumericLiteralContext? nn)
    {
        if (nn is null) return null;
        if (nn.concatenationExpression() is { } ce)
        {
            return ConcatFolder.StringLiteral(ConcatFolder.Peek(ce, ctx.Data.LiteralEnv), ctx.Edition);
        }
        if (nn.figurativeConstant() is { } fig) return FigurativeOperand(fig, report: null);
        return QuotedLiteral.In(nn) is { Class: not LiteralClass.Boolean } literal ? QuotedLiteralOperand(literal, ctx.Edition) : null;
    }

    /// <summary>A <c>literal</c> node as an operand: the non-numeric forms through the ONE
    /// <see cref="NonNumericLiteralOperand"/> mapping, else a numeric literal (its digit capacity is asked by
    /// LiteralScreen, ISO §2023:8.3.3.3.2).</summary>
    public BoundOperand LiteralOperand(Core.LiteralContext lit)
    {
        using var _ = ctx.Edition.At(lit);   // the exponent-range screen stands at the literal
        return (NonNumericLiteralOperand(lit.nonNumericLiteral())
            ?? NumericLiteralOperand(lit.GetText())).PlacedAt(lit);
    }

    /// <summary>⛔ THE ONE PRODUCER OF A NUMERIC LITERAL OPERAND THE PROGRAM WROTE (a literal, or the constant-name that
    /// substitutes one): the value is <see cref="CheckLiteral"/>'s canonical dot-decimal text, and the literal keeps
    /// the program's decimal separator for its character image. ISO §2023:14.9.11.4 GR1 leaves the conversion of a literal
    /// to the device to the implementor, and §2023:12.3.7.4 GR14a makes the comma the character "written in numeric
    /// literals to represent the decimal separator", so `DISPLAY 1,5` under DECIMAL-POINT IS COMMA shows `1,5`
    /// (DOC-A.1-56: the value is kept apart from the decimal separator its character image is written with).</summary>
    public BoundNumericLiteral NumericLiteralOperand(string asWritten) =>
        new(CheckLiteral(asWritten)) { DecimalSeparator = ctx.Data.State.Configuration.DecimalSeparator };

    /// <summary>The arithmetic-expression-tier twin of <see cref="NumericLiteralOperand"/>: the same literal, the same
    /// separator, as a <see cref="BoundNumLiteral"/> (it reaches a character image through
    /// <c>IntrinsicBinder.OperandOf</c>, e.g. a numeric literal argument of a function).</summary>
    internal BoundNumLiteral NumericLiteralExpr(string asWritten) =>
        new(CheckLiteral(asWritten)) { DecimalSeparator = ctx.Data.State.Configuration.DecimalSeparator };

    /// <summary>⛔ THE ONE PRODUCER OF <see cref="BoundPredefinedNull"/> — the operand slot of a §2023:8.4.3.10.3 SR1
    /// context, which the predefined NULL may occupy: "it may be used only as a sending operand in an INITIALIZE or
    /// a SET statement; as an argument in a program-prototype format CALL statement, a function-prototype format
    /// function activation, or a method invocation; or in a pointer-or-object-reference relation condition" (SR1
    /// a; SR1 b's message-tag relation condition is the same relation slot). Every other slot binds through
    /// <see cref="NonNumericLiteralOperand"/>, which REFUSES NULL (COBOL2576) — so a slot nobody thought about is
    /// refused by construction instead of running NULL as LOW-VALUE.
    /// <para>Admission is not acceptance: each caller still decides NULL against its other operand or formal —
    /// the relation checkpoint's §2023:8.8.4.2.3 SR5 band (COBOL0869), the §2023:14.8.2 argument conformance
    /// (<c>ParameterConformance</c>), INITIALIZE's §2023:14.9.20.3 SR4 category agreement. A new caller
    /// must be an SR1 context.</para>
    /// <para>⛔ An SR1 context admits the predefined NULL only at an edition that HAS it: where §2023:8.9
    /// leaves NULL free (COBOL-85) the token names no declared item, and it is refused as every other slot refuses it
    /// there (<see cref="PredefinedNullRule.Report"/>'s undefined-reference arm).</para></summary>
    public BoundOperand? NullAdmittingOperand(Core.NonNumericLiteralContext? nn) =>
        nn?.predefinedNull() is { } pn
            ? UnreservedKeywordReference.IsFreeAt("NULL", ctx.Edition) ? RefusePredefinedNull(pn) : BoundPredefinedNull.Instance.PlacedAt(pn)
            : NonNumericLiteralOperand(nn)?.PlacedAt(nn);

    /// <summary>The <c>literal</c>-node twin of <see cref="NullAdmittingOperand(Core.NonNumericLiteralContext?)"/>
    /// — the same §2023:8.4.3.10.3 SR1 admission, else <see cref="LiteralOperand"/>'s mapping.</summary>
    public BoundOperand NullAdmittingOperand(Core.LiteralContext lit) =>
        NullAdmittingOperand(lit.nonNumericLiteral()) ?? NumericLiteralOperand(lit.GetText()).PlacedAt(lit);

    /// <summary>The §2023:8.4.3.10.3 SR1 refusal — the ONE diagnostic for NULL written in a slot the rule does not list.
    /// It replaced the per-statement NULL arms (the STOP/GOBACK status, DISPLAY, MOVE screens),
    /// each of which re-stated the rule for its own verb while every verb without an arm ran NULL as LOW-VALUE. The
    /// text is <see cref="PredefinedNullRule"/>'s, shared with the positions outside the operand model.</summary>
    internal BoundOperandError RefusePredefinedNull(Core.PredefinedNullContext pn)
    {
        using var _ = ctx.Edition.At(pn);
        PredefinedNullRule.Report(ctx.Edition, "this operand position");
        return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"NULL at line {pn.Start.Line}");
    }

    /// <summary>Bind a §2023:8.8.3 concatenation expression as a literal operand: fold to the equivalent single
    /// literal (§2023:8.8.3.3 GR2/GR3 — the ONE ConcatFolder chokepoint enforces the §2023:8.8.3.2 SRs) and produce the
    /// SAME bound shape the equivalent plain literal would have produced ("may be used anywhere a literal of
    /// that class may be used"). The introduction gate (concat-operator-2002 → 0900 below 2002) rides the
    /// VersionConformancePass parse arm on recognition, not this bind path.</summary>
    public BoundStringLiteral ConcatOperand(Core.ConcatenationExpressionContext ce)
    {
        return ConcatFolder.StringLiteral(ConcatFolder.Fold(ce, ctx.Edition, ctx.Data.LiteralEnv), ctx.Edition);
    }

    /// <summary>Bind a quoted literal (<see cref="QuotedLiteral"/>): its decoded value in its class's category
    /// (§2023:8.3.3.2.1, §2023:8.3.3.4.1, §2023:8.3.3.5.1). An <c>N"…"</c> national literal (ISO §2023:8.3.3.5): the content repertoire is the FULL national
    /// character set — one UTF-16 char per position (D-N1, §2023:8.1.2 NOTE 2) — including characters above U+00FF: the
    /// alphanumeric↔national correspondence (Annex A.1 item 33 — the TOTAL UTF-16 identity, both directions)
    /// is live through FUNCTION DISPLAY-OF / NATIONAL-OF (§2023:15.26/§2023:15.66), so the former staged-loud Latin-1-only
    /// guard is lifted (P10 national wave). The §2023:8.3.3.5.3 SR1 length and SR5 grouping rules are the literal's
    /// own and LiteralScreen asks them of every literal token — never a binder funnel. A <c>B"…"</c> boolean
    /// literal (ISO §2023:8.3.3.4): SR2 ('0'/'1' only) is lexer-enforced, and the §2023:8.3.3.4.3 SR1 length rule is
    /// LiteralScreen's.</summary>
    public static BoundStringLiteral QuotedLiteralOperand(QuotedLiteral literal, EditionContext edition) =>
        // NationalLiteral2002 / BooleanLiteral2002 (the N"…" / B"…" literal introductions) are the literal token's format
        // gate, position-blind (LiteralScreen.GateFormat).
        ConcatFolder.StringLiteral(ConcatFolder.Folded.Of(literal), edition);

    /// <summary>Bind a figurative constant to a bound operand. <c>ALL "literal"</c> / <c>ALL X"…"</c> (a
    /// multi-character figurative, ISO §2023:8.3.3.6 Format 6) → <see cref="BoundAllLiteral"/>; <c>ALL ZEROS</c> etc.
    /// are the single-character figurative repeated to width, identical to the bare word.</summary>
    /// <remarks>
    /// ⛔ The HEXLIT arm was the FIFTH site of the hexadecimal-literal defect (fix-queue PB4), and the one the
    /// grammar had been ready for all along — <c>figurativeConstant</c> lists <c>ALL HEXLIT</c>, and this method
    /// tested only <c>STRINGLIT</c>, so <c>MOVE ALL X"41" TO X</c> parsed and then died at RUN time with
    /// "figurative constant 'ALLX\"41\"'". §2023:8.3.3.2 makes a hexadecimal literal one form of an ALPHANUMERIC
    /// literal, so Format 6's literal-1 admits it and the two arms are the same case.
    /// </remarks>
    public BoundOperand FigurativeOperand(Core.FigurativeConstantContext fig)
    {
        using var _ = ctx.Edition.At(fig);
        if (FigurativeOperand(fig, ctx.Edition) is { } known) return known;
        if (fig.cobolWord() is { } symWord)
        {
            ctx.Edition.Error(DiagnosticCatalog.SymbolicCharactersViolation, $"ALL {symWord.GetText()}: the word names "
                + "no constant-name (" + ctx.Edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2") + ") and no symbolic-character — symbolic-character-1 shall be specified in "
                + "the SYMBOLIC CHARACTERS clause of the SPECIAL-NAMES paragraph (ISO §2023:8.3.3.6.3 SR4)");
            return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"ALL {symWord.GetText()}");
        }
        return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"figurative constant '{ConcatFolder.Spelling(fig)}'");
    }

    /// <summary>The operand of <paramref name="fig"/>, or null when it is no figurative constant this element knows (<c>ALL</c> of a word that
    /// is neither a constant-name nor a symbolic-character). Literal-1's own rules are reported to <paramref name="report"/>, or not at all
    /// for a reader that is not the constant's reporting site (<see cref="PeekNonNumericLiteralOperand"/>).</summary>
    private BoundOperand? FigurativeOperand(Core.FigurativeConstantContext fig, EditionContext? report)
    {
        // ⛔ ONE ARM FOR EVERY LITERAL-1 KIND: §2023:8.3.3.6.3 SR2 admits an alphanumeric (plain or
        // hexadecimal), boolean or national literal-1, and the category rides on the literal's class through
        // ConcatFolder.AllLiteral. Two arms of four were written here: `ALL B"1"` (the grammar HAD the token) parsed and
        // died at RUN time exactly as `ALL X"41"` once did — the PB4 shape, one arm later, under the remark that
        // records it — and `ALL N"…"` had no grammar arm at all. Literal-1 in every written shape — a quoted literal,
        // a §2023:8.8.3 concatenation expression, a constant-name — folds through the ONE reader, which
        // reports §2023:8.3.3.6.3 SR2 and the concatenation's §2023:8.8.3.2 rules.
        if (ConcatFolder.FoldAllLiteral(fig, ctx.Data.LiteralEnv, report) is { } literal1)
            return ConcatFolder.AllLiteral(literal1, ctx.Edition);
        // Format 7 — ALL symbolic-character-1 (§2023:8.3.3.6.2; §2023:12.3.7.4 GR11): the one-character
        // figurative the SYMBOLIC CHARACTERS clause defined, as the ALL literal of that character (§2023:8.3.3.6.4
        // GR10's "one or more of the character" IS the fill semantics BoundAllLiteral carries in every context).
        if (fig.cobolWord() is { } symWord)
        {
            if (ctx.Data.SpecialNames.SymbolicOf(symWord) is { } sym)
                return SymbolicOperand(sym) is BoundAllLiteral al7
                    ? al7 with { BeginsWithAll = true }   // the EXPLICIT ALL form — the word is written
                    : SymbolicOperand(sym);
            return null;
        }
        if (fig.zeroWord() is not null) return FigurativeOperand('Z');
        if (fig.spaceWord() is not null) return FigurativeOperand('S');
        if (fig.highValueWord() is not null) return FigurativeOperand('H');
        if (fig.lowValueWord() is not null) return FigurativeOperand('L');
        if (fig.quoteWord() is not null) return FigurativeOperand('Q');
        return null;
    }

    /// <summary>⛔ THE ONE PRODUCER OF A WRITTEN FIGURATIVE CONSTANT: the operand of <paramref name="kind"/>, with
    /// the digit its character is in the program's alphanumeric and national collating sequences when it is one (§2023:8.3.3.6.4
    /// GR2 repeats that character, GR6/GR7 read it from the receiver's class's sequence) — the bind-time facts
    /// <see cref="MoveClassifier.SendsNumber"/> reads, so no later phase re-derives the fill character to decide what kind of
    /// store it is.</summary>
    internal BoundFigurative FigurativeOperand(char kind)
    {
        var literals = ctx.Data.LiteralEnv;
        return new(kind)
        {
            AlphanumericDigit = FillDigit(kind, literals, PicCategory.Alphanumeric),
            NationalDigit = FillDigit(kind, literals, PicCategory.National),
            Fills = new FigurativeFills(literals.FigurativeCharacter(kind, PicCategory.Alphanumeric), literals.FigurativeCharacter(kind, PicCategory.National),
                literals.FigurativeCharacter(kind, PicCategory.Boolean)),
        };
    }

    /// <summary>The figurative's fill character in the <paramref name="context"/> sequence when it is a digit, else null.</summary>
    private static char? FillDigit(char kind, LiteralEnvironment literals, PicCategory context) =>
        kind is 'H' or 'L' or 'Q' && literals.FigurativeCharacter(kind, context) is var c and >= '0' and <= '9' ? c : null;

    /// <summary>⛔ THE ONE §2023:8.3.3.6.3 SR1a test: "If the literal is restricted to a numeric literal, the only
    /// figurative constant permitted is ZERO (ZEROS, ZEROES) without the ALL phrase." The grammar has a distinct
    /// <c>ALL zeroWord</c> alternative, so <c>zeroWord()</c> alone also answers true for <c>ALL ZERO</c>. The ALL
    /// test is part of the rule, and the numeric-restricted literal positions of CALL §2023:14.9.4.3 SR23
    /// and INVOKE §2023:14.9.23.3 SR16 ask it here. ⚠ The ALL half has an EDITION edge (VCR Table 7 row 7.28): at 85 the word ALL before ZERO is redundant, so the arithmetic operand does not ask this
    /// strict test — <see cref="ArithmeticOperandScreen.ZeroOperand"/> routes <c>ALL ZERO</c> through
    /// <see cref="FigurativeAssociation.GateAllZeroAsNumeric"/>; the CALL and INVOKE positions are
    /// COBOL-2002 constructs, where this strict test and the gate agree.</summary>
    internal static bool IsNumericRestrictedZero(Core.FigurativeConstantContext? fig) =>
        fig?.zeroWord() is not null && fig.ALL() is null;

    /// <summary>The bound operand of a symbolic character (§2023:12.3.7.4 GR11): the ALL literal of its
    /// ONE character — GR10 ("one or more of the character") is the figurative fill in a fixed-length association
    /// (§2023:8.3.3.6.4 GR2) and one character where the context does not size it (GR3 b), exactly BoundAllLiteral's
    /// semantics in every consumer.</summary>
    internal static BoundOperand SymbolicOperand((string Value, bool National) sym) =>
        new BoundAllLiteral(sym.Value) { Category = sym.National ? PicCategory.National : PicCategory.Alphanumeric,
            BeginsWithAll = false };   // the BARE Format-7 reference — fill semantics without the word ALL

    /// <summary>A word that stands for a LITERAL where the program wrote a data reference: a
    /// constant-name, whose effect "is as if literal-1 … were written where constant-name-1 is written" (ISO §2023:13.10.4
    /// GR1; §2023:13.10.3 SR2: it "may be used anywhere that a format specifies a literal"), or a symbolic-character, which
    /// "defines a figurative constant" (§2023:12.3.7.4 GR11a; §2023:8.3.2.2.29), and a figurative constant "may be used
    /// whenever 'literal' appears in a format" (§2023:8.3.3.6.3 SR1). Exactly one of <paramref name="Constant"/> and
    /// <paramref name="Symbolic"/> is set.</summary>
    /// <param name="Word">The word as written, for diagnostics.</param>
    internal sealed record LiteralAlias(string Word, ConstantDef? Constant, (string Value, bool National)? Symbolic)
    {
        /// <summary>A numeric constant-name: the one alias a numeric-literal position admits (a symbolic-character is
        /// never numeric — §2023:8.3.3.6.3 SR1a admits only ZERO where a literal is restricted to numeric).</summary>
        public bool IsNumeric => Constant is { Category: PicCategory.Numeric };

        /// <summary>The alias named for a diagnostic, with the rule that makes it a literal.</summary>
        public string Described => Constant is not null
            ? $"constant-name '{Word}', which substitutes the literal {Constant.RawText} (ISO §2023:13.10.4 GR1)"
            : $"symbolic-character '{Word}', a figurative constant (ISO §2023:12.3.7.4 GR11a)";
    }

    /// <summary>⛔ THE ONE LITERAL-ALIAS RESOLUTION: the constant-name table, then the SPECIAL-NAMES
    /// symbolic characters, for a BARE data reference — or <see langword="null"/>. Every procedure-division position
    /// that admits a literal asks HERE (an operand, an intrinsic argument, an INSPECT operand, CALL and INVOKE's
    /// literal-2, the receiving and numeric-expression refusals), so the next literal position gets both kinds by
    /// calling one method. A CALL Format-2 BY CONTENT or BY
    /// VALUE argument and INVOKE take both halves through it, so conforming source is accepted.
    /// No procedure binder reads either table itself.</summary>
    internal LiteralAlias? LiteralAliasOf(WrittenReference reference) =>
        ctx.Data.ConstantOfIdentifierPosition(reference) is { } k ? new(reference.Text, k, null)
        // A symbolic-character a CONTAINING element declares yields to the referring element's own item of the same
        // spelling: "a source element's reference to such a name, even when it is a different type of user-defined
        // word, is to the item which that source element describes" (§2023:8.4.6.1). Asked BEFORE the
        // resolution, which records the word as used as a symbolic-character (§2023:8.3.2.2). In one element the two
        // cannot coexist (COBOL2692 at the second declaration), so the own-item test changes no own-element answer.
        : ctx.Data.SpecialNames.NamesSymbolic(reference) && !ctx.Refs.DescribesOwnItem(reference)
          && ctx.Data.SpecialNames.SymbolicNamedBy(reference) is { } s ? new(reference.Text, null, s)
        : null;

    /// <summary>The literal-alias a BARE WORD spells where the grammar writes <c>literal | cobolWord</c> — a position no
    /// identifier can occupy (an inline method invocation's literal-1, §2023:8.4.3.4.2; the STOP statement's
    /// literal-1), so there is no own data item for the word to yield to and the §2023:8.4.6.1 own-item test
    /// of the data-reference overload does not arise. The same two tables in the same order: a constant-name, then a
    /// symbolic-character.</summary>
    internal LiteralAlias? LiteralAliasOf(Core.CobolWordContext word) =>
        word.GetText() is var w && ctx.Symbols.Identify(word, NameClasses.Constant, report: true)?.Symbol is { } k ? new(w, k, null)
        : ctx.Data.SpecialNames.NamesSymbolic(w) && ctx.Data.SpecialNames.SymbolicOf(word) is { } s ? new(w, null, s)
        : null;

    /// <summary>The bound operand <paramref name="alias"/> stands for: the SAME shape the equivalent written literal
    /// produces (the <see cref="ConcatOperand"/> precedent) — a numeric constant through <see cref="NumericLiteralOperand"/>,
    /// whose digit capacity the constant entry and the evaluator ask, not this site — and a
    /// symbolic-character as <see cref="SymbolicOperand"/>, the bare figurative.</summary>
    internal BoundOperand AliasOperand(LiteralAlias alias) =>
        alias.Constant is { } k
            ? k.Category switch
            {
                PicCategory.Numeric => NumericLiteralOperand(k.Text),
                PicCategory.National or PicCategory.Boolean => ConcatFolder.StringLiteral(new(k.Category, k.Text), ctx.Edition),
                _ => new BoundStringLiteral(k.Text),
            }
            : SymbolicOperand(alias.Symbolic!.Value);

    /// <summary>Normalize the decimal separator (DECIMAL-POINT IS COMMA, ISO §2023:12.3.7.4 GR14a) — the comma form
    /// canonicalizes to dot-decimal so every emit-side decoder sees one shape) and bound a floating-point literal's
    /// exponent. The ONE literal chokepoint for the expression paths. The digit count (ISO §2023:8.3.3.3.2 — 1..18 at
    /// COBOL-85, 1..31 at 2002+) is not asked here: it is a property of the literal as written, asked once for every
    /// position by <c>LiteralScreen</c>.</summary>
    public string CheckLiteral(string text)
    {
        text = ctx.Data.SpecialNames.NormalizeNumericLiteral(text);
        // A floating-point literal's digits are not the fixed-point 31/18 cap's subject (§2023:8.3.3.3.3 SR2/SR3 —
        // checked by the normalizer); what it owes is r3's "The maximum permitted value and minimum permitted value
        // of the exponent is implementor-defined" (beyond the range the generated C# double literal
        // would be Roslyn's CS0594, never a COBOL diagnostic).
        // A literal the normalizer refused for its form (SR2/SR3/SR4) is not judged again for its value.
        if (NumericLiteral.IsFloatingPointForm(text)
            && SpecialNamesBinder.FloatingFormIssue(text, ctx.Edition.Edition.Year) is NumericLiteral.FloatingLiteralIssue.None)
        {
            // ⛔ ONE RANGE, IN EVERY ARITHMETIC MODE (owner decision D-B). The
            // literal IS its exact §2023:8.3.3.3.3 rule-5 value wherever it appears, carried on the SDIDI lane
            // (NumericRenderer.LiteralNum), so the implementor-defined range r3 asks for is that carrier's:
            // decimal128's. Screening the literal against IEEE binary64 would REJECT
            // `IF 1.0E+400 > X` — a hard error on source the identical program compiles under
            // ARITHMETIC IS STANDARD-DECIMAL. Nothing about the literal differs
            // between those two modes, and §2023:14.9.2.4 GR4 / §2023:14.9.44.4 GR4 exclude only operands "described with
            // usage" binary-*/float-* — never a literal — so the binary64 bound was screening the value against
            // the carrier of a lane it need not enter.
            // (The VALUE-clause range check is a DIFFERENT rule and keeps its binary64/binary32 bound:
            // §2023:13.18.63.3 SR2 asks for "permissible values within the range indicated by the PICTURE clause or
            // the USAGE clause" of the item being initialized (cite.py-verified verbatim; the elided "the
            // PICTURE clause or" is what makes the rule cover a fixed-point subject too) — DataBinder's FitsBinaryFloat screen, which is where that belongs.)
            bool inRange = NumericLiteral.TryParseExact(text, out var sig, out int exp10);
            if (inRange)
                try { CobolDec.FromParsed(sig, exp10, CobolRounding.NearestEven); }
                catch (CobolSizeError) { inRange = false; }
            if (!inRange)
                ctx.Edition.Error(DiagnosticCatalog.FloatingLiteral, $"floating-point numeric literal '{text}': its value lies outside "
                    + "the implementor-defined exponent range for a floating-point literal — the decimal128 range, about "
                    + "1E-6176 to 9.99E+6144 (ISO " + ctx.Edition.Edition.CiteFrom2002("§2002:8.3.1.2.2.2 SR3", "§2023:8.3.3.3.3 SR3", y2014: "§2014:8.3.1.2.2.2 SR3") + "; " + ctx.Edition.Edition.CiteFrom2014("§2014:8.8.1.5.1", "§2023:8.8.1.5.2") + " r2; CONFORMANCE.md §7)");
            return text;
        }
        return text;
    }
}
