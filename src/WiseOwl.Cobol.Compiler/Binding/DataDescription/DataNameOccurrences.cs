// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The table occurrence a clause's data-name-n names: how many subscripts it writes against the dimensions of its item, and which occurrence
/// they select, a constant one or one evaluated when the clause's object is used.
/// </summary>
internal sealed class DataNameOccurrences(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>⛔ THE SUBSCRIPTS OF A data-name-n CLAUSE OPERAND, SCREENED AGAINST THE ITEM THEY SELECT FROM,
    /// asked once the operand has resolved to <paramref name="item"/>, in the rules of the edition in force:
    /// §2023:8.4.2.3.3 SR2 (a subscript only on a table element), SR3 (one subscript for each OCCURS clause, outermost first)
    /// and §2023:8.4.2.3.4 GR2 (the occurrence number lies between 1 and the OCCURS clause's maximum); COBOL-2002 and COBOL-2014
    /// number them §2002:8.4.1.2.2 / §2014:8.4.1.2.2 and §2002:8.4.1.2.3 / §2014:8.4.1.2.3. An operand written WITHOUT a subscript that names a table element is SR5's
    /// omitted-subscript reference, which none of the clauses that call this lists as an exception.
    /// Reports and returns false; the cursor is the caller's.</summary>
    internal static bool ScreenOperandOccurrence(DataItem item, IReadOnlyList<int> subscripts, string face, string written,
        EditionContext edition)
    {
        int arity = item.SubscriptArity;
        if (subscripts.Count == 0 && arity == 0) return true;
        if (subscripts.Count != arity && edition.NoteCauseReportedAtEntry(item.OccurrencesUndecidedBy)) return false;
        if (subscripts.Count > 0 && arity == 0)
        {
            edition.Error(DiagnosticCatalog.SubscriptOnNonTableItem,
                $"{face} '{written}': '{item.DisplayName}' is not a table element, so it takes no subscript "
                + $"({edition.Edition.CiteRule("§1985:IV.4.3.8.2.3 SR1", "§2023:8.4.2.3.3 SR2", y2002: "§2002:8.4.1.2.2 SR2", y2014: "§2014:8.4.1.2.2 SR2")})");
            return false;
        }
        if (subscripts.Count != arity)
        {
            edition.Error(subscripts.Count == 0 ? DiagnosticCatalog.TableElementNotSubscripted : DiagnosticCatalog.SubscriptCountMismatch,
                $"{face} '{written}': '{item.DisplayName}' is a table element described under {arity} OCCURS "
                + $"clause{(arity == 1 ? "" : "s")}, and the reference writes {subscripts.Count} subscript"
                + $"{(subscripts.Count == 1 ? "" : "s")}; each table element reference shall be subscripted, one subscript "
                + "for each OCCURS clause, outermost first ("
                + edition.Edition.CiteRule("§1985:IV.4.3.8.2.3 SR2, SR4", "§2023:8.4.2.3.3 SR3, SR5", y2002: "§2002:8.4.1.2.2 SR3, SR5",
                    y2014: "§2014:8.4.1.2.2 SR3, SR5") + ")");
            return false;
        }
        var levels = item.SubscriptLevels();
        for (int i = 0; i < levels.Count; i++)
        {
            int max = RecordLayout.DeclaredOccurrences(levels[i]);
            if (subscripts[i] >= 1 && subscripts[i] <= max) continue;
            edition.Error(DiagnosticCatalog.ClauseOperandSubscriptOutOfRange,
                $"{face} '{written}': subscript {subscripts[i]} selects no occurrence of '{levels[i].DisplayName}', "
                + (max == 0
                    ? "a dynamic-capacity table, whose occurrences have no location fixed when the program is compiled"
                    : $"which has occurrences 1 through {max}")
                + $" ({edition.Edition.CiteRule("§1985:IV.4.3.8.2.4 GR1", "§2023:8.4.2.3.4 GR2", y2002: "§2002:8.4.1.2.3 GR2", y2014: "§2014:8.4.1.2.3 GR2")})");
            return false;
        }
        return true;
    }

    /// <summary>⛔ THE WRITTEN SUBSCRIPTS OF A RESOLVED data-name-n CLAUSE OPERAND, SCREENED: a data-name-n is a user-defined word
    /// "including qualification and subscripting if needed" (§2023:5.2.4), so where the operand's <paramref name="row"/> admits a
    /// subscript the operand names the occurrence its literal subscripts select, and the subscript rules of the edition
    /// (§2023:8.4.2.3.3 SR2/SR3/SR5, §2023:8.4.2.3.4 GR2) are asked of it once, by <see cref="ScreenOperandOccurrence"/>.
    /// A refusal makes the clause resolve to no item, so the rules judging the item stay silent and the refusal is the one
    /// verdict. Only an edition whose row admits the subscript asks (the others refused it at capture and reach the item as
    /// before).</summary>
    internal bool ScreenClauseOperandOccurrence(DataItem? item, SubscriptedClauseOperand row, IReadOnlyList<int> subscripts, string face,
        WrittenDataName operand, Editions.DiagnosticCursor at)
    {
        if (item is null || !row.AdmitsAt(Edition.Edition)) return true;
        using var _ = Edition.At(at);
        return ScreenOperandOccurrence(item, subscripts, face, operand.Written + SubscriptText(subscripts),
            Edition);
    }

    /// <summary>⛔ THE OCCURRENCE A RESOLVED data-name-n CLAUSE OPERAND NAMES, its subscripts screened and bound: no subscript is the
    /// item's own place (<see cref="ClauseOccurrence.None"/>), integer literals the occurrence they select, screened by
    /// <see cref="ScreenClauseOperandOccurrence"/>. Where the operand's <paramref name="row"/> identifies its item when a statement
    /// references it (<see cref="SubscriptedClauseOperand.IdentifiedAtReference"/>), or names only a description
    /// (<see cref="SubscriptedClauseOperand.DescribesOnly"/>), a subscript of any other form (§2002:8.4.1.2.1:
    /// a data-name, an index-name, an arithmetic expression) is bound by the ONE subscript reading, with its screens
    /// (§2002:8.4.1.2.2 SR2/SR3/SR4), into positions read where the place is (§2002:14.5.4). A form the data phase cannot read (one that
    /// needs the §2023:15.4 temporary, or reads an item of a record held in a storage cell) is left
    /// <see cref="ClauseOccurrence.Pending"/>, and the procedure phase binds it (<c>ClauseOccurrenceBinder.BindClauseOccurrences</c>).
    /// Null having reported: the clause then resolves to no item. <paramref name="written"/> is the operand as written;
    /// <paramref name="table"/> is the occurs-depending table whose data-name-1 the operand is, null for any other clause; <paramref name="report"/>
    /// the report whose description writes the operand, null outside the report section.</summary>
    internal ClauseOccurrence? ResolveClauseOccurrence(DataItem? item, SubscriptedClauseOperand row, Core.DataReferenceContext written,
        string face, WrittenDataName operand, Editions.DiagnosticCursor at, DataItem? table = null, ReportModel? report = null)
    {
        if (item is null || !row.AdmitsAt(Edition.Edition)) return ClauseOccurrence.None;
        var suffixes = _d.DataNameOperands.ReadOperandSuffixes(written);
        if (suffixes.Subscripts == 0 || !suffixes.Subscript.NonLiteral || !row.AdmitsAnySubscriptForm)
            return ScreenClauseOperandOccurrence(item, row, suffixes.Subscript.Values, face, operand, at)
                ? ClauseOccurrence.Of(suffixes.Subscript.Values) : null;
        using var _ = Edition.At(at);
        var refs = new ReferenceResolver(_d, site: null);
        var failure = refs.Subscripts.ReadSubscripts(written, item, out var positions);
        if (failure is null)
        {
            var occurrence = new ClauseOccurrence(positions) { WrittenSubscripts = SubscriptBinder.WrittenIdentity(written) };
            // Read again over the settled storage when the procedure phase begins (ClauseOccurrence's remarks); a description is never read.
            if (!row.DescribesOnly && occurrence.Constants is null) _runTimeOccurrences.Add(new(occurrence, item, written, face, at, table, report));
            return occurrence;
        }
        if (failure.Outcome != RefOutcome.Deferred) return null;
        // A description names no occurrence (SubscriptedClauseOperand.DescribesOnly): the subscript is never evaluated, so no temporary is needed.
        if (row.DescribesOnly) return ClauseOccurrence.None;
        var pending = ClauseOccurrence.Pending(ReferenceResolver.ReadWritten(written).SubscriptGroup?.subscriptList()?.subscriptItem().Length ?? 0,
            SubscriptBinder.WrittenIdentity(written));
        _runTimeOccurrences.Add(new(pending, item, written, face, at, table, report));
        return pending;
    }

    /// <summary>A clause-operand occurrence whose subscripts are read at run time, with what the procedure phase reads it from
    /// (<c>ClauseOccurrenceBinder.BindClauseOccurrences</c>): the item, the operand as written, its clause's face, where it is written, and
    /// the occurs-depending table whose data-name-1 it is (null for any other clause), and the report whose description writes it (null outside
    /// the report section).</summary>
    internal sealed record RunTimeOccurrence(ClauseOccurrence Occurrence, DataItem Item, Core.DataReferenceContext Written, string Face,
        Editions.DiagnosticCursor At, DataItem? Table, ReportModel? Report);

    private readonly List<RunTimeOccurrence> _runTimeOccurrences = [];

    /// <summary>The occurrences registered since the last take, handed to the procedure phase once, as it begins.</summary>
    internal IReadOnlyList<RunTimeOccurrence> TakeRunTimeOccurrences()
    {
        var taken = _runTimeOccurrences.ToList();
        _runTimeOccurrences.Clear();
        return taken;
    }

    /// <summary>⛔ THE DATA ITEMS A REFERENCE TO WHICH READS AN EVALUATED OCCURS DEPENDING ON SUBSCRIPT: each occurs-depending table
    /// whose data-name-1 carries a <see cref="PositionEvaluated"/> position, its ancestors (a group holding it is variable-length,
    /// §2002:13.16.36.3 GR8) and its descendants (a table element is located through the count, GR7). A statement that references one
    /// evaluates operands it did not write and takes the activation site (<c>ReferenceResolver</c>'s chokepoint). Filled by the
    /// procedure phase of the clause operands; a containing program's table is <see cref="IsUnderContainerTableEvaluatedAtReference"/>'s.</summary>
    internal HashSet<DataItem> EvaluatedOdoItems { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>Whether <paramref name="item"/> lies under or over, or is, an occurs-depending table described in a containing program whose
    /// data-name-1 subscript the procedure phase reads (<see cref="ClauseOccurrence.ReadByProcedurePhase"/>): a reference to it evaluates the
    /// subscript in a member of that program's class (<see cref="GlobalClauseOccurrences"/>).</summary>
    internal bool IsUnderContainerTableEvaluatedAtReference(DataItem item)
    {
        if (!_d.IsDescribedInContainer(item)) return false;
        for (var n = item; n is not null; n = n.Parent)
            if (n.OccursSpec is { DependingOccurrence.ReadByProcedurePhase: true }) return true;
        return RecordTree.SelfAndDescendantsOf(item).Any(d => d.OccursSpec is { DependingOccurrence.ReadByProcedurePhase: true });
    }

    /// <summary>COBOL0899 for a clause operand's subscript the compiler evaluates through a statement temporary.</summary>
    internal void ReportClauseSubscriptNeedsTemporary(string face, Core.DataReferenceContext written) =>
        Edition.Error(DiagnosticCatalog.ReferenceShapeNotImplemented,
            $"{face} '{WrittenSource.Of(written)}': WiseOwl COBOL evaluates a subscript of this form (one that activates a function, "
            + "divides, raises to a power, reads a floating-point item, combines a fractional item with an operator, or can exceed "
            + "18 digits, or reads an item of a record held in a storage cell) into a temporary that only a statement holds, and not yet "
            + "on a clause's operand; the clause admits it ("
            + Edition.Edition.CiteRule("§1985:III.2 p69", "§2023:5.2.4", y2002: "§2002:5.1.3", y2014: "§2014:5.2.3")
            + "). Compute the subscript into a data item and subscript the operand with it.");

    /// <summary>The subscripts as written, <c>(2, 1)</c>, for a diagnostic; empty for none.</summary>
    private static string SubscriptText(IReadOnlyList<int> subscripts) =>
        subscripts.Count == 0 ? "" : $"({string.Join(", ", subscripts)})";
}
