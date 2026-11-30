// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

public sealed partial class SymbolTable
{
    /// <summary>The group's entries this element's table enters into.</summary>
    private readonly EntryStore _entries;

    /// <summary>The compilation group's entries (the finish reads them).</summary>
    internal EntryStore GroupEntries => _entries;

    /// <summary>Enter a name this element declares.</summary>
    private SymbolId Enter(NameClass @class, string name, SymbolPosition at, object symbol) =>
        _entries.Enter(this, @class, name, at, symbol);

    /// <summary>The entry the declaration of <paramref name="symbol"/> made, in this element or any other of the group.</summary>
    internal SymbolId EntryOf(object symbol) => _entries.IdOf(symbol);
}
