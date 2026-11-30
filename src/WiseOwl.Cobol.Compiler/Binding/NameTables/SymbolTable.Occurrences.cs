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
        report && _entries.RecordsReferences ? Record(DataEntryOf(candidate), written, report) : default;

    /// <summary><see cref="RecordData(object, ParserRuleContext, bool)"/> for a qualified reference.</summary>
    private OccurrenceId RecordData(object candidate, WrittenQualifiedName written, bool report) =>
        report && _entries.RecordsReferences ? Record(DataEntryOf(candidate), written, report) : default;

    /// <summary>Record the reference <paramref name="written"/> (a context: its first token's position, its characters as written)
    /// to <paramref name="entry"/>, when <paramref name="report"/> says it is the reference itself and not a probe.</summary>
    internal OccurrenceId Record(SymbolId entry, ParserRuleContext written, bool report) =>
        report && _entries.RecordsReferences ? _entries.Record(entry, NameKeys.PositionOf(written.Start), LengthOf(written)) : default;

    /// <summary>Record the reference written as <paramref name="token"/>.</summary>
    internal OccurrenceId Record(SymbolId entry, IToken token, bool report) =>
        report && _entries.RecordsReferences ? _entries.Record(entry, NameKeys.PositionOf(token), token.Text.Length) : default;

    /// <summary>Record the reference written as a word inside a token (<see cref="WrittenWord"/>).</summary>
    internal OccurrenceId Record(SymbolId entry, WrittenWord written, bool report) =>
        report && _entries.RecordsReferences
            ? _entries.Record(entry, new SymbolPosition(written.Token.Line, written.Token.Column + written.Start), written.Length)
            : default;

    /// <summary>Record the qualified reference <paramref name="written"/> at its head, its length reaching its last qualifier.</summary>
    internal OccurrenceId Record(SymbolId entry, WrittenQualifiedName written, bool report)
    {
        if (!report || !_entries.RecordsReferences) return default;
        var last = written.Qualifiers.Count > 0 ? written.Qualifiers[^1] : written.Head;
        return _entries.Record(entry, NameKeys.PositionOf(written.Head), SpanLength(written.Head, last));
    }

    // Each written REDEFINES clause's data-name-2, by its redefiner, while the forest is built: the clause is resolved by its placement
    // after the forest is composed (LinkRedefinitionsPass, §2023:13.18.44.3 SR4), and only then is its occurrence's entry known.
    private Dictionary<DataItem, Frontend.Parsing.CobolParserCore.DataReferenceContext>? _redefinesWritten;

    /// <summary>Note where <paramref name="redefiner"/>'s REDEFINES clause writes data-name-2, for its occurrence once it is linked.</summary>
    internal void NoteRedefinesWritten(DataItem redefiner, Frontend.Parsing.CobolParserCore.DataReferenceContext written)
    {
        if (_entries.RecordsReferences) (_redefinesWritten ??= new(ReferenceEqualityComparer.Instance))[redefiner] = written;
    }

    /// <summary>Record the occurrence of <paramref name="redefiner"/>'s data-name-2 at the entry the link made its target.</summary>
    internal void RecordRedefinition(DataItem redefiner)
    {
        if (_redefinesWritten is not null && _redefinesWritten.TryGetValue(redefiner, out var written) && redefiner.RedefinesTarget is { } target)
            RecordData(target, written, report: true);
    }

    /// <summary>The occurrence recorded at <paramref name="written"/>'s first token, or none: what a place builder links the place it
    /// makes for that reference to.</summary>
    internal OccurrenceId OccurrenceOf(ParserRuleContext written) => _entries.OccurrenceAt(NameKeys.PositionOf(written.Start));

    /// <summary>The occurrence recorded at <paramref name="head"/>, or none.</summary>
    internal OccurrenceId OccurrenceOf(IToken head) => _entries.OccurrenceAt(NameKeys.PositionOf(head));

    /// <summary>The characters a context is written in: from its first token to the end of its last, when both are on one line;
    /// its first token's length otherwise (a reference continued onto another line).</summary>
    private static int LengthOf(ParserRuleContext written) =>
        written.Stop is { } stop && stop.TokenIndex >= written.Start.TokenIndex ? SpanLength(written.Start, stop) : written.Start.Text.Length;

    private static int SpanLength(IToken first, IToken last) =>
        first.Line == last.Line && last.StopIndex >= first.StartIndex && last.Column >= first.Column
            ? last.Column - first.Column + last.Text.Length
            : first.Text.Length;
}
