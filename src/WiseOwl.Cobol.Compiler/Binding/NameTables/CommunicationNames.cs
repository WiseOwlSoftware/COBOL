// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The cd-names of one source element: the
/// element's table composes it (<see cref="SymbolTable.Communication"/>), and it enters each declaration through the element's
/// <see cref="ElementEntries"/>.</summary>
internal sealed class CommunicationNames(ElementEntries entries, CommunicationSlice slice)
{
    /// <summary>The cd-names of this source element (a cd-name is the element's alone, ISO/IEC 1989:2002 8.4.5), keyed by
    /// name; the first declaration of a spelling stands, the second being refused COBOL4250 at its declaration. The
    /// slice keeps the order written (<see cref="CommunicationSlice.Declared"/>).</summary>
    private readonly Dictionary<CobolName, CommunicationDescription> _cds = [];

    /// <summary>The cd-name one word names here, or null (<see cref="NameClasses.CommunicationDescription"/>).</summary>
    internal CommunicationDescription? Named(CobolName key) => _cds.GetValueOrDefault(key);

    /// <summary>Whether a cd-name of <paramref name="key"/>'s spelling is declared here (the name set's cd-name row).</summary>
    internal bool Declares(CobolName key) => _cds.ContainsKey(key);

    /// <summary>Declares a communication description entry: its cd-name joins the table and the entry the slice.</summary>
    internal void Declare(CommunicationDescription description)
    {
        // The entry stands where the data map places the CD: the start of its entry, which its record area's description carries.
        entries.Enter(NameClass.CommunicationDescription, description.Name, NameKeys.PositionOf(description.Area.DeclaredAt), description, description.WrittenName);
        slice.Declare(description);
        _cds.TryAdd(NameKeys.Key(description.Name), description);
    }

    /// <summary>Does another field of one CD entry already carry the data-name <paramref name="name"/> that a clause or a series
    /// member gives <paramref name="field"/>? The data-names of a CD entry are unique within it (§1985:XIV.2.2.3 SR6, SR10,
    /// SR15; ISO/IEC 1989:2002 A.1.2.2): a declaration question, asked by <c>CommunicationSectionBinder.ReadClauses</c> of the
    /// names <paramref name="fieldNames"/> its entry gave so far.</summary>
    internal static bool CdEntryNamesElsewhere(IReadOnlyDictionary<CommunicationField, string> fieldNames, CommunicationField field, string name)
    {
        var key = NameKeys.Key(name);
        return fieldNames.Any(n => n.Key != field && NameKeys.Key(n.Value) == key);
    }

    /// <summary>Whether <paramref name="word"/> is a cd-name of this element.</summary>
    internal bool IsCdName(string word) => _cds.ContainsKey(NameKeys.Key(word));

    /// <summary>Whether <paramref name="qualifier"/>, written as the outermost qualifier of a data reference, is a cd-name
    /// (ISO/IEC 1989:2002 8.4.1.1.1's file-cd-report-qualifier), and if so whether its communication description describes
    /// the record <paramref name="root"/>; null when the word is no cd-name.</summary>
    internal bool? CdQualifies(string qualifier, DataItem root) =>
        _cds.TryGetValue(NameKeys.Key(qualifier), out var cd) ? cd.Describes(root) : null;
}
