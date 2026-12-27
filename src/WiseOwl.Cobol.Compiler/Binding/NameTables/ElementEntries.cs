// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// One source element's handle on the compilation group's entries:
/// enter a declaration as this element's, the
/// entry of a symbol, join a later answer to an entry, and record an occurrence of each written form. Every class table is
/// constructed over it, so no table holds the element's <see cref="SymbolTable"/> to reach the entries; the element is held only
/// as the tag its entries are made under (<see cref="EntryStore.MadeBy"/>).
/// </summary>
internal sealed class ElementEntries(EntryStore group, SymbolTable element)
{
    /// <summary>The compilation group's entries (the finish reads them).</summary>
    internal EntryStore Group => group;

    /// <summary>Whether the group's identifications record occurrences (<see cref="EntryStore.RecordsReferences"/>).</summary>
    internal bool RecordsReferences => group.RecordsReferences;

    /// <summary>Enter a name this element declares.</summary>
    internal SymbolId Enter(NameClass @class, string name, SymbolPosition at, object symbol, string? written = null) =>
        group.Enter(element, @class, name, at, symbol, written);

    /// <summary>The entry the declaration of <paramref name="symbol"/> made, in this element or any other of the group.</summary>
    internal SymbolId EntryOf(object symbol) => group.IdOf(symbol);

    /// <summary>Make <paramref name="answer"/>, an object the binder made later for a name already entered, answer the entry
    /// <paramref name="id"/> (<see cref="EntryStore.Answer"/>).</summary>
    internal void Answer(object answer, SymbolId id) => group.Answer(answer, id);

    /// <summary>The entry of the program <paramref name="name"/> no source element of the group defines, made by this element where
    /// its first literal is bound (<see cref="EntryStore.ExternalProgram"/>).</summary>
    internal SymbolId ExternalProgram(ExternalizedProgramName name) => group.ExternalProgram(element, name);

    /// <summary>Record the reference <paramref name="written"/> to the <paramref name="register"/> of the file or report
    /// <paramref name="owner"/>, which its description at <paramref name="at"/> describes (<see cref="EntryStore.Register"/>).</summary>
    internal void RecordRegister(object owner, SpecialRegister register, Editions.DiagnosticCursor at, ParserRuleContext written)
    {
        if (group.RecordsReferences) Record(group.Register(group.IdOf(owner), register, NameKeys.PositionOf(at)), written, report: true);
    }

    /// <summary>Record the reference <paramref name="written"/> to EXCEPTION-OBJECT (<see cref="EntryStore.ExceptionObject"/>).</summary>
    internal void RecordExceptionObject(WrittenReference written, bool report)
    {
        if (report && group.RecordsReferences) Record(group.ExceptionObject, written, report);
    }

    /// <summary>A symbol that is its declaration's own object, with the entry the declaration made (a token's resolver,
    /// <see cref="NameClasses"/>).</summary>
    internal (T? Symbol, SymbolId Id) Entered<T>(T? symbol) where T : class => symbol is null ? default : (symbol, group.IdOf(symbol));

    /// <summary>The entry an identification's occurrence joins: its own, or a candidate set's when the set has one member. Of a set of
    /// several it is the first-declared under <c>--permissive</c> (<paramref name="permissive"/>), which is what the reference then
    /// references (<c>ReferenceUniqueness.Referenced</c>), else none.</summary>
    internal static SymbolId ReferencedEntry(object symbol, SymbolId id, bool permissive) =>
        id.IsSet ? id : symbol is ICandidateEntries { Ids: { Count: > 0 } ids } && (ids.Count == 1 || permissive) ? ids[0] : default;

    /// <summary>Record the reference <paramref name="written"/> (a context: its first token's position, its characters as written)
    /// to <paramref name="entry"/>, when <paramref name="report"/> says it is the reference itself and not a probe.</summary>
    internal OccurrenceId Record(SymbolId entry, ParserRuleContext written, bool report) =>
        report && group.RecordsReferences ? group.Record(entry, NameKeys.PositionOf(written.Start), LengthOf(written)) : default;

    /// <summary>Record the reference <paramref name="written"/>, from its head word to its last.</summary>
    internal OccurrenceId Record(SymbolId entry, WrittenReference written, bool report) =>
        report && group.RecordsReferences ? group.Record(entry, NameKeys.PositionOf(written.Node.Start), LengthOf(written.Node.Start, written.Stop)) : default;

    /// <summary>Record the reference written as <paramref name="token"/>.</summary>
    internal OccurrenceId Record(SymbolId entry, IToken token, bool report) =>
        report && group.RecordsReferences ? group.Record(entry, NameKeys.PositionOf(token), token.Text.Length) : default;

    /// <summary>Record the reference written as a word inside a token (<see cref="WrittenWord"/>).</summary>
    internal OccurrenceId Record(SymbolId entry, WrittenWord written, bool report) =>
        report && group.RecordsReferences
            ? group.Record(entry, new SymbolPosition(written.Token.Line, written.Token.Column + written.Start), written.Length)
            : default;

    /// <summary>Record the qualified reference <paramref name="written"/> at its head, its length reaching its last qualifier.</summary>
    internal OccurrenceId Record(SymbolId entry, WrittenQualifiedName written, bool report)
    {
        if (!report || !group.RecordsReferences) return default;
        var last = written.Qualifiers.Count > 0 ? written.Qualifiers[^1] : written.Head;
        return group.Record(entry, NameKeys.PositionOf(written.Head), SpanLength(written.Head, last));
    }

    /// <summary>Record a reference written at <paramref name="at"/>, of <paramref name="length"/> characters, that no parse context
    /// holds (a data division clause operand the model keeps as its written name and position, <see cref="EntryStore.Record"/>).</summary>
    internal OccurrenceId Record(SymbolId entry, SymbolPosition at, int length) => group.Record(entry, at, length);

    /// <summary>Say how the reference whose first token is <paramref name="head"/> uses its name (<see cref="EntryStore.Use"/>).</summary>
    internal void Use(IToken head, SymbolUse use) => group.Use(NameKeys.PositionOf(head), use);

    /// <summary>The occurrence recorded at <paramref name="head"/>, or none.</summary>
    internal OccurrenceId OccurrenceOf(IToken head) => group.OccurrenceAt(NameKeys.PositionOf(head));

    /// <summary>The characters a context is written in: from its first token to the end of its last, when both are on one line;
    /// its first token's length otherwise (a reference continued onto another line).</summary>
    private static int LengthOf(ParserRuleContext written) => LengthOf(written.Start, written.Stop);

    private static int LengthOf(IToken first, IToken? last) =>
        last is not null && last.TokenIndex >= first.TokenIndex ? SpanLength(first, last) : first.Text.Length;

    private static int SpanLength(IToken first, IToken last) =>
        first.Line == last.Line && last.StopIndex >= first.StartIndex && last.Column >= first.Column
            ? last.Column - first.Column + last.Text.Length
            : first.Text.Length;
}
