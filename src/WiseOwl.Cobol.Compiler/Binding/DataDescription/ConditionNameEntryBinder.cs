// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The level-88 entry (ISO §2023:13.16.2 formats 3 and 4): the condition-name it declares on its conditional variable, or the content-validation
/// entry it records there, with the value set its VALUE clause writes. The order and distinctness of those values are
/// <see cref="ConditionValueRules"/>'.
/// <para>Which entry an 88 may be associated with (§2023:13.16.3 SR24) is <see cref="Passes.CheckConditionNameAssociationsPass"/>'s: the association is
/// RECORDED here, where source order is the fact, and ADJUDICATED once the forest is complete, because four of SR24's eight exclusions ask about
/// the conditional variable's SUBORDINATES, which are written after the 88. The recorded list also carries what the forest cannot: a level-66
/// alias, and an association with no item at all.</para>
/// </summary>
internal sealed class ConditionNameEntryBinder(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>Record one condition-name → conditional-variable association for
    /// <see cref="Passes.CheckConditionNameAssociationsPass.Run"/>. Called for EVERY
    /// written 88 of format 3 or 4, including the ones it cannot bind; <paramref name="name"/> is null for a format 4 entry that
    /// writes no condition-name.</summary>
    internal void RecordConditionAssociation(string? name, DataItem? variable) =>
        _d.Forests.State.Clauses.RecordConditionAssociation(new ConditionAssociation(name, variable, Edition.Cursor));

    /// <summary>§2023:13.18.57.3 SR2: "A data description entry in which a TYPE clause is specified shall not be followed immediately by a
    /// subordinate data description entry or a level 88 entry." Every level 88 entry, whether or not it writes a condition-name (the
    /// format 4 of §2023:13.16.2 makes it optional): <paramref name="entry"/> names it in the message.</summary>
    internal void RefuseLevel88AfterType(DataItem followed, string entry)
    {
        if (followed.TypeRefName is not null)
            Edition.Error(DiagnosticCatalog.TypeEntryFollowedBySubordinate, $"{entry}: a data "
                + "description entry that specifies a TYPE clause shall not be followed immediately by a "
                + $"level-88 entry ({Edition.Edition.CiteRuleFrom2002("§2002:13.16.55.2 SR2", "§2023:13.18.57.3 SR2", y2014: "§2014:13.18.57.2 SR2")})");
    }

    /// <summary>Bind a level-88 entry on its conditional variable <paramref name="parent"/>, capturing the
    /// VALUE set (singletons + THRU ranges) as raw operand text (decoded at emit time). An entry written in the content-validation
    /// format (§2002:13.14.1 format 4, its VALUE clause §2002:13.16.61 format 5) is recorded on its variable for the VALIDATE statement's
    /// stage three (<see cref="ValidationClauses.ContentEntries"/>); its value set is format 3's (§2023:13.18.63.3 SR36 applies format 3's
    /// rules to it), screened by the same code. The condition-name of that format is optional, and an entry that writes one is a
    /// condition-name "used in the same way" as format 3's (§2023:13.16.4 GR4); one that writes none names no condition.</summary>
    internal void BindCondition(Core.DataDescriptionEntryContext entry, DataItem parent, bool registerGlobal = true)
    {
        string? name = entry.dataName()?.GetText();
        var validPhrase = ContentValidationEntry.PhraseOf(entry);
        if (name is null && validPhrase is null) return;   // neither format: LevelNumberPass reports the missing condition-name
        string subject = name is null ? $"the content-validation entry of '{parent.DisplayName}'" : $"condition-name '{name}'";
        var cond = new Condition88
        {
            Name = name ?? "",
            WrittenName = name is null ? null : CobolWordRule.WrittenSpelling(entry.dataName(), name),
            Parent = parent,
            DeclaredAt = new(entry.Start.Line, entry.Start.Column),
        };
        foreach (var clause in entry.dataDescriptionBody().dataDescriptionClauses()?.dataDescriptionClause() ?? [])
            if (clause.valueClause() is { } value)
                BindValues(value, validPhrase, cond, subject);

        if (validPhrase is not null)
            (parent.Validation ??= new ValidationClauses(parent, [])).ContentEntries.Add(new ContentValidationEntry(cond, validPhrase.VALID() is not null, validPhrase.condition()));
        if (name is null) return;   // a format-4 entry that writes no condition-name names no condition (§2023:13.16.2)
        parent.Own88s.Add(cond);   // the item owns its 88s (source of truth; lets CloneItem carry a TYPEDEF's 88s)
        Symbols.ConditionNames.EnterConditionName(cond);
        if (registerGlobal)
        {
            _d.Words.DeclareUserWord(name, UserWordKind.ConditionName);   // §2023:8.3.2.2 — the one declaration funnel
            _d.RegisterCondition(cond);
        }
    }

    /// <summary>The value set of a level-88 entry's VALUE clause, in the order the clause writes its parts, so the diagnostics of a malformed
    /// entry come out in source order: the literals and ranges, <c>IN alphabet-name-1</c>, <c>WHEN SET TO FALSE</c>.
    /// <para>⛔ THE TABLE FORMAT IS NOT A CONDITION-NAME FORMAT. The grammar admits every VALUE format
    /// through one rule, so <c>88 C VALUE 1 FROM (1)</c> parses (the literals sit in
    /// the table phrase, never in a valueItem). The entry is refused and binds no value: the refusal ends the compilation before any statement
    /// that names the condition is emitted. Before COBOL-2002 the table format does not exist and its edition gate
    /// (COBOL0900, value-table-format-2002) is the one refusal.</para></summary>
    private void BindValues(Core.ValueClauseContext value, Core.ValidateValidPhraseContext? validPhrase, Condition88 cond, string subject)
    {
        if (value.valueClauseTablePhrase() is { Length: > 0 })
        {
            if (ConstructRegistry.IsAvailable(Edition.Edition, Constructs.ValueTableFormat2002))
                Edition.Error(DiagnosticCatalog.ValueTableFormatOnConditionName,
                    subject + $": the VALUE clause is written in the table format (literal FROM (subscripts) "
                    + "[TO (subscripts)]), which describes the initial value of table elements; "
                    + Edition.Edition.Cite(
                        "",   // unreachable: the table format's edition gate refuses it below COBOL-2002
                        "a condition-name entry is \"88 condition-name-1 value-clause\", \"where value-clause is described in "
                            + "13.18.63, VALUE clause (condition-name format)\" (ISO §2023:13.16.2)",
                        y2002: "\"Formats 1 and 2 shall not be specified in a condition-name entry\" (ISO §2002:13.16.61.2 SR9)",
                        y2014: "\"Formats 1 and 2 shall not be specified in a condition-name entry\" (ISO §2014:13.18.63.2 SR10)"));
            return;
        }
        // Format 3 prints `{ VALUE IS | VALUES ARE }`; Format 5 detaches the connective entirely
        // (its [IS/ARE] bracket sits before INVALID/VALID), with its own pairing rule.
        if (validPhrase is null)
            _d.ValueClauses.CheckValueConnective(value, pairedConnective: true, subject);
        else
            CheckContentEntryConnective(value, validPhrase, subject);
        // `[ IN alphabet-name-1 ]`, IN optional — decided BEFORE the operand loop,
        // because with IN omitted the parser has handed the word in AS the last operand.
        var (alphaWord, alphaOperand, highWord) = _d.ValueOperands.RangeAlphabetPhraseOf(value);
        foreach (var item in value.valueItem())
        {
            // The clause's last operand is the one the phrase may have been read into: it is named by the word without the phrase.
            var lastWord = item == value.valueItem()[^1] ? highWord : null;
            // Numeric operands normalize to dot-decimal form (DECIMAL-POINT IS COMMA, ISO §2023:12.3.7.4 GR14a).
            if (item.valueClauseRange() is { } range) BindRange(range, lastWord, cond, subject);
            else
                foreach (var operand in item.valueClauseOperand())
                    if (operand != alphaOperand) BindLiteral(operand, operand == item.valueClauseOperand()[^1] ? lastWord : null, cond, subject);   // alphabet-name-1 is no literal-2
        }
        if (alphaWord is not null) BindRangeAlphabet(alphaWord, value.valueItem().Any(i => i.valueClauseRange() is not null), cond, subject);
        // §2023:13.18.63.3 SR26 — every THROUGH pair ascends, in the sequence cond.Collation (just resolved)
        // names. Before literal-4, whose SR27 screen reads the same ordering.
        _d.ConditionValues.CheckRangesAscending(cond, cond.Parent, subject, contentEntry: validPhrase is not null);
        // literal-4 LAST, because the phrase is written last (§2023:13.18.63.2 format 3 prints
        // `[ WHEN SET TO FALSE IS literal-4 ]` on the line after the operand list), and AFTER the
        // alphabet because §2023:13.18.63.3 SR27b weighs literal-4 against the ranges in the sequence
        // §2023:14.7.8 GR2 gives them, which `cond.Collation` is what names.
        if (validPhrase is null) BindFalsePhraseOperand(value, cond.Parent, cond);
        else if (value.valueClauseFalsePhrase() is { } falsePhrase)
        {
            // Format 5 prints no FALSE phrase (§2002:13.16.61.1): the phrase is format 3's, and an entry writing both is neither.
            using var at = Edition.At(falsePhrase);
            Edition.Error(DiagnosticCatalog.ContentValidationRule, subject + ": the WHEN SET TO FALSE phrase belongs to the "
                + "condition-name format of the VALUE clause, and the content-validation-entry format, written with the VALID or "
                + $"INVALID phrase, has none ({Edition.Edition.CiteRuleFrom2002("§2002:13.16.61.1", "§2023:13.18.63.2", y2014: "§2014:13.18.63.1")})");
        }
    }

    /// <summary>One <c>literal-2 THROUGH literal-3</c> pair.</summary>
    private void BindRange(Core.ValueClauseRangeContext range, WrittenReference? highWord, Condition88 cond, string subject)
    {
        var parent = cond.Parent;
        // §2023:13.18.63.3 SR29: THROUGH shall not be specified for a boolean conditional
        // variable — "If the category of the subject of the entry is boolean, the THROUGH
        // phrase shall not be specified" (0898). That is the ONLY category THROUGH is
        // banned for.
        // ⛔ THERE IS NO NATIONAL STAGE HERE: a national THROUGH range is not refused.
        // A COBOL0899 "recognized but not yet implemented"
        // over a national THROUGH range would be wrong on the citation §2023:13.18.63.3 SR31 — but SR31 says
        // "Alphabet-name-1 may be specified only when the literals specified in the THROUGH
        // phrase are of class alphanumeric or national", which governs WHEN the
        // IN alphabet-name-1 phrase may be written and never makes the range
        // unimplementable. §2023:14.7.8 GR2 is the rule that actually governs the range —
        // "When the range of values is defined by alphanumeric or national literals, the
        // range of values depends on the collating sequence used for evaluation of the
        // range" — and ConditionRenderer renders exactly that through
        // __COLLATE_NAT. Under
        // ALPHABET REV-NAT FOR NATIONAL IS N"ABC" and its inverted control N"CBA": the
        // elementary PIC N(3) subject and its GROUP-USAGE NATIONAL twin both answer Y and
        // both flip to N under the inverted alphabet, so the national program collating
        // sequence is genuinely consulted. A stage refusing it would refuse conforming source the
        // compiler implements. (The IN alphabet-name-1 phrase itself is a separate
        // construct and is not claimed here.)
        // ⛔ EVERY guard in this method reads the ONE category reader, DataItem.OperandPic —
        // an elementary item's own PICTURE, a bit / national GROUP's §2023:13.18.29.4 GR1b/GR2b
        // as-if PICTURE (1(m) / N(m)) — never raw `Pic`, which is NULL for every group.
        // §2023:8.8.4.2.1 makes the antecedent real, not hypothetical: "A national group item or a
        // bit group item shall be treated as an elementary national data item or an
        // elementary bit data item, respectively", and §2023:13.18.63.3 SR10 (reached from Format 3
        // by SR24) speaks by name of "the VALUE clause of a bit group item". Reading `Pic`
        // would drop every one of these screens on a group subject, so an 8-bit literal on a
        // 4-bit group would compile AND RUN and a national THROUGH range would slip through to codegen
        // and be weighed on the ALPHANUMERIC table (the binder
        // and codegen halves of ONE rule). An ORDINARY (alphanumeric) group
        // has no as-if PICTURE either, so it takes no category screen.
        if (parent.OperandPic is { Category: PicCategory.Boolean })
            Edition.Error(DiagnosticCatalog.BooleanConditionNameThrough, subject + $": THROUGH may not be "
                + "specified when the conditional variable is boolean (ISO §2023:13.18.63.3 SR29)");
        // Fold ONCE per operand (a §2023:8.8.3 concat folds here; RawValueOperandText) so the
        // category check and the stored value see the same text without double diagnostics.
        // NULL = the operand is not a literal position at all and has been reported;
        // the range binds nothing rather than storing a raw word.
        string? rawLo = _d.ValueOperands.RawValueOperandText(range.valueClauseOperand(0), subject);
        string? rawHi = _d.ValueOperands.RawValueOperandText(range.valueClauseOperand(1), subject, word: highWord);
        if (rawLo is null || rawHi is null) return;
        // ⛔ NATIONAL IS NOT EXCLUDED FROM THE CATEGORY FUNNEL, and that is half of the
        // national THROUGH rule rather than an afterthought: a national range kept
        // away from this screen
        // would be an UNDER-REJECTION — `88 X VALUE "AAA" THRU "CCC"` on a
        // PIC N(3) subject, which §2023:13.18.63.3 SR5 requires to be national literals. Only
        // BOOLEAN stays excluded, because SR29 has already refused the phrase outright above
        // and a second diagnostic on the same entry would be noise.
        if (parent.OperandPic is { Category: not PicCategory.Boolean } rp)
        {
            // §2023:13.18.63.3 SR4/SR5/SR24→SR10: the VALUE literals' CATEGORY must match the
            // conditional variable's — the SAME funnel the item-entry VALUE uses. Their SIZE
            // sentences do not reach a condition-name subject, which is why the subject is
            // ValueSubject.ForConditionName, which carries the conditional variable's size only at 85
            // (the derivation is on that factory).
            (rawLo, rawHi) = _d.ValueLiterals.ScreenRangeLiterals(rp, rawLo, rawHi, subject,
                ValueSubject.ForConditionName(rp, Edition.Edition));
        }
        cond.Values.Add((rawLo, rawHi));
    }

    /// <summary>One <c>literal-2</c> that is no end of a range.</summary>
    private void BindLiteral(Core.ValueClauseOperandContext op, WrittenReference? word, Condition88 cond, string subject)
    {
        var parent = cond.Parent;
        // §2023:13.18.63.3 SR4/SR5/SR24→SR10 (both directions): an N"…"/B"…" literal seeds
        // only its own category, and a national/boolean conditional variable takes only
        // its own literal form — the ONE canonical checker (0898 band). A bit /
        // national GROUP parent funnels here too, through its §2023:13.18.29.4 GR1b/GR2b as-if
        // PICTURE; an ORDINARY (alphanumeric) group has neither a
        // PICTURE nor an as-if one and takes no category screen — that leg is §2023:8.8.4.2.1's
        // "treated as an elementary alphanumeric data item", which any alphanumeric
        // literal already satisfies.
        // Fold ONCE (a §2023:8.8.3 concat folds in RawValueOperandText) so the category
        // check and the stored value share one text without double diagnostics.
        // NULL = a non-literal operand, already reported.
        if (_d.ValueOperands.RawValueOperandText(op, subject, word: word) is not { } raw) return;
        if (parent.OperandPic is { } sp)
            raw = _d.ValueLiterals.ScreenValueLiteral(sp, raw, subject,
                ValueSubject.ForConditionName(sp, Edition.Edition));
        cond.Values.Add((raw, null));
    }

    /// <summary>The <c>[ IN alphabet-name-1 ]</c> phrase. <paramref name="writesThrough"/> is whether the clause writes a THROUGH phrase, read from the source and not from the
    /// values bound: a range whose operand was refused is in no value set, and the clause writes it all the same.</summary>
    private void BindRangeAlphabet(Antlr4.Runtime.ParserRuleContext alphaWord, bool writesThrough, Condition88 cond, string subject)
    {
        var parent = cond.Parent;
        // `[ IN alphabet-name-1 ]` — printed AFTER the repeated literal group and BEFORE the
        // `[ WHEN SET TO FALSE … ]` line, so it is resolved here, between the two. ONE alphabet
        // governs the whole VALUE set (the bracket stands outside the group's ellipsis), and it is
        // §2023:14.7.8 GR2's collating sequence for every THRU range in it.
        // ⛔ IT IS NOT PARSED AND DROPPED — that would be a SILENT WRONG ANSWER: under
        // `ALPHABET AL IS "ZYXW…A"`, `88 X VALUE "M" THRU "A" IN AL` would answer NO for the value "C"
        // that AL's ordering puts inside the range, because the range would be weighed natively.
        // The resolution is the SAME one EVALUATE's range-expression takes, because
        // §2023:14.7.8 opens by governing both clauses in one sentence.
        // ⛔ THE SCREENS RUN ONLY WHEN THE CLAUSE ACTUALLY WRITES A THROUGH PHRASE, because that is
        // what SR31 is a rule ABOUT: "Alphabet-name-1 may be specified only when the literals
        // specified in THE THROUGH PHRASE are of class alphanumeric or national." Over a value list
        // with no range the phrase governs nothing — the singletons are compared by §2023:8.8.4.5.3 GR2's
        // ordinary relation rules under the PROGRAM collating sequence — so it is inert, not
        // erroneous. Keying the screen on the conditional VARIABLE alone instead refused
        // `88 CN-ORDER VALUE 1 IN AL1 WHEN SET TO FALSE 0`, conforming source this corpus already
        // pins (conformance-suite/cases/13.18.63-VALUE/pb695_value_false_optional_words), on a rule that says nothing
        // about it. The class read is still the variable's, which §2023:13.18.63.3 SR4/SR5 make the
        // literals' own class.
        string alphaName = alphaWord.GetText();
        string alphaNameWritten = WrittenSource.Of(alphaWord, "");
        if (!writesThrough)
        {
            if (_d.SpecialNames.IsAlphabetName(alphaName)) _d.SpecialNames.GateRangeAlphabetPhrase(subject);
            Edition.Error(DiagnosticCatalog.ValueAlphabetWithoutThrough, subject
                + $": alphabet-name '{alphaNameWritten}' is written with no THROUGH phrase in "
                + "the clause, so there are no \"literals specified in the THROUGH phrase\" for "
                + "it to order (ISO §2023:13.18.63.3 SR31)");
        }
        else
        {
            cond.Collation = _d.SpecialNames.TryResolveRangeAlphabet(alphaWord!,
                CollatingSelection.ForComparison(parent.OperandPic?.Category, parent.OperandPic?.Category),
                subject);
            cond.CollationRefused = cond.Collation is null;
        }
    }

    /// <summary>Screen <c>[ WHEN SET TO FALSE IS literal-4 ]</c> — Format 3's SECOND literal position (ISO
    /// §2023:13.18.63.2 format 3) — through THE SAME literal-position chokepoint every other VALUE operand takes.
    /// <para>The grammar writes this operand as <c>valueClauseOperand</c>; the narrow <c>literal</c> rule would reject the two word spellings a
    /// literal position admits: <c>88 CN VALUE 1 WHEN SET TO FALSE IS K</c> with K a constant-name (§2023:13.10.3 SR2
    /// — "constant-name-1 may be used anywhere that a format specifies a literal") and the
    /// symbolic-character-1 figurative (§2023:8.3.3.6.2 format 7) both die COBOL0001 + COBOL0309. Widening the
    /// operand to <c>valueClauseOperand</c> without this screen would re-open the non-literal sink on literal-4,
    /// so the widening and the screen are ONE change.</para>
    /// <para>The CATEGORY screen is the ALL-FORMATS one, and it reaches literal-4 by its own words: §2023:13.18.63.3
    /// SR2/SR4/SR5 speak of "all literals in the VALUE clause" / "literals in the VALUE clause", not of
    /// literal-1 or literal-2, so literal-4 takes the conditional variable's category exactly as literal-2 does.
    /// The subject is <c>ValueSubject.ForConditionName</c> for the same reason: those rules'
    /// SIZE sentences name an elementary or group item as the VALUE bearer and do not reach a Format-3
    /// subject.</para>
    /// <para>⛔ THE SCREENED VALUE IS STORED, NOT DROPPED. The reasoning that <c>SET condition-name TO FALSE</c> is unimplemented so "a field here would be a lookup
    /// nothing reads" has the causality backwards: <see cref="Condition88.FalseValue"/> not existing would be
    /// WHY §2023:13.18.63.4 GR20 could not be implemented and WHY §2023:13.18.63.3 SR27 would have nothing to compare. Binding the
    /// operand is one change; SR27 below and the SET store in <c>SetEmitter</c> are its two consequences.</para></summary>
    private void BindFalsePhraseOperand(Core.ValueClauseContext value, DataItem parent, Condition88 cond)
    {
        if (value.valueClauseFalsePhrase()?.valueClauseOperand() is not { } falseOp) return;
        string where = $"condition-name '{cond.DisplayName}'{Condition88.FalsePhraseSubject}";
        // NULL = not a literal position at all, already reported at the ONE report.
        if (_d.ValueOperands.RawValueOperandText(falseOp, where) is not { } raw) return;
        if (parent.OperandPic is { } fp)
            raw = _d.ValueLiterals.ScreenValueLiteral(fp, raw, where, ValueSubject.ForConditionName(fp, Edition.Edition));
        cond.FalseValue = raw;
        _d.ConditionValues.CheckFalseValueDistinct(cond, parent, where);
    }

    /// <summary>The connectives of a content-validation entry, the VALUE clause's format 5. It prints <c>{ VALUE | VALUES }</c>
    /// with no connective after the word, and <c>[ IS | ARE ]</c> before <c>{ INVALID | VALID }</c>, with the rule "If the word
    /// VALUE is specified, the word IS may be specified. If the word VALUES is specified, the word ARE may be specified".</summary>
    private void CheckContentEntryConnective(Core.ValueClauseContext value, Core.ValidateValidPhraseContext phrase, string where)
    {
        bool values = value.VALUES() is not null;
        string word = values ? "VALUES" : "VALUE";
        string? written = value.IS() is not null ? $"{word} IS"
            : value.ARE() is not null ? $"{word} ARE"
            : values && phrase.IS() is not null ? "VALUES ... IS"
            : !values && phrase.ARE() is not null ? "VALUE ... ARE"
            : null;
        if (written is null) return;
        Edition.Error(DiagnosticCatalog.ValueConnectiveNotPrinted, $"{where}: the VALUE clause is written '{written}', which the "
            + "content-validation format does not print: it writes no connective after VALUE or VALUES, and before VALID or INVALID "
            + "the word IS may follow VALUE and the word ARE may follow VALUES ("
            + Edition.Edition.CiteRuleFrom2002("§2002:13.16.61.2 SR29", "§2023:13.18.63.3 SR39", y2014: "§2014:13.18.63.2 SR32") + ")");
    }
}
