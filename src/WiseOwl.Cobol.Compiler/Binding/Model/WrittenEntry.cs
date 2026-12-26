// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One clause of a data description entry as the programmer wrote it, at <paramref name="At"/>. The derived records add the
/// operand of a clause whose operand a rule reads as written; a rule that asks only whether the clause is written needs none.</summary>
public record WrittenClause(DataClauseKind Kind, DiagnosticCursor At);

/// <summary>The USAGE clause (ISO §2023:13.18.60).</summary>
public sealed record WrittenUsageClause(Usage Usage, DiagnosticCursor At) : WrittenClause(DataClauseKind.Usage, At);

/// <summary>The TYPE clause (ISO §2023:13.18.57). It stays after the clause is expanded, so §2023:8.4.2.2.1 SR4's "type declaration … not
/// referenced in any TYPE clause" does not depend on when that happened.</summary>
public sealed record WrittenTypeClause(string TypeName, DiagnosticCursor At) : WrittenClause(DataClauseKind.Type, At);

/// <summary>The REDEFINES clause (ISO §2023:13.18.44), with the position of its data-name-2, where a rule about the redefined item stands.</summary>
public sealed record WrittenRedefinesClause(DiagnosticCursor DataName2At, DiagnosticCursor At) : WrittenClause(DataClauseKind.Redefines, At);

/// <summary>The SAME AS clause (ISO §2023:13.18.49), its data-name-1 as written: the subscripts COBOL-2002 lets it write are screened once
/// data-name-1 resolves (<see cref="SubscriptedClauseOperand.DescribesOnly"/>).</summary>
public sealed record WrittenSameAsClause(CobolParserCore.DataReferenceContext DataName1, DiagnosticCursor At)
    : WrittenClause(DataClauseKind.SameAs, At);

/// <summary>
/// The clauses ONE data description entry writes. It is made once, when the entry is bound, and never changes: a rule about what the
/// programmer wrote reads it, where the properties of <see cref="DataItem"/> say what the item is described as, which a TYPE clause, a
/// SAME AS clause or an enclosing group may have supplied.
/// <para>A clause that the entry's composition or placement screen refused (<c>DataBinder.ClausePlacement.cs</c>) is not here: it is
/// reported there and dropped, so no later rule is asked of it. The level, the name and the position of the entry are the item's own.</para>
/// </summary>
public sealed class WrittenEntry(ImmutableArray<WrittenClause> clauses)
{
    /// <summary>The clauses in the order written. An entry holds at most one of each kind but the validation-clauses, which are one kind
    /// for a group of clauses; of a clause the entry repeats (COBOL2423) this is the one it binds.</summary>
    public ImmutableArray<WrittenClause> Clauses { get; } = clauses;

    /// <summary>The kinds of <see cref="Clauses"/>.</summary>
    public DataClauseKind Kinds { get; } = clauses.Aggregate(DataClauseKind.None, static (set, clause) => set | clause.Kind);

    /// <summary>Whether the entry writes a clause of <paramref name="kind"/>, or of any kind in it.</summary>
    public bool Writes(DataClauseKind kind) => (Kinds & kind) != DataClauseKind.None;

    /// <summary>The position of the entry's first clause of <paramref name="kind"/>; unset when it writes none.</summary>
    public DiagnosticCursor At(DataClauseKind kind)
    {
        foreach (var clause in Clauses)
            if ((clause.Kind & kind) != DataClauseKind.None) return clause.At;
        return default;
    }

    /// <summary>The entry's clause of type <typeparamref name="T"/>, or null when it writes none.</summary>
    public T? Get<T>() where T : WrittenClause
    {
        foreach (var clause in Clauses)
            if (clause is T found) return found;
        return null;
    }
}
