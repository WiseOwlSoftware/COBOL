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

/// <summary>The DEFAULT and DESTINATION clauses one data description entry wrote (§2002:13.16.16, §2002:13.16.17; the VALIDATE facility's
/// stage two, docs/rearchitecture/DESIGN-validate-facility.md section 6 S2, kb/Work PB5577), captured at bind time as written: their operands are
/// identifiers and literals the PROCEDURE phase resolves (<c>ValidateBinder.ScreenClauses</c>, before any statement binds), as a report SOURCE
/// clause's are. <paramref name="Default"/> or <paramref name="Destination"/> is null when the entry did not write that clause.</summary>
internal sealed record ValidationClauses(DataItem Item, CobolParserCore.ValidateDefaultClauseContext? Default,
    CobolParserCore.ValidateDestinationClauseContext? Destination);

/// <summary>
/// What the declaration walk recorded about the CLAUSES an entry's own source wrote, for the passes that screen them after the
/// forest is built (docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1); kb/Work PB2296 M6): a value slice of
/// <see cref="DataBindState"/> whose one writer is the data binder's entry walk (<c>BindEntries</c>, the clause-operand
/// capture), and which the screening passes only read (the §2023:8.4.2.2.1 SR4 lapsed type-declaration members it once held
/// are the symbol table's, <c>TypeNames.IndexLapsedTypeMembers</c>). Each fact is a question the post-forest passes cannot re-derive from the tree they hold: the
/// source order of a level-88, whether an entry WROTE a clause or only acquired it, which operand a capture already refused.
/// </summary>
public sealed class ClauseFacts
{
    private readonly HashSet<DataItem> _signClauseWritten = [];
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
    internal void RecordValueClauseWritten(DataItem item) => _valueClauseWritten.Add(item);
    internal void RecordRefusedClauseOperand(string written) => _refusedClauseOperands.Add(written);
    internal void RecordConditionAssociation(ConditionAssociation association) => _conditionAssociations.Add(association);

    /// <summary>The entries that wrote a DEFAULT or DESTINATION clause, in definition order (<see cref="ValidationClauses"/>): filled at entry
    /// bind, read by the procedure phase, which screens every one once (<c>ValidateBinder.ScreenClauses</c>) and by each VALIDATE statement
    /// whose operand holds the entry.</summary>
    internal IReadOnlyList<ValidationClauses> ValidationClauseEntries => _validationClauseOrder;

    /// <summary>The DEFAULT and DESTINATION clauses <paramref name="item"/>'s entry wrote, or null.</summary>
    internal ValidationClauses? ValidationClausesOf(DataItem item) => _validationClauses.GetValueOrDefault(item);

    internal void RecordValidationClauses(ValidationClauses clauses)
    {
        _validationClauses[clauses.Item] = clauses;
        _validationClauseOrder.Add(clauses);
    }
}
