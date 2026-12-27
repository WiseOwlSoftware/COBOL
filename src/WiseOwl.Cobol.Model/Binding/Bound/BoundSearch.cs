// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── SEARCH (ISO §2023:14.9.37, Format 1 serial, Format 2 SEARCH ALL) ───────────────────────────────────────────────

/// <summary>One WHEN arm of a SEARCH: its condition and imperative statements (evaluated in source order; the
/// first true arm runs and ends the search, ISO §2023:14.9.37.4 GR1a, "the search operation is terminated
/// immediately").</summary>
public sealed record BoundSearchWhen(BoundCondition Condition, IReadOnlyList<BoundStatement> Statements);

/// <summary>One test of SEARCH ALL's WHEN phrase as the KEY phrase orders it (ISO §2023:13.18.38.4 GR3: the keys are "in descending order of
/// significance"): which of the phrase's <see cref="TestsOf">tests</see> it is, and whether the key is a DESCENDING one.</summary>
public readonly record struct SearchKeyTest(int Test, bool Descending)
{
    /// <summary>The tests of a Format 2 WHEN phrase, the operands of its AND, each with the steps its evaluation needs.</summary>
    public static IReadOnlyList<BoundCondition> TestsOf(BoundCondition when) => when switch
    {
        BoundLogical { Op: LogicalOperator.And } and => [.. and.Operands.SelectMany(TestsOf)],
        BoundPerEvaluation window => [.. TestsOf(window.Inner).Select(test => new BoundPerEvaluation(window.Steps, test))],
        _ => [when],
    };

    /// <summary><paramref name="test"/> with its equality replaced by <paramref name="relation"/>: the comparison that orders the key's
    /// content against the value sought, by the rules the equality itself is evaluated by (§2023:14.9.37.4 GR2).</summary>
    public static BoundCondition Relate(BoundCondition test, RelationalOperator relation) => test switch
    {
        BoundPerEvaluation window => window with { Inner = Relate(window.Inner, relation) },
        BoundRelational equal => equal with { Op = relation },
        BoundCondition88 named => named with { Relation = relation },
        _ => throw new InvalidOperationException($"a SEARCH ALL WHEN phrase holds a {test.GetType().Name}, which compares no key"),
    };
}

/// <summary><c>SEARCH table [VARYING …] [AT END …] WHEN…</c> (ISO §2023:14.9.37): a scan of the table over
/// <paramref name="SearchIndex"/>, the table's first index, or the VARYING same-table index that GR3 c) 1. makes
/// the search index. Each probe tries the WHEN conditions in order; none true → the scan advances.
/// <para><paramref name="IsAll"/> marks <c>SEARCH ALL</c> (Format 2), and the two formats are lowered separately
/// because GR4 and GR9 disagree about the index: Format 1 advances and then judges the new value, so an
/// unsuccessful serial search ends one past the table and carries <paramref name="AlsoVaried"/> (a different
/// table's index or a data item, GR3 b)/c)) with it; Format 2 ignores the initial setting and, per GR9, is "At no
/// time … set to a value that exceeds the value that corresponds to the last element of the table", so its index
/// never leaves the table. Format 2 has no VARYING phrase, so
/// <paramref name="AlsoVaried"/> is null there.</para>
/// <para><paramref name="IndexBelowTableIsUnsuccessful"/> is Format 1's start test (<c>DialectBehavior.SearchIndexBelowTableUnsuccessful</c>): from
/// COBOL-2002 an index at or below zero is unsuccessful at once (§2023:14.9.37.4 GR4); at COBOL-85 only an index above the table is
/// (§1985:VI.6.22.4 GR2a), and an index below it starts the scan; at COBOL-85 the advance test then judges the
/// incremented index against both bounds (§1985:VI.6.22.4 GR2b).</para>
/// <para><paramref name="VaryingIndex"/> is the index-name the VARYING phrase wrote when it names an index of the same table (GR3 c) 1.), which is
/// then <paramref name="SearchIndex"/> itself and is stepped by the scan: the reference the program wrote, held only so the cross-reference finds
/// the store (<see cref="BoundStores.StorePositionsOf"/>); the emitter reads <paramref name="SearchIndex"/>.</para>
/// <para><paramref name="KeyTests"/> are the tests of SEARCH ALL's WHEN phrase in the order of the table's KEY phrase, by which the search
/// decides on which side of a tested element the sought one lies; null for Format 1.</para>
/// <para><paramref name="Table"/> is identifier-1 as the statement wrote it: the whole table under the enclosing occurrence the
/// statement names (<c>PlaceBuilder.WholeTable</c>), the operand SEARCH explicitly references (X3.23-1985 USE FOR DEBUGGING general
/// rule 5). The scan reads <paramref name="SearchIndex"/>, never it.</para>
/// <para><paramref name="WhenSubscripts"/> are the enclosing-occurrence subscripts <paramref name="Table"/> and <paramref name="DynTable"/>
/// BORROW from the WHEN phrases when identifier-1 wrote none (§2023:14.9.37.4 GR1: "The subscript that is used to determine the occurrence
/// of each superordinate table to search is specified by the user in the WHEN phrases"); empty when identifier-1 wrote its own. They are
/// written in a WHEN phrase, so they are that phrase's references and never the statement's: a data item written only there is not
/// referenced by an execution that evaluates no WHEN phrase (X3.23-1985 USE FOR DEBUGGING general rules 5 and 6: "If identifier-1 is
/// specified in a phrase that is not executed or evaluated, the associated debugging section is not executed").</para>
/// <para><paramref name="Reference"/> is the reference the statement makes to the table: its first occurrence under the enclosing
/// subscripts identifier-1 wrote, located once before the scan (<c>SearchBinder.ReferenceOf</c>).</para></summary>
public sealed record BoundSearch(
    IndexDeclaration SearchIndex, TableAllPlace Table, BoundSetTarget? AlsoVaried,
    IReadOnlyList<BoundStatement>? AtEnd, IReadOnlyList<BoundSearchWhen> Whens, IReadOnlyList<Position> WhenSubscripts,
    Place? Reference, bool IsAll = false, AccessPath? DynTable = null,
    bool CheckSearchIndex = false, bool CheckSearchNoMatch = false, bool IndexBelowTableIsUnsuccessful = true,
    SetIndexTarget? VaryingIndex = null, IReadOnlyList<SearchKeyTest>? KeyTests = null) : BoundStatement, IBoundEvaluatedPhrases, IBoundImplicitOperands
{
    /// <summary>The OCCURS DEPENDING ON item the scan's bound reads is the table's, not an operand the program wrote (X3.23-1985 USE FOR
    /// DEBUGGING general rule 5: "explicitly references"); the subscripts borrowed from the WHEN phrases are the phrases' own operands.</summary>
    public IEnumerable<object> ImplicitOperands =>
        [.. new[] { DependItem, Reference }.OfType<Place>(), .. WhenSubscripts];

    /// <summary>The number of occurrences the scan is bounded by: the count of the table's own level (<see cref="Table"/>).</summary>
    public AllCount Occurrences => Table.Counts[^1];

    /// <summary>The OCCURS DEPENDING ON item whose value is <see cref="Occurrences"/>, or null for a table of another format.</summary>
    public Place? DependItem => (Occurrences as AllCount.Odo)?.Depending;

    /// <summary>Each WHEN condition is evaluated only when the scan reaches it and every earlier one was false.</summary>
    public IReadOnlyList<object> PhraseOperands => [.. Whens.Select(w => (object)w.Condition)];
}
