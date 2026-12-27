// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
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
/// recorded here, where source order is the fact, and adjudicated once the forest is complete, because four of SR24's eight exclusions ask about
/// the conditional variable's subordinates, which are written after the 88. The recorded list also carries what the forest cannot: a level-66
/// alias, and an association with no item at all.</para>
/// </summary>
internal sealed class ConditionNameEntryBinder(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>Record one condition-name → conditional-variable association for
    /// <see cref="Passes.CheckConditionNameAssociationsPass.Run"/>. Called for every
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
            Edition.Error(DiagnosticArms.TypeEntryFollowedBySubordinate.DataDescriptionEntrySpecifiesTypeClause, entry);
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
            _d.ClauseSyntax.AddContentEntry(parent, new ContentValidationEntry(cond, validPhrase.VALID() is not null, validPhrase.condition()));
        if (name is null) return;   // a format-4 entry that writes no condition-name names no condition (§2023:13.16.2)
        parent.Own88s.Add(cond);   // the item owns its 88s (source of truth; lets CloneItem carry a TYPEDEF's 88s)
        Symbols.ConditionNames.EnterConditionName(cond);
        if (registerGlobal)
        {
            _d.Words.DeclareUserWord(name, UserWordKind.ConditionName);   // §2023:8.3.2.2: the one declaration funnel
            _d.RegisterCondition(cond);
        }
    }

    /// <summary>The value set of a level-88 entry's VALUE clause, in the order the clause writes its parts, so the diagnostics of a malformed
    /// entry come out in source order: the literals and ranges, <c>IN alphabet-name-1</c>, <c>WHEN SET TO FALSE</c>.
    /// <para>The table format is not a condition-name format. The grammar admits every VALUE format
    /// through one rule, so <c>88 C VALUE 1 FROM (1)</c> parses (the literals sit in
    /// the table phrase, never in a valueItem). The entry is refused and binds no value: the refusal ends the compilation before any statement
    /// that names the condition is emitted. Before COBOL-2002 the table format does not exist and its edition gate
    /// (COBOL0900, value-table-format-2002) is the one refusal.</para></summary>
    private void BindValues(Core.ValueClauseContext value, Core.ValidateValidPhraseContext? validPhrase, Condition88 cond, string subject)
    {
        if (value.valueClauseTablePhrase() is { Length: > 0 })
        {
            // Below COBOL-2002 the table format's edition gate is the one refusal, so this one is reported only where the format exists.
            if (ConstructRegistry.IsAvailable(Edition.Edition, Constructs.ValueTableFormat2002))
                Edition.Error(DiagnosticArms.ValueTableFormatOnConditionName.ValueClauseWrittenTableFormatLiteral, subject);
            return;
        }
        // Format 3 prints `{ VALUE IS | VALUES ARE }`; Format 5 detaches the connective entirely
        // (its [IS/ARE] bracket sits before INVALID/VALID), with its own pairing rule.
        if (validPhrase is null)
            _d.ValueClauses.CheckValueConnective(value, pairedConnective: true, subject);
        else
            CheckContentEntryConnective(value, validPhrase, subject);
        // `[ IN alphabet-name-1 ]`, IN optional: decided BEFORE the operand loop,
        // because with IN omitted the parser has handed the word in AS the last operand.
        var (alphaWord, alphaOperand, highWord) = _d.ValueOperands.RangeAlphabetPhraseOf(value);
        var items = value.valueItem();
        foreach (var item in items)
        {
            // The clause's last operand is the one the phrase may have been read into: it is named by the word without the phrase.
            var lastWord = item == items[^1] ? highWord : null;
            // Numeric operands normalize to dot-decimal form (DECIMAL-POINT IS COMMA, ISO §2023:12.3.7.4 GR14a).
            if (item.valueClauseRange() is { } range) BindRange(range, lastWord, cond, subject);
            else
            {
                var operands = item.valueClauseOperand();
                foreach (var operand in operands)
                    if (operand != alphaOperand) BindLiteral(operand, operand == operands[^1] ? lastWord : null, cond, subject);   // alphabet-name-1 is no literal-2
            }
        }
        if (alphaWord is not null) BindRangeAlphabet(alphaWord, value.valueItem().Any(i => i.valueClauseRange() is not null), cond, subject);
        // §2023:13.18.63.3 SR26: every THROUGH pair ascends, in the sequence cond.Collation (just resolved)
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
            Edition.Error(DiagnosticArms.ContentValidationRule.WhenSetFalsePhraseBelongsCondition, subject);
        }
    }

    /// <summary>One <c>literal-2 THROUGH literal-3</c> pair.</summary>
    private void BindRange(Core.ValueClauseRangeContext range, WrittenReference? highWord, Condition88 cond, string subject)
    {
        var parent = cond.Parent;
        // §2023:13.18.63.3 SR29: THROUGH shall not be specified for a boolean conditional
        // variable, "If the category of the subject of the entry is boolean, the THROUGH
        // phrase shall not be specified" (0898). That is the ONLY category THROUGH is
        // banned for.
        // A national THROUGH range is not refused. §2023:13.18.63.3 SR31, "Alphabet-name-1 may be specified only when
        // the literals specified in the THROUGH phrase are of class alphanumeric or national", governs when the
        // IN alphabet-name-1 phrase may be written and does not restrict the range itself. §2023:14.7.8 GR2 governs
        // the range: "When the range of values is defined by alphanumeric or national literals, the range of values
        // depends on the collating sequence used for evaluation of the range", and the generated condition evaluates
        // a national range in the national program collating sequence, for an elementary national item and for a
        // national group alike. (The IN alphabet-name-1 phrase is a separate construct, bound by BindRangeAlphabet.)
        // Every guard in this method reads the one category reader, DataItem.OperandPic: an elementary item's own
        // PICTURE, or a bit or national group's §2023:13.18.29.4 GR1b/GR2b as-if PICTURE (1(m) or N(m)), never the raw
        // `Pic`, which is null for every group. §2023:8.8.4.2.1 says "A national group item or a bit group item shall
        // be treated as an elementary national data item or an elementary bit data item, respectively", and
        // §2023:13.18.63.3 SR10 (reached from Format 3 by SR24) speaks by name of "the VALUE clause of a bit group
        // item". Reading `Pic` would skip these screens on a group subject: an 8-bit literal on a 4-bit group would
        // compile and run, and a national group's range would be weighed with the alphanumeric sequence. An ordinary
        // (alphanumeric) group has no as-if PICTURE either, so it takes no category screen.
        if (parent.OperandPic is { Category: PicCategory.Boolean })
            Edition.Error(DiagnosticArms.BooleanConditionNameThrough.ThroughMayNotSpecifiedWhenConditional, subject);
        // Fold once per operand (a §2023:8.8.3 concat folds here; RawValueOperandText) so the
        // category check and the stored value see the same text without double diagnostics.
        // Null means the operand is not a literal at all and has been reported;
        // the range binds nothing rather than storing a raw word.
        string? rawLo = _d.ValueOperands.RawValueOperandText(range.valueClauseOperand(0), subject);
        string? rawHi = _d.ValueOperands.RawValueOperandText(range.valueClauseOperand(1), subject, word: highWord);
        if (rawLo is null || rawHi is null) return;
        // National ranges take the category screen too: without it `88 X VALUE "AAA" THRU "CCC"` on a
        // PIC N(3) subject would be accepted, though §2023:13.18.63.3 SR5 requires national literals there. Only
        // boolean is excluded, because SR29 has already refused the phrase outright above
        // and a second diagnostic on the same entry would be noise.
        if (parent.OperandPic is { Category: not PicCategory.Boolean } rp)
        {
            // §2023:13.18.63.3 SR4/SR5/SR24→SR10: the VALUE literals' category must match the
            // conditional variable's, the same funnel the item-entry VALUE uses. Their SIZE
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
        // its own literal form, the one canonical checker (0898 band). A bit /
        // national GROUP parent funnels here too, through its §2023:13.18.29.4 GR1b/GR2b as-if
        // PICTURE; an ordinary (alphanumeric) group has neither a
        // PICTURE nor an as-if one and takes no category screen, that leg is §2023:8.8.4.2.1's
        // "treated as an elementary alphanumeric data item", which any alphanumeric
        // literal already satisfies.
        // Fold once (a §2023:8.8.3 concat folds in RawValueOperandText) so the category
        // check and the stored value share one text without double diagnostics.
        // Null means a non-literal operand, already reported.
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
        // `[ IN alphabet-name-1 ]` - printed AFTER the repeated literal group and BEFORE the
        // `[ WHEN SET TO FALSE … ]` line, so it is resolved here, between the two. One alphabet
        // governs the whole VALUE set (the bracket stands outside the group's ellipsis), and it is
        // §2023:14.7.8 GR2's collating sequence for every THRU range in it.
        // It is not parsed and dropped, that would be a silent wrong answer: under
        // `ALPHABET AL IS "ZYXW…A"`, `88 X VALUE "M" THRU "A" IN AL` would answer no for the value "C"
        // that AL's ordering puts inside the range, because the range would be weighed natively.
        // The resolution is the same one EVALUATE's range-expression takes, because
        // §2023:14.7.8 opens by governing both clauses in one sentence.
        // The screens run only when the clause actually writes a through phrase, because that is
        // what SR31 is a rule about: "Alphabet-name-1 may be specified only when the literals
        // specified in THE THROUGH PHRASE are of class alphanumeric or national." Without a through phrase the
        // class of the conditional variable does not matter to the clause: the branch below reports the alphabet
        // as written without a THROUGH phrase and applies no class rule. Where there is one, the class read is the
        // variable's, which §2023:13.18.63.3 SR4/SR5 make the literals' own class.
        string alphaName = alphaWord.GetText();
        string alphaNameWritten = WrittenSource.Of(alphaWord, "");
        if (!writesThrough)
        {
            if (_d.SpecialNames.IsAlphabetName(alphaName)) _d.SpecialNames.GateRangeAlphabetPhrase(subject);
            Edition.Error(DiagnosticArms.ValueAlphabetWithoutThrough.AlphabetNameWrittenNoThroughPhrase, subject, alphaNameWritten);
        }
        else
        {
            cond.Collation = _d.SpecialNames.TryResolveRangeAlphabet(alphaWord!,
                CollatingSelection.ForComparison(parent.OperandPic?.Category, parent.OperandPic?.Category),
                subject);
            cond.CollationRefused = cond.Collation is null;
        }
    }

    /// <summary>Screen <c>[ WHEN SET TO FALSE IS literal-4 ]</c>, Format 3's second literal position (ISO
    /// §2023:13.18.63.2 format 3), through the same literal-position chokepoint every other VALUE operand takes.
    /// <para>The grammar writes this operand as <c>valueClauseOperand</c>; the narrow <c>literal</c> rule would reject the two word spellings a
    /// literal position admits: <c>88 CN VALUE 1 WHEN SET TO FALSE IS K</c> with K a constant-name (§2023:13.10.3 SR2,
    /// "constant-name-1 may be used anywhere that a format specifies a literal") and the
    /// symbolic-character-1 figurative (§2023:8.3.3.6.2 format 7) would both be syntax errors under it. The wider
    /// <c>valueClauseOperand</c> also parses non-literals, so it depends on this screen.</para>
    /// <para>The category screen is the all-formats one, and it reaches literal-4 by its own words: §2023:13.18.63.3
    /// SR2/SR4/SR5 speak of "all literals in the VALUE clause" / "literals in the VALUE clause", not of
    /// literal-1 or literal-2, so literal-4 takes the conditional variable's category exactly as literal-2 does.
    /// The subject is <c>ValueSubject.ForConditionName</c> for the same reason: those rules'
    /// size sentences name an elementary or group item as the VALUE bearer and do not reach a Format-3
    /// subject.</para>
    /// <para>The screened value is stored in <see cref="Condition88.FalseValue"/>. It has two readers: the §2023:13.18.63.3 SR27
    /// comparison below, and the store of <c>SET condition-name TO FALSE</c> in <c>SetEmitter</c>
    /// (§2023:13.18.63.4 GR20).</para></summary>
    private void BindFalsePhraseOperand(Core.ValueClauseContext value, DataItem parent, Condition88 cond)
    {
        if (value.valueClauseFalsePhrase()?.valueClauseOperand() is not { } falseOp) return;
        string where = $"condition-name '{cond.DisplayName}'{Condition88.FalsePhraseSubject}";
        // Null means the operand is not a literal at all, already reported.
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
        Edition.Error(DiagnosticArms.ValueConnectiveNotPrinted.ValueClauseWrittenContentValidationFormat, where, written);
    }
}
