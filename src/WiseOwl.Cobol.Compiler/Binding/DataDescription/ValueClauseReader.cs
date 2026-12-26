// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The VALUE clause (ISO §2023:13.18.63) of a data description entry and of a report group description entry: which format is written, whether
/// the entry may write it, and its literals (<see cref="ValueOperandReader"/>). What a literal may be on its subject is
/// <see cref="ValueLiteralScreen"/>'s; a condition-name entry's clause is <see cref="ConditionNameEntryBinder"/>'s.
/// </summary>
internal sealed class ValueClauseReader(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>The VALUE clause of a data description entry whose level-number is not 88: format 1 (data-item) or format 2 (table).
    /// <para>⛔ §2023:13.18.63.3 SR33 — "Formats 3 and 5 may be specified only when the level-number of the
    /// subject of the entry is 88." So a format-3/5-only phrase HERE is nonconforming source, and it must not
    /// reach the Format-1 raw-value channel: the parse glues a <c>valueItem</c> that IS a
    /// <c>valueClauseRange</c>, so <c>VALUE 1 THRU 5</c> would arrive as the text <c>1THRU5</c>. Reported and BOUND AS NOTHING — a
    /// syntax-rule violation is a compile-time reject, never a backend failure and never a stored value.</para></summary>
    internal void ReadEntryValue(Core.ValueClauseContext value, EntryClauses clauses)
    {
        if (ConditionOnlyPhraseOf(value) is { } only)
            Edition.Error(DiagnosticCatalog.ValueFormatRequiresLevel88, $"{clauses.Where}: {only} "
                + $"belongs to the VALUE clause's {Edition.Edition.Choose("condition-name format", "condition-name / content-validation formats")}, which "
                + $"may be specified only on a level-88 entry; this entry is level {clauses.Level} "
                + $"({Edition.Edition.CiteRuleByChain("§2023:13.18.63.3 SR33",
                    y2002: "§2002:13.16.61.2 SR25",
                    y2014: "§2014:13.18.63.2 SR28")})");
        else if (value.valueClauseTablePhrase() is { Length: > 0 } tphrases)
        {
            CheckValueConnective(value, pairedConnective: true, clauses.Where);
            clauses.TableValues = BuildTableValueSpecs(tphrases, clauses.Where);   // Format 2 (table) — §2023:13.18.63.2
        }
        else
        {
            // Format 1 (data-item), the ONLY format that prints neither VALUES nor ARE. The report
            // section's Format-4 list has its own binder (ReportSectionBinder), so this arm is
            // Format 1 outright.
            CheckValueConnective(value, pairedConnective: false, clauses.Where);
            clauses.RawValue = ExtractValue(value, clauses.Where);
            // Format 1 takes EXACTLY ONE literal (§2023:13.18.63.2); a bare multi-literal list (no FROM) is
            // Format 2 or (report section) Format 4, never a Format-1 data item — ExtractValue GLUES it
            // today (GetText over the collapsed valueItem). Flag it here, reject it loudly below once the clause list is decoded.
            var vi0 = value.valueItem().FirstOrDefault();
            if (vi0?.valueClauseRange() is null && (vi0?.valueClauseOperand().Length ?? 0) > 1)
                clauses.ValueIsLiteralList = true;
        }
    }

    /// <summary>THE LITERAL-LIST REJECT (ISO §2023:13.18.63.2): a Format-1 (data-item) VALUE takes exactly one literal;
    /// a list needs Format 2's FROM (subscript) phrase. Reported, binding nothing.</summary>
    internal void RefuseLiteralList(EntryClauses clauses)
    {
        if (!clauses.ValueIsLiteralList) return;
        Edition.Error(DiagnosticCatalog.ValueFormat1SingleLiteral, $"{clauses.Where}: a data-item VALUE clause (Format 1) takes exactly one "
            + Edition.Edition.Cite(
                "literal; a list of literals is Format 2, which \"can be used only in connection with condition-names\"",
                "literal; a list of literals requires the Format 2 table form's FROM (subscript) phrase",
                y2002: "literal; a list of literals requires the Format 2 table form's FROM (subscript) phrase",
                y2014: "literal; a list of literals requires the Format 2 table form's FROM (subscript) phrase")
            + $" ({Edition.Edition.CiteRule("§1985:VI.5.15.5 GR2", "§2023:13.18.63.2",
                y2002: "§2002:13.16.61.1",
                y2014: "§2014:13.18.63.1")})");
        clauses.RawValue = null;
    }

    /// <summary>⛔ THE ONE SCREEN ON THE VALUE CLAUSE'S LEADING WORDS — §2023:13.18.63.2 prints
    /// them, so the rule is about the FORMAT, and the format is a fact only the CALLER has: Format 1 and Format 3
    /// are the same token sequence and differ by the entry's level-number, Format 4 by the section. That is why
    /// this takes <paramref name="pairedConnective"/> rather than re-deriving the format, and why the grammar
    /// keeps the superset alternative — a parse rule cannot see a level-number.
    /// <para>Format 1 (data-item) prints "<c>VALUE IS literal-1</c>": VALUE underlined, IS not, and NEITHER
    /// VALUES NOR ARE appears. Formats 2, 3 and 4 print a two-line required choice, "<c>VALUE IS</c>" over
    /// "<c>VALUES ARE</c>", and §2023:5.2.6.3 makes a brace choice exactly one of its alternatives — so VALUE pairs
    /// with IS and VALUES with ARE, and the cross-product spellings are printed by nothing. §2023:13.18.63.3 SR17
    /// ("<i>The words VALUE and VALUES are equivalent</i>") is what admits VALUES at all, and it is a FORMAT 2
    /// rule that Format 3 reaches through SR24 and Format 4 through SR34; Format 1 applies neither.</para>
    /// <para>§2023:13.18.63.3 SR39 states the identical pairing for Format 5, the one format that detaches the
    /// connective — which is the standard confirming, for the format where it had to be said in words, exactly
    /// what the other four say with a brace.</para></summary>
    /// <param name="pairedConnective">True for Formats 2, 3 and 4 (the <c>VALUE IS</c> / <c>VALUES ARE</c>
    /// choice); false for Format 1, which prints only <c>VALUE</c> and only <c>IS</c>.</param>
    internal void CheckValueConnective(Core.ValueClauseContext value, bool pairedConnective, string where)
    {
        bool values = value.VALUES() is not null, are = value.ARE() is not null;
        string? written = !pairedConnective && values
                ? "VALUES" + (are ? " ARE" : value.IS() is not null ? " IS" : "")
            : !pairedConnective && are ? "VALUE ARE"
            : values && value.IS() is not null ? "VALUES IS"
            : !values && are ? "VALUE ARE"
            : null;
        if (written is null) return;
        Edition.Error(DiagnosticCatalog.ValueConnectiveNotPrinted, $"{where}: the VALUE clause is written "
            + $"'{written}', which no general format of the clause prints — "
            + (pairedConnective
                ? "the leading braces are a required choice between 'VALUE IS' and 'VALUES ARE', so VALUE pairs "
                  + "with IS and VALUES with ARE ("
                  + Edition.Edition.CiteRule("§1985:VI.5.15.2 format 2", "§2023:13.18.63.2 formats 2/3/4, §2023:5.2.6.3",
                      y2002: "§2002:13.16.61.1 formats 2/3/4, §2002:5.1.5.2", y2014: "§2014:13.18.63.1 formats 2/3/4, §2014:5.2.5.2") + ")"
                : "format 1 (data-item) prints 'VALUE IS literal-1', and "
                  + Edition.Edition.Cite("the VALUE/VALUES choice is a format 2 matter (§1985:VI.5.15.2)",
                      "§2023:13.18.63.3 SR17's VALUE/VALUES equivalence is a format 2 rule that format 1 does not apply (ISO §2023:13.18.63.2 format 1)",
                      y2002: "§2002:13.16.61.2 SR7's VALUE/VALUES equivalence is a format 2 rule that format 1 does not apply (ISO §2002:13.16.61.1 format 1)",
                      y2014: "§2014:13.18.63.2 SR7's VALUE/VALUES equivalence is a format 2 rule that format 1 does not apply (ISO §2014:13.18.63.1 format 1)")));
    }

    /// <summary>⛔ THE ONE §2023:13.18.63.3 SR33 PHRASE SET — the VALUE-clause phrases that exist ONLY in format 3
    /// (condition-name) or format 5 (content-validation), named for the diagnostic, or null when the clause
    /// carries none of them. A SET, not three hand-written conditions, because SR33 names FORMATS and the
    /// grammar admits every format through one rule (formats 3 and 5 share their literal / THROUGH list): a
    /// phrase added to that rule tomorrow is screened by adding one line here, which is the difference between
    /// this rule staying true and its next arm being invisible the way these three were.
    /// <para>The phrases, and where the standard puts each: the THROUGH phrase and <c>IN alphabet-name-1</c>
    /// appear in formats 3 and 5 and in no other (§2023:13.18.63.2); <c>WHEN SET TO FALSE IS literal-4</c> is
    /// format 3's alone (§2023:13.18.63.4 GR20 is its only general rule); <c>{IS INVALID | ARE VALID}</c> is format
    /// 5's alone.</para>
    /// <para>The VALID / INVALID arm answers for a content-validation phrase written on an entry of another level: SR33
    /// governs formats 3 AND 5.</para></summary>
    private static string? ConditionOnlyPhraseOf(Core.ValueClauseContext value) =>
        value.valueItem().Any(vi => vi.valueClauseRange() is not null) ? "the THROUGH phrase"
        : value.IN() is not null ? "the IN alphabet-name phrase"
        : value.valueClauseFalsePhrase() is not null ? "the WHEN SET TO FALSE phrase"
        : value.validateValidPhrase() is not null ? "the VALID / INVALID phrase"
        : null;

    /// <summary>⛔ A REPORT GROUP DESCRIPTION ENTRY'S VALUE CLAUSE IS FORMAT 4 AND NO OTHER: "Condition-name and content-validation formats
    /// shall not be specified in the report section" (§2023:13.18.63.3 SR30, §2014:13.18.63.2 SR25, §2002:13.16.61.2 SR22), and the entry's
    /// format names the report-section format (§2023:13.15.2), which leaves out the table format too. The 1985 clause prints
    /// <c>VALUE IS literal-1</c> alone (§1985:XIII.3.22.2). One grammar rule reads every format, so the phrase is refused here. A phrase whose own
    /// edition gate refuses it (WHEN SET TO FALSE, VALID / INVALID and the table format below COBOL-2002) has that report already.
    /// True when the clause is refused.</summary>
    internal bool ReportValueFormatRefused(Core.ValueClauseContext value, string where)
    {
        string? phrase = ConditionOnlyPhraseOf(value), rule;
        if (phrase is not null)
            rule = "\"Condition-name and content-validation formats shall not be specified in the report section\" ("
                + Edition.Edition.CiteRuleFrom2002("§2002:13.16.61.2 SR22", "§2023:13.18.63.3 SR30", y2014: "§2014:13.18.63.2 SR25") + ")";
        else if (value.valueClauseTablePhrase() is { Length: > 0 })
            (phrase, rule) = ("the FROM (subscript) phrase", "the table format is not the format of this entry ("
                + Edition.Edition.CiteRuleFrom2002("§2002:13.13.1", "§2023:13.15.2", y2014: "§2014:13.15.1") + ")");
        else return false;
        string? introduced = value.valueClauseFalsePhrase() is not null ? Constructs.ValueFalsePhrase2002
            : value.validateValidPhrase() is not null ? Constructs.ValidationClauses2002
            : value.valueClauseTablePhrase() is { Length: > 0 } ? Constructs.ValueTableFormat2002 : null;
        if (introduced is not null && Edition.GateRefuses(introduced)) return true;
        Edition.Error(DiagnosticCatalog.ReportValueFormat, $"{where}: the VALUE clause specifies {phrase}, and a report group description "
            + "entry's VALUE clause " + Edition.Edition.Choose($"is VALUE IS literal-1 and nothing more (§1985:XIII.3.22.2)",
                "is { VALUE IS | VALUES ARE } { literal-1 } … and nothing more: " + rule));
        return true;
    }

    /// <summary>Extract the first VALUE operand's raw source text (literal or figurative constant). THRU ranges /
    /// 88-levels are later. The emitter (<c>FieldEmitter</c>) interprets the text — including figurative constants
    /// such as ZERO/SPACE — against the item's category and width. A numeric literal is normalized to the
    /// canonical dot-decimal form (DECIMAL-POINT IS COMMA, ISO §2023:12.3.7.4 GR14a).</summary>
    private string? ExtractValue(Core.ValueClauseContext value, string where)
    {
        var item = value.valueItem().FirstOrDefault();
        if (item is null) return null;
        // ONE operand — the Format 1 / Format 4 literal-1 — goes through the ONE reader, which screens the
        // literal position (§2023:13.18.63.2) and then folds: §2023:8.8.3.3 GR3 a concatenation expression to its
        // equivalent single literal's RAW text (GetText would glue the operand tokens — `"AB" & "CD"` →
        // `"AB"&"CD"` — and the emitter's decode would mis-read the value), §2023:13.10.3 SR2 / §2023:13.10.4 GR1 a
        // constant-name to its literal, §2023:12.3.7.4 GR11 a symbolic-character to its ALL literal. The fold
        // happens HERE, once, so the whole raw-text VALUE pipeline (ValidateValueCategory, FieldEmitter,
        // ValueInitializer) sees an ordinary literal. The one call stands in for a five-way
        // "does the operand need folding" test, which would be a second copy of the reader's own chain.
        var ops = item.valueClauseOperand();
        if (ops.Length == 1) return _d.ValueOperands.RawValueOperandText(ops[0], where);
        // NOT a Format-1 single literal: a bare multi-literal list (the caller's COBOL1585 glued-list
        // reject; the Format-4 report list) or a THRU range. Every operand is still a literal position, so
        // each is screened — a non-literal there is reported, never silent — and the item's raw text is
        // withheld when any operand failed, so no glued spelling reaches the emitter.
        bool ok = true;
        foreach (var op in ops.Concat(item.valueClauseRange()?.valueClauseOperand() ?? []))
            if (ValueOperandReader.BareValueOperandWord(op) is var word && !_d.ValueOperands.IsLiteralValueOperand(op, word)) { _d.ValueOperands.ReportNonLiteralValueOperand(op, word, where); ok = false; }
        if (!ok) return null;
        return item.GetText() is { } raw ? _d.SpecialNames.NormalizeIfNumericLiteral(raw) : null;
    }

    /// <summary>EVERY operand of a FORMAT-4 (report-section) VALUE clause, in written order — ISO §2023:13.18.63.2
    /// format 4 is <c>{ VALUE IS | VALUES ARE } { literal-1 } …</c>, so the clause takes one or MORE literals and
    /// §2023:13.18.63.4 GR23 distributes them across the entry's repetitions. Each operand goes through the SAME ONE
    /// reader <see cref="ExtractValue"/>'s single-operand path uses (<see cref="ValueOperandReader.RawValueOperandText"/> — the
    /// literal-position screen, the §2023:8.8.3.3 GR3 concatenation fold, §2023:13.10.3 SR2 constant-names, §2023:12.3.7.4 GR11
    /// symbolic-characters, numeric normalization), so a report VALUE and a working-storage VALUE decode one
    /// literal identically.
    /// <para>⛔ IT DOES NOT GLUE. <see cref="ExtractValue"/>'s multi-operand tail returns
    /// <c>item.GetText()</c> — the operand TOKENS run together — which is exactly what the Format-1 caller wants
    /// (it rejects that shape, COBOL1585) and exactly wrong for Format 4: `VALUE "XX" "YY"` reached the
    /// emitter as the raw text <c>"XX""YY"</c>, whose doubled quote the literal decoder then read as an escaped
    /// one, so a legal report entry printed <c>XX"YY</c>.</para>
    /// <para>NULL when the clause is not a bare literal list at all (a THRU range — §2023:13.18.63.3 SR30 keeps the
    /// condition-name and content-validation formats out of the report section — or a Format-2 table phrase,
    /// which <see cref="Core.ValueClauseContext.valueClauseTablePhrase"/> carries) or when any operand failed the
    /// literal-position screen and has been reported: nothing is stored rather than a partial list.</para></summary>
    internal List<string>? ExtractValueOperandList(Core.ValueClauseContext value, string where)
    {
        if (value.valueClauseTablePhrase() is { Length: > 0 }) return null;   // Format 2 — not a report-section clause
        var item = value.valueItem().FirstOrDefault();
        if (item is null || item.valueClauseRange() is not null) return null;
        var ops = item.valueClauseOperand();
        if (ops.Length == 0) return null;
        var raws = new List<string>(ops.Length);
        bool ok = true;
        foreach (var op in ops)
        {
            // Screen and fold EVERY operand (never short-circuit): a list with two bad operands draws two
            // diagnostics, the way the Format-1 multi-operand screen already does.
            if (_d.ValueOperands.RawValueOperandText(op, where, LiteralPosition.ReportValue) is { } raw) raws.Add(raw);
            else ok = false;
        }
        return ok ? raws : null;
    }

    /// <summary>Build the <see cref="TableValueSpec"/> list for a Format 2 (table) VALUE clause (ISO §2023:13.18.63.2):
    /// each phrase's literal list (raw operand text, concat/constant folded — the Format-1 currency) plus its FROM
    /// (subscript-1 …) and optional TO (subscript-2 …) integer subscripts. The subscripts are split by the TO
    /// token's position (FROM's precede it, TO's follow).
    /// <para>NULL when any operand is not a literal position: it has been reported (the table
    /// arm reports it as Format 1 does) and the whole clause binds nothing, because dropping one
    /// literal from a phrase would shift its §2023:13.18.63.3 SR19–SR22 subscript correspondence.</para></summary>
    private List<TableValueSpec>? BuildTableValueSpecs(Core.ValueClauseTablePhraseContext[] phrases, string where)
    {
        var list = new List<TableValueSpec>(phrases.Length);
        bool ok = true;
        for (int i = 0; i < phrases.Length; i++)
        {
            var ph = phrases[i];
            // Every phrase is screened even after one has failed, so a clause with two bad operands names both.
            var raws = ph.valueClauseOperand().Select(op => _d.ValueOperands.RawValueOperandText(op, where)).ToList();
            if (raws.Any(r => r is null)) { ok = false; continue; }
            var literals = raws.Select(r => r!).ToList();
            int toIdx = ph.TO()?.Symbol.TokenIndex ?? int.MaxValue;
            var from = new List<int>();
            var fromWritten = new List<string>();
            List<int>? to = ph.TO() is not null ? [] : null;
            List<string>? toWritten = ph.TO() is not null ? [] : null;
            bool subscriptsRead = true;
            foreach (var sub in ph.valueTableSubscript())
            {
                if (TableValueSubscript(sub, where) is not { } read) { subscriptsRead = false; continue; }
                // SATURATE rather than fall to 0 on an out-of-int literal, through THE ONE integer-literal reader:
                // the saturated value is out of range for any real table, so the §2023:13.18.63.3
                // SR20/SR21 screen still finds it, and the screen quotes the subscript AS WRITTEN (FromWritten /
                // ToWritten) — never the saturated number, which the program does not contain.
                // ⛔ THE SATURATION FLOOR IS int.MinValue, NOT 0. §2023:13.18.63.3 SR19 admits a
                // SIGNED integer numeric literal here (§2023:5.5 SR2a → §2023:8.3.3.3.2 SR2), so a negative subscript is
                // now a bindable value that §2023:8.4.2.3.4 GR2 ("The value of a subscript shall be a positive
                // integer") rejects downstream. A long.TryParse here saturated a 20-to-31-digit NEGATIVE subscript
                // to int.MaxValue, and the screen then quoted a positive number back.
                int v = IntegerOperandRules.TryHostValue(read.Value, out int n) ? n : int.MaxValue;
                if (sub.Start.TokenIndex < toIdx) { from.Add(v); fromWritten.Add(read.Written); }
                else { to!.Add(v); toWritten!.Add(read.Written); }
            }
            if (!subscriptsRead) { ok = false; continue; }
            list.Add(new TableValueSpec(literals, from, to, i, fromWritten, toWritten));
        }
        return ok ? list : null;
    }

    /// <summary>One Format-2 VALUE subscript-1 / subscript-2: its integer and its spelling as written. §2023:13.18.63.3 SR19
    /// makes it an integer numeric literal, so it is a literal position and an INTEGER constant-name stands there
    /// (§2023:13.10.3 SR2 — "constant-name-1 may be used anywhere that a format specifies a literal of the class and category
    /// of constant-name-1"; §2023:13.10.4 GR1 — "as if literal-1 … were written"), substituting its integer.
    /// The constant's value meets what the written literal meets: a negative or zero one is §2023:8.4.2.3.4 GR2's to refuse
    /// through the SR20/SR21 range screen, exactly as <c>FROM (-1)</c> is. Null (reported) for a word that is not an
    /// integer constant-name.</summary>
    private (string Value, string Written)? TableValueSubscript(Core.ValueTableSubscriptContext sub, string where)
    {
        if (sub.signedIntegerLiteral() is { } il)
        {
            string literal = SignedIntegerLiteral.Read(il);
            return (literal, literal);
        }
        string word = sub.cobolWord().GetText();
        if (Symbols.Identify(sub.cobolWord(), NameClasses.Constant, report: true)?.Symbol
                is { Category: PicCategory.Numeric, IntegerText: { } integer })
            return (integer, word);
        if (Symbols.Constants.IsFailedConstant(sub.cobolWord())) return null;   // its own entry was reported
        using var at = Edition.At(sub);
        Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: the subscript '{word}' is not an integer "
            + $"constant-name — subscript-1 and subscript-2 shall be integer numeric literals ({Edition.Edition.CiteRule("§2023:13.18.63.3 SR19", "§2023:13.18.63.3 SR19", y2002: "§2002:13.16.61.2 SR15", y2014: "§2014:13.18.63.2 SR16")}), and "
            + $"only an integer constant-name stands for one ({Edition.Edition.Cite("§2023:13.10.3 SR2", "§2023:13.10.3 SR2", y2002: "§2002:13.9.2 SR2", y2014: "§2014:13.10.2 SR2")})");
        return null;
    }
}
