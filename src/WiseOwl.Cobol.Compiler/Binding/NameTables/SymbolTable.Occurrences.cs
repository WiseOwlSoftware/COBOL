// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

public sealed partial class SymbolTable
{
    /// <summary>⛔ NO LISTING ASKED, NO LISTING WORK (section 9): record the reference <paramref name="written"/> to the data-name or condition-name
    /// <paramref name="candidate"/>, which asks for its entry (<see cref="DataEntryOf"/>, a lookup that fails loudly for a candidate with none)
    /// ONLY when the group records references. Every funnel that identifies a data item or condition-name records through here, never by
    /// <c>Record(DataEntryOf(...))</c>, so a compilation that asked for no listing does no entry lookup and cannot fail on one
    /// (<c>ListingOffDoesNoWorkDriftTests</c>).</summary>
    private OccurrenceId RecordData(object candidate, ParserRuleContext written, bool report) =>
        report && Entries.RecordsReferences ? Entries.Record(DataNames.DataEntryOf(candidate), written, report) : default;

    /// <summary><see cref="RecordData(object, ParserRuleContext, bool)"/> for a qualified reference.</summary>
    private OccurrenceId RecordData(object candidate, WrittenQualifiedName written, bool report) =>
        report && Entries.RecordsReferences ? Entries.Record(DataNames.DataEntryOf(candidate), written, report) : default;

    // Each written REDEFINES clause's data-name-2, by its redefiner, while the forest is built: the clause is resolved by its placement
    // after the forest is composed (LinkRedefinitionsPass, §2023:13.18.44.3 SR4), and only then is its occurrence's entry known.
    private Dictionary<DataItem, Frontend.Parsing.CobolParserCore.DataReferenceContext>? _redefinesWritten;

    /// <summary>Note where <paramref name="redefiner"/>'s REDEFINES clause writes data-name-2, for its occurrence once it is linked.</summary>
    internal void NoteRedefinesWritten(DataItem redefiner, Frontend.Parsing.CobolParserCore.DataReferenceContext written)
    {
        if (Entries.RecordsReferences) (_redefinesWritten ??= new(ReferenceEqualityComparer.Instance))[redefiner] = written;
    }

    /// <summary>Record the occurrence of <paramref name="redefiner"/>'s data-name-2 at the entry the link made its target.</summary>
    internal void RecordRedefinition(DataItem redefiner)
    {
        if (_redefinesWritten is not null && _redefinesWritten.TryGetValue(redefiner, out var written) && redefiner.RedefinesTarget is { } target)
            RecordData(target, written, report: true);
    }
}
