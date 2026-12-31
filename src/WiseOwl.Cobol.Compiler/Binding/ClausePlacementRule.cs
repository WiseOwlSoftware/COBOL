// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One placement rule, transcribed from its sentence. <see cref="Clauses"/> is the subject set (every
/// clause the sentence restricts), <see cref="Rule"/> the citation and <see cref="Sentence"/> the rule's own
/// words, which is what the diagnostic quotes. <see cref="TypeDeclarationInAnySection"/> is §2023:13.18.22.3 SR1's
/// third residence: "in level 1 type declarations", which names no section. <see cref="Levels"/> is the level-number
/// set a <see cref="ClausePlacementKind.NotAtLevel"/> rule forbids; it is stated whole as the sentence states it, so
/// a level the entry binder never sees here (66 and 88 are RENAMES and condition-name entries) is still in the row.
/// <see cref="ResidenceLevels"/> is the opposite set: the level-numbers a <see cref="ClausePlacementKind.Residence"/>
/// rule admits; null is level 1 alone, which is what every residence sentence says but §2023:13.16.3 SR16's ("The level
/// number of such data description entries shall be 1 or 77").</summary>
internal sealed record ClausePlacementRule(
    DataClauseKind Clauses, ClausePlacementKind Kind, string Rule, string Sentence, DiagnosticDescriptor Code,
    string Rule2002, string Rule2014,
    DataClauseKind Excluded = DataClauseKind.None, EntrySections Sections = EntrySections.None,
    bool TypeDeclarationInAnySection = false, IReadOnlyList<int>? Levels = null,
    IReadOnlyList<int>? ResidenceLevels = null, string? Rule1985 = null, string? Sentence1985 = null,
    string? Sentence2002 = null, string? Sentence2014 = null, RelaxedRule? Relaxed = null)
{
    /// <summary>The clauses beside which <see cref="Relaxed"/> does not describe the entry, so the refusal stands in every mode.</summary>
    public DataClauseKind StrictBeside { get; init; }

    /// <summary>The sections in which the refusal stands in every mode.</summary>
    public EntrySections StrictIn { get; init; }

    /// <summary>The rule's citation in the edition in force: <see cref="Rule1985"/> at COBOL-85
    /// where ANSI X3.23-1985 states the rule, <see cref="Rule2002"/> and <see cref="Rule2014"/> in those editions' numbering,
    /// else <see cref="Rule"/>.</summary>
    public string RuleIn(WiseOwl.Cobol.Editions.EditionInfo edition) =>
        edition.Cite(Rule1985 ?? Rule, Rule, y2002: Rule2002, y2014: Rule2014);

    /// <summary>The rule's own words in the edition in force: the 1985 sentence at COBOL-85 where the row carries one, and the
    /// 2002 or 2014 sentence where that edition words the rule otherwise than 2023 (null: 2023's words, which a 2014 row with a
    /// 2002 sentence of its own must then repeat).</summary>
    public string SentenceIn(WiseOwl.Cobol.Editions.EditionInfo edition) =>
        edition.Cite(Sentence1985 ?? Sentence, Sentence, y2002: Sentence2002 ?? Sentence, y2014: Sentence2014 ?? Sentence);

    /// <summary>Why an entry with the clauses <paramref name="present"/> breaks this row, in words for the diagnostic, or null
    /// when it does not. The clauses are the written ones for <c>EntryClausePlacement.ScreenClausePlacement</c>, and the ones the entry has
    /// once a TYPE or SAME AS clause has composed it for <c>TypeExpansion.RefusesComposedExternal</c>. An
    /// <see cref="ClausePlacementKind.ElementaryOnly"/> row is asked of the finished forest, so it has no fault here.</summary>
    public string? Fault(DataClauseKind present, int level, bool isFiller, EntrySection? section) => Kind switch
    {
        // Level 77 is not level 1: §2023:13.16.3 SR1 lists them as distinct level-numbers, and a residence
        // sentence admits 77 only where it says so (SR16, the row's ResidenceLevels).
        ClausePlacementKind.Residence => ResidenceFault(level, section, (present & DataClauseKind.Typedef) != 0),
        ClausePlacementKind.NotAtLevel when Levels!.Contains(level) => $"this entry's level-number is {level:00}",
        ClausePlacementKind.DataNameRequired when isFiller =>
            "this entry has no data-name (the FILLER format of the entry-name clause, written or implied)",
        ClausePlacementKind.NotWith when (present & Excluded) is var bad && bad != DataClauseKind.None =>
            $"this entry also specifies {DataClauseKinds.Name(bad)}",
        _ => null,
    };

    /// <summary>Why an entry at <paramref name="level"/> in <paramref name="section"/> breaks this
    /// <see cref="ClausePlacementKind.Residence"/> row, in words for the diagnostic, or null when it does not.
    /// The one residence test: <c>EntryClausePlacement.ScreenClausePlacement</c> asks it of a written clause and
    /// <c>TypeExpansion.ScreenComposedBased</c> of a BASED clause a TYPE or SAME AS clause composed into the entry, so
    /// the two arms cannot hold different halves of one sentence (SR16's level half and its section half are both
    /// asked here). <paramref name="section"/> is null for an entry no section describes (a compiler temporary).</summary>
    public string? ResidenceFault(int level, EntrySection? section, bool isTypeDeclaration)
    {
        if (ResidenceLevels is { } admitted ? !admitted.Contains(level) : level != 1)
            return $"this entry's level-number is {level:00}";
        if (section is { } s && (Sections & (EntrySections)(1 << (int)s)) == 0
            && !(TypeDeclarationInAnySection && isTypeDeclaration))
            return $"this entry is in the {s.Words()}";
        return null;
    }
}
