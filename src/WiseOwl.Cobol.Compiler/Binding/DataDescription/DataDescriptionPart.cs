// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

/// <summary>
/// What every part of the data description entries' binder derives from (DESIGN-architecture-review.md §8.3 (1)): the data binder of the
/// source element (<see cref="_d"/>), which owns the forest the entries bind into and the parts themselves, the edition in force and the
/// element's symbol table. What the parts tell each other about one entry travels in <see cref="EntryClauses"/>.
/// </summary>
internal abstract class DataDescriptionPart(DataBinder host)
{
    private protected readonly DataBinder _d = host;
    private protected readonly EditionContext Edition = host.Edition;

    private protected SymbolTable Symbols => _d.Symbols;
}
