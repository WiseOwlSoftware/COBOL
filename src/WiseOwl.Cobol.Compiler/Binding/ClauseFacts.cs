// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One WRITTEN level-88 entry and the entry it immediately follows (ISO §2023:13.16.3 SR24's own subject), captured at
/// bind time because SOURCE ORDER is a fact only <c>BindEntries</c> has. <paramref name="Variable"/> null = the 88 follows no
/// entry describing a data item.</summary>
internal readonly record struct ConditionAssociation(string Name, DataItem? Variable, DiagnosticCursor At);

/// <summary>The validation clauses that describe one data item and the content-validation entries that follow its entry (the VALIDATE
/// facility, docs/rearchitecture/DESIGN-validate-facility.md section 6): the validation-clauses group of §2023:13.16.2 (§2002:13.14.1), captured
/// at bind time as written: their operands are identifiers, literals, class words and conditions the PROCEDURE phase resolves
/// (<c>ValidateBinder.ScreenClauses</c>, before any statement binds), as a report SOURCE clause's are.
/// <para>⛔ ONE LIST, <see cref="Written"/>. A clause of the group is an element of it and every named clause below is a reading of it, so the
/// TYPE and SAME AS copies (<see cref="Compose"/>; §2023:13.18.57.4 GR1 and §2023:13.18.49.4 GR1 exclude none of the group) carry the list
/// whole, and a clause the group gains is carried without being named here.</para></summary>
internal sealed class ValidationClauses(DataItem item, IReadOnlyList<ParserRuleContext> written)
{
    /// <summary>The subject the clauses describe.</summary>
    internal DataItem Item { get; } = item;

    /// <summary>Every clause of the validation-clauses group that describes <see cref="Item"/>, in the order written.</summary>
    internal IReadOnlyList<ParserRuleContext> Written { get; } = written;

    /// <summary>How many of the entry's own clauses precede its TYPE clause: where the clauses of type-name-1's description stand, "coded in
    /// place of the TYPE clause" (§2023:13.18.57.4 GR1). The order is observable: stage five applies an entry's VALIDATE-STATUS clauses "in
    /// the order in which they are specified" (§2023:13.18.62.4 GR5).</summary>
    internal int BeforeTypeClause { get; init; }

    /// <summary>The clauses a TYPE or SAME AS clause copied these from; null for the clauses of an entry that copied none.</summary>
    internal ValidationClauses? CopiedFrom { get; private init; }

    /// <summary>Whether <paramref name="clause"/> came with a copied description rather than from the subject's own entry.</summary>
    internal bool IsCopied(ParserRuleContext clause) => CopiedFrom?.Written.Contains(clause) ?? false;

    /// <summary>DEFAULT (§2002:13.16.16), stage one; null when no DEFAULT clause describes the item.</summary>
    internal CobolParserCore.ValidateDefaultClauseContext? Default => Once<CobolParserCore.ValidateDefaultClauseContext>();

    /// <summary>DESTINATION (§2002:13.16.17), stage two.</summary>
    internal CobolParserCore.ValidateDestinationClauseContext? Destination => Once<CobolParserCore.ValidateDestinationClauseContext>();

    /// <summary>CLASS (§2002:13.16.11), stage three.</summary>
    internal CobolParserCore.ValidateClassClauseContext? Class => Once<CobolParserCore.ValidateClassClauseContext>();

    /// <summary>The INVALID clauses, in the order written (§2002:13.16.29; the validation-clauses group repeats the clause, and
    /// §2002:14.8.46.3 GR6d joins several by OR).</summary>
    internal IReadOnlyList<CobolParserCore.ValidateInvalidClauseContext> Invalid => [.. Written.OfType<CobolParserCore.ValidateInvalidClauseContext>()];

    /// <summary>The PRESENT WHEN clause, format 2 (§2002:13.16.39; §2023:13.18.41): the VALIDATE statement processes the subject of the entry and
    /// its subordinates only where its condition-2 is true (GR5).</summary>
    internal CobolParserCore.ValidatePresentWhenClauseContext? PresentWhen => Once<CobolParserCore.ValidatePresentWhenClauseContext>();

    /// <summary>The VARYING clause (§2002:13.16.62; §2023:13.18.64): the counters a VALIDATE statement establishes for each occurrence of the
    /// subject at each stage (GR3), which the clauses of the entry and of its subordinates may read (SR2).</summary>
    internal CobolParserCore.ValidateVaryingClauseContext? Varying => Once<CobolParserCore.ValidateVaryingClauseContext>();

    /// <summary>The VALIDATE-STATUS clauses (§2002:13.16.60; §2023:13.18.62), in the order written: stage five of a VALIDATE statement applies
    /// them in that order until one takes effect (§2023:13.18.62.4 GR5).</summary>
    internal IReadOnlyList<CobolParserCore.ValidateStatusClauseContext> Status => [.. Written.OfType<CobolParserCore.ValidateStatusClauseContext>()];

    /// <summary>The content-validation entries whose conditional variable is <see cref="Item"/>, in the order written (§2002:13.16.61.3 GR23
    /// and GR24 take the union of each kind's sets).</summary>
    internal List<ContentValidationEntry> ContentEntries { get; } = [];

    /// <summary>The one clause of kind <typeparamref name="T"/>: the general format brackets it once (§2002:13.14.1; §2023:13.16.2), so the first
    /// written is the entry's, and <c>ClosedFormatPass</c> refuses a second.</summary>
    private T? Once<T>() where T : ParserRuleContext => Written.OfType<T>().FirstOrDefault();

    /// <summary>Whether the validation-clauses group repeats the clause: INVALID and VALIDATE-STATUS each have an ellipsis there (§2023:13.16.2).</summary>
    private static bool Repeats(ParserRuleContext clause) =>
        clause is CobolParserCore.ValidateInvalidClauseContext or CobolParserCore.ValidateStatusClauseContext;

    /// <summary>The clause of the subject's own that the copied description writes too and the general format has once, or null. The composed entry
    /// may not hold both: the rule that lets the subject's own clause win is stated for VALUE and BASED alone (§2023:13.18.57.4 GR3 and GR4).</summary>
    internal ParserRuleContext? ConflictWith(ValidationClauses copied) =>
        Written.FirstOrDefault(own => !Repeats(own) && copied.Written.Any(c => c.GetType() == own.GetType()));

    /// <summary>The clauses of <paramref name="subject"/> once a TYPE or SAME AS clause has coded <paramref name="copied"/>'s description in its
    /// place: the subject's own (<paramref name="own"/>, which §2023:13.16.3 SR14 admits beside TYPE; SR12 admits none beside SAME AS), with the
    /// copied ones standing where the TYPE clause stands. The content-validation entries are level-88 entries, copied with the condition-names
    /// (<c>TypeExpansion.CloneConditions</c>).</summary>
    internal static ValidationClauses Compose(DataItem subject, ValidationClauses? own, ValidationClauses copied)
    {
        int at = own?.BeforeTypeClause ?? 0;
        return new ValidationClauses(subject, own is null ? copied.Written : [.. own.Written.Take(at), .. copied.Written, .. own.Written.Skip(at)])
            { CopiedFrom = copied };
    }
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

    /// <summary>The data items validation clauses describe or content-validation entries follow, in data-division order
    /// (<see cref="ValidationClauses"/>): read by the procedure phase, which screens every one once (<c>ValidateBinder.ScreenClauses</c>), and by
    /// each VALIDATE statement whose operand holds the item. An item a TYPE or SAME AS clause copied stands where that clause does, its
    /// description being "coded in place" (§2023:13.18.57.4 GR1), so stage five reaches it there, "in the order in which their data description
    /// entries are specified in the data division" (§2002:14.8.46.3 GR6e).</summary>
    internal IReadOnlyList<ValidationClauses> ValidationClauseEntries { get; private set; } = [];

    /// <summary>The same facts of the TYPE DECLARATIONS' entries, which describe no storage (§2023:13.18.58.4 GR2): no VALIDATE statement reaches
    /// one, and what its own text decides is screened once, where it is written.</summary>
    internal IReadOnlyList<ValidationClauses> ValidationClauseDeclarations { get; private set; } = [];

    /// <summary>The validation clauses that describe <paramref name="item"/>, an entry of this source element, or null.</summary>
    internal ValidationClauses? ValidationClausesOf(DataItem item) => _validationClauses.GetValueOrDefault(item);

    /// <summary>Settle both lists from the composed forest, once every TYPE and SAME AS clause is expanded (<c>ExpandTypesPass</c>).</summary>
    internal void SettleValidationClauses(IEnumerable<DataItem> composedForest)
    {
        List<ValidationClauses> entries = [], declarations = [];
        foreach (var item in composedForest)
            if (item.Validation is { } clauses)
            {
                (DataBinder.InTypeDeclaration(item) ? declarations : entries).Add(clauses);
                _validationClauses.Add(item, clauses);
            }
        ValidationClauseEntries = entries;
        ValidationClauseDeclarations = declarations;
    }
}
