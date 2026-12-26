// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE PARSE TREES THE BINDERS STILL READ OF A CLAUSE WHOSE MODEL OBJECT IS MADE, keyed by that object. The report section's
/// descriptions and a VARYING clause's counters are made in the data phase, and their operands bind in the procedure phase through
/// the one expression, condition and identifier binders, which read what was written. The model object holds the facts every later
/// phase asks (a position, the words written, whether a phrase is there) and no parse tree, so a back end that reads the model
/// needs no parser (docs/rearchitecture/DESIGN-backend-abstraction.md §1.1); the tree stands here, where only a binder reaches it.
/// <para>One per compilation group (<see cref="SourceElementScopes.ClauseSyntax"/>), because a contained program names its
/// container's GLOBAL reports and their entries.</para>
/// </summary>
internal sealed class ClauseSyntax
{
    /// <summary>Each written report group description entry (ISO §2023:13.15.2).</summary>
    public Dictionary<ReportEntry, Core.ReportGroupEntryContext> ReportEntries { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>The object of each written entry in <see cref="ReportEntries"/>.</summary>
    private readonly Dictionary<Core.ReportGroupEntryContext, ReportEntry> _reportEntryOf = new(ReferenceEqualityComparer.Instance);

    /// <summary>Record that <paramref name="entry"/> is the entry written as <paramref name="written"/>.</summary>
    public void Record(ReportEntry entry, Core.ReportGroupEntryContext written)
    {
        ReportEntries.Add(entry, written);
        _reportEntryOf.Add(written, entry);
    }

    /// <summary>The entry written as <paramref name="written"/>.</summary>
    public ReportEntry EntryOf(Core.ReportGroupEntryContext written) => _reportEntryOf[written];

    private readonly Dictionary<DataItem, ValidationClauses> _validation = new(ReferenceEqualityComparer.Instance);

    /// <summary>The validation-clauses that describe <paramref name="item"/> and the content-validation entries that follow its entry, or null
    /// when there are none.</summary>
    public ValidationClauses? ValidationOf(DataItem item) => _validation.GetValueOrDefault(item);

    /// <summary>Record <paramref name="clauses"/> as the validation-clauses of <paramref name="item"/>, with the facts the item keeps of them
    /// (<see cref="DataItem.HasValidationClauses"/>, <see cref="DataItem.ContentEntryValues"/>).</summary>
    public void SetValidation(DataItem item, ValidationClauses clauses)
    {
        _validation[item] = clauses;
        item.HasValidationClauses = clauses.Written.Count > 0;
        item.ContentEntryValues.Clear();
        item.ContentEntryValues.AddRange(clauses.ContentEntries.Select(static e => e.Values));
    }

    /// <summary>Record <paramref name="entry"/> as the next content-validation entry that follows the entry of <paramref name="item"/>.</summary>
    public void AddContentEntry(DataItem item, ContentValidationEntry entry)
    {
        if (ValidationOf(item) is not { } clauses) SetValidation(item, clauses = new ValidationClauses(item, []));
        clauses.ContentEntries.Add(entry);
        item.ContentEntryValues.Add(entry.Values);
    }

    /// <summary>Condition-1 of each PRESENT WHEN clause (ISO §2023:13.18.41.2 Format 1).</summary>
    public Dictionary<ReportPresentWhen, Core.ConditionContext> PresentWhenConditions { get; } = new(ReferenceEqualityComparer.Instance);

    private readonly Dictionary<Core.ConditionContext, ReportPresentWhen> _presentWhenOf = new(ReferenceEqualityComparer.Instance);

    /// <summary>The PRESENT WHEN clause whose condition-1 is <paramref name="condition"/>: one object however often the entry is replayed.</summary>
    public ReportPresentWhen PresentWhenOf(Core.ConditionContext condition)
    {
        if (_presentWhenOf.TryGetValue(condition, out var known)) return known;
        var made = new ReportPresentWhen(ReportGroupRules.WordsOf(condition));
        PresentWhenConditions.Add(made, condition);
        _presentWhenOf.Add(condition, made);
        return made;
    }

    /// <summary>The NEXT GROUP clause of a report group's level 1 entry (ISO §2023:13.18.37; §2023:13.15.3 SR6), captured during the entry
    /// walk because the TYPE clause its syntax rules depend on may follow it in the same entry, and bound by
    /// <c>BindNextGroupClauses</c> once the group is complete. A group without the clause has none.</summary>
    public Dictionary<ReportGroupModel, Core.ReportNextGroupClauseContext> NextGroupClauses { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>Identifier-1 of a CODE clause, in any identifier format (§2023:13.18.12.2, §2023:8.4.3.1.2); literal-1 has none.</summary>
    public Dictionary<ReportCodeModel, Core.SendingIdentifierContext> CodeIdentifiers { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>A CONTROL, TYPE or RESET ON operand (ISO §2023:13.18.16.3), whose subscripts the CONTROL clause's own operand resolves to
    /// the occurrence they name (<c>ReportResolver</c>, <see cref="ReportControlModel.Occurrence"/>).</summary>
    public Dictionary<ReportControlRef, Core.DataReferenceContext> ControlOperands { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>Data-name-1 of a report OCCURS clause's DEPENDING phrase when a subscript on it is not an integer literal.</summary>
    public Dictionary<ReportOccursSpec, Core.DataReferenceContext> OccursDependingOperands { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>Data-name-1 of a data division OCCURS clause's DEPENDING phrase when a subscript on it is not an integer literal:
    /// <c>OdoResolvePass</c> binds its positions into <see cref="OccursSpec.DependingOccurrence"/>.</summary>
    public Dictionary<OccursSpec, Core.DataReferenceContext> TableDependingOperands { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>Record that <paramref name="copy"/>, the table of an entry copied by a TYPE or SAME AS clause, has the DEPENDING object
    /// <paramref name="table"/> is written with: it is resolved again where the copy stands.</summary>
    public void CopyTableDependingOperand(OccursSpec table, OccursSpec copy)
    {
        if (TableDependingOperands.TryGetValue(table, out var written)) TableDependingOperands.Add(copy, written);
    }

    /// <summary>Data-name-1 of the SAME AS clause an entry writes (ISO §2023:13.18.49), its subscripts included: those COBOL-2002 lets it
    /// write are screened once data-name-1 resolves (<see cref="SubscriptedClauseOperand.DescribesOnly"/>).</summary>
    public Dictionary<DataItem, Core.DataReferenceContext> SameAsOperands { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>The words and expressions of a VARYING clause that declare each counter (ISO §2023:13.18.64.2).</summary>
    public Dictionary<VaryingCounterModel, VaryingCounterSyntax> VaryingCounters { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>Identifier-1 of a SOURCE clause: a <c>dataReference</c>, or a function-identifier, inline method invocation, object-view or
    /// SELF / SUPER written as the whole operand (<c>SoleOperand.TemporaryIdentifier</c>).</summary>
    public Dictionary<FieldReferenceSource, ParserRuleContext> SourceIdentifiers { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>Arithmetic-expression-1 of a SOURCE clause, with the clause's ROUNDED phrase (§2023:13.18.53.2's trailing
    /// <c>[ rounded-phrase ]</c>, §2023:14.7.4).</summary>
    public Dictionary<FieldComputeSource, (Core.ReportValueOperandContext Operand, Core.RoundedPhraseContext? Rounded)> SourceExpressions { get; } =
        new(ReferenceEqualityComparer.Instance);

    /// <summary>A SUM addend: the operand, an arithmetic expression whose degenerate case is the bare identifier form, and the bare
    /// <c>dataReference</c> it IS when it is written as data-name-1 or identifier-1 (ISO §2023:13.18.54.3 SR1's first two addend forms).</summary>
    public Dictionary<ReportSumAddend, (Core.ReportValueOperandContext Operand, Core.DataReferenceContext? Reference)> SumAddends { get; } =
        new(ReferenceEqualityComparer.Instance);

    /// <summary>Data-name-2 of a SUM clause's UPON phrase (ISO §2023:13.18.54.3 SR7).</summary>
    public Dictionary<ReportDetailRef, Core.DataReferenceContext> UponOperands { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>A SUM clause's ROUNDED phrase (§2023:13.18.54.2's trailing <c>[ rounded-phrase ]</c>, §2023:14.7.4).</summary>
    public Dictionary<ReportSumModel, Core.RoundedPhraseContext> SumRoundedPhrases { get; } = new(ReferenceEqualityComparer.Instance);
}

/// <summary>What declares one VARYING counter (ISO §2023:13.18.64.2).</summary>
/// <param name="Word">Data-name-1, the declaring word: the declaration's entry in the element's symbol entries.</param>
/// <param name="From">Arithmetic-expression-1, or null when the FROM phrase is absent (GR3 a: 1).</param>
/// <param name="By">Arithmetic-expression-2, or null when the BY phrase is absent (GR3 b: 1).</param>
internal sealed record VaryingCounterSyntax(Core.CobolWordContext Word, Core.ArithmeticExpressionContext? From, Core.ArithmeticExpressionContext? By);
