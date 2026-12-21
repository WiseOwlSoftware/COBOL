// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One WRITTEN level-88 entry and the entry it immediately follows (ISO §2023:13.16.3 SR24's own subject), captured at
/// bind time because SOURCE ORDER is a fact only <c>BindEntries</c> has. <paramref name="Variable"/> null = the 88 follows no
/// entry describing a data item.</summary>
internal readonly record struct ConditionAssociation(string Name, DataItem? Variable, DiagnosticCursor At);

/// <summary>The validation clauses one data description entry wrote and the content-validation entries that follow it (the VALIDATE
/// facility, docs/rearchitecture/DESIGN-validate-facility.md section 6): DEFAULT and DESTINATION (§2002:13.16.16, §2002:13.16.17; stages one
/// and two, S2), CLASS (§2002:13.16.11) and the level-88 entries written in the content-validation format (§2002:13.16.61 format 5; both
/// stage three, S3), INVALID, PRESENT WHEN and VARYING (S4) and VALIDATE-STATUS (§2002:13.16.60; stage five, S5), captured at bind time as written: their operands are identifiers, literals, class words and conditions the PROCEDURE
/// phase resolves (<c>ValidateBinder.ScreenClauses</c>, before any statement binds), as a report SOURCE clause's are. A clause the entry did
/// not write is null; <see cref="ContentEntries"/> is empty when no format-4 entry (§2002:13.14.1) follows it.</summary>
internal sealed record ValidationClauses(DataItem Item, CobolParserCore.ValidateDefaultClauseContext? Default,
    CobolParserCore.ValidateDestinationClauseContext? Destination, CobolParserCore.ValidateClassClauseContext? Class)
{
    /// <summary>The content-validation entries whose conditional variable is <see cref="Item"/>, in the order written (§2002:13.16.61.3 GR23
    /// and GR24 take the union of each kind's sets).</summary>
    internal List<ContentValidationEntry> ContentEntries { get; } = [];

    /// <summary>The condition-1 of each INVALID clause the entry wrote, in the order written (§2002:13.16.29; the validation-clauses group repeats
    /// the clause, and §2002:14.8.46.3 GR6d joins several by OR). Empty when the entry wrote none.</summary>
    internal List<CobolParserCore.ConditionContext> Invalid { get; } = [];

    /// <summary>The condition-2 of the entry's PRESENT WHEN clause, format 2 (§2002:13.16.39; §2023:13.18.41): the VALIDATE statement processes the
    /// subject of the entry and its subordinates only where it is true (GR5). Null when the entry wrote none; the validation-clauses group brackets the
    /// clause once (§2023:13.16.2).</summary>
    internal CobolParserCore.ConditionContext? PresentWhen { get; init; }

    /// <summary>The entry's VARYING clause (§2002:13.16.62; §2023:13.18.64): the counters a VALIDATE statement establishes for each occurrence of the
    /// subject at each stage (GR3), which the clauses of the entry and of its subordinates may read (SR2). Null when the entry wrote none; the
    /// validation-clauses group brackets the clause once (§2023:13.16.2).</summary>
    internal CobolParserCore.ValidateVaryingClauseContext? Varying { get; init; }

    /// <summary>The entry's VALIDATE-STATUS clauses (§2002:13.16.60; §2023:13.18.62), in the order written: stage five of a VALIDATE statement applies
    /// them in that order until one takes effect (§2023:13.18.62.4 GR5). Empty when the entry wrote none; the validation-clauses group repeats the
    /// clause (§2023:13.16.2).</summary>
    internal List<CobolParserCore.ValidateStatusClauseContext> Status { get; } = [];
}

/// <summary>One level-88 entry written in the content-validation format (§2002:13.14.1 format 4; §2002:13.16.61 format 5): its value set as the
/// condition-name binder screened and bound it (<paramref name="Values"/>, whose name is empty for an entry that writes none), whether the
/// set is VALID or INVALID, and its WHEN phrase's condition-1, which each VALIDATE statement binds (GR22).</summary>
internal sealed record ContentValidationEntry(Condition88 Values, bool Valid, CobolParserCore.ConditionContext? When)
{
    /// <summary>The <c>{ INVALID | VALID } [ WHEN condition-1 ]</c> phrase of this entry's VALUE clause (§2023:13.18.63.2 format 5), or null when
    /// the entry is written in no content-validation format: the phrase that makes a level-88 entry a §2023:13.16.2 format 4 (validation) entry.</summary>
    internal static CobolParserCore.ValidateValidPhraseContext? PhraseOf(CobolParserCore.DataDescriptionEntryContext entry)
    {
        foreach (var c in entry.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause() ?? [])
            if (c.valueClause()?.validateValidPhrase() is { } phrase) return phrase;
        return null;
    }
}

/// <summary>
/// What the declaration walk recorded about the CLAUSES an entry's own source wrote, for the passes that screen them after the
/// forest is built (docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1)): a value slice of
/// <see cref="DataBindState"/> whose one writer is the data binder's entry walk (<c>BindEntries</c>, the clause-operand
/// capture), and which the screening passes only read (the §2023:8.4.2.2.1 SR4 lapsed type-declaration members it once held
/// are the symbol table's, <c>TypeNames.IndexLapsedTypeMembers</c>). Each fact is a question the post-forest passes cannot re-derive from the tree they hold: the
/// source order of a level-88, whether an entry WROTE a clause or only acquired it, which operand a capture already refused.
/// </summary>
public sealed class ClauseFacts
{
    private readonly HashSet<DataItem> _signClauseWritten = [];
    private readonly Dictionary<DataItem, CobolParserCore.DataReferenceContext> _sameAsWritten = new(ReferenceEqualityComparer.Instance);
    private readonly HashSet<DataItem> _valueClauseWritten = [];
    private readonly HashSet<string> _refusedClauseOperands = new(StringComparer.Ordinal);
    private readonly List<ConditionAssociation> _conditionAssociations = [];
    private readonly Dictionary<DataItem, ValidationClauses> _validationClauses = new(ReferenceEqualityComparer.Instance);
    private readonly List<ValidationClauses> _validationClauseOrder = [];

    /// <summary>The data description entries whose OWN source wrote a SIGN clause — the subjects §2023:13.18.52.3 SR1/SR2 speak
    /// about (a copy through a TYPE clause or a GR5-assumed ancestor clause is not one, so it is screened once where it is
    /// declared). Filled at entry bind; read once by <see cref="Passes.CheckSignClausesPass.Run"/>.</summary>
    internal IReadOnlySet<DataItem> SignClauseWritten => _signClauseWritten;

    /// <summary>The entries that WROTE a VALUE clause (data-item formats 1 and 2) — the subject of §2023:13.16.3 SR10, "The VALUE
    /// clause shall not be specified for data items of class index, message-tag, object, or pointer". Kept apart from
    /// <see cref="DataItem.RawValue"/> because a refused operand (`VALUE NULL`, COBOL2576) stores no value while the clause is
    /// still specified, and the acquired-usage arm is asked after the forest is built.</summary>
    internal IReadOnlySet<DataItem> ValueClauseWritten => _valueClauseWritten;

    /// <summary>Clause operands whose written shape <c>DataBinder.ScreenDataNameShape</c> already refused, keyed by their
    /// source text — read by the clause-operand resolvers so one fault draws one verdict. A written reference always contains a
    /// space or a parenthesis where a data-name cannot, so the key can never collide with a real one.</summary>
    internal IReadOnlySet<string> RefusedClauseOperands => _refusedClauseOperands;

    /// <summary>Every written level-88 and the entry it follows, in source order — read by
    /// <see cref="Passes.CheckConditionNameAssociationsPass.Run"/>.</summary>
    internal IReadOnlyList<ConditionAssociation> ConditionAssociations => _conditionAssociations;

    internal void RecordSignClauseWritten(DataItem item) => _signClauseWritten.Add(item);

    /// <summary>The SAME AS data-name-1 each entry wrote, as written: its COBOL-2002 subscripts, which any subscript form may write
    /// (<see cref="SubscriptedClauseOperand.DescribesOnly"/>), are screened by <c>TypeExpansion.ExpandSameAs</c> once data-name-1
    /// resolves. Filled at entry bind.</summary>
    internal void RecordSameAsWritten(DataItem item, CobolParserCore.DataReferenceContext written) => _sameAsWritten[item] = written;

    /// <summary>The SAME AS data-name-1 <paramref name="item"/> wrote (<see cref="RecordSameAsWritten"/>); null for an entry whose SAME AS
    /// clause was not written in its own declaration.</summary>
    internal CobolParserCore.DataReferenceContext? SameAsWritten(DataItem item) => _sameAsWritten.GetValueOrDefault(item);
    internal void RecordValueClauseWritten(DataItem item) => _valueClauseWritten.Add(item);
    internal void RecordRefusedClauseOperand(string written) => _refusedClauseOperands.Add(written);
    internal void RecordConditionAssociation(ConditionAssociation association) => _conditionAssociations.Add(association);

    /// <summary>The entries that wrote a validation clause or are followed by a content-validation entry, in definition order
    /// (<see cref="ValidationClauses"/>): filled at entry bind, read by the procedure phase, which screens every one once
    /// (<c>ValidateBinder.ScreenClauses</c>) and by each VALIDATE statement whose operand holds the entry.</summary>
    internal IReadOnlyList<ValidationClauses> ValidationClauseEntries => _validationClauseOrder;

    /// <summary>The validation clauses <paramref name="item"/>'s entry wrote and the content-validation entries that follow it, or null.</summary>
    internal ValidationClauses? ValidationClausesOf(DataItem item) => _validationClauses.GetValueOrDefault(item);

    internal void RecordValidationClauses(ValidationClauses clauses)
    {
        _validationClauses[clauses.Item] = clauses;
        _validationClauseOrder.Add(clauses);
    }

    /// <summary>Record a content-validation entry on its conditional variable <paramref name="variable"/>. The variable's own entry is bound
    /// before it (a level-88 entry follows the entry it is associated with), so its clauses are recorded already or not at all.</summary>
    internal void RecordContentEntry(DataItem variable, ContentValidationEntry entry)
    {
        if (ValidationClausesOf(variable) is not { } clauses) RecordValidationClauses(clauses = new ValidationClauses(variable, null, null, null));
        clauses.ContentEntries.Add(entry);
    }
}
